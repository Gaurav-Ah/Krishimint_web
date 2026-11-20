import 'dart:async';
import 'dart:typed_data';
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:record/record.dart';
import 'voice_controller.dart';

Uint8List pcmToWav(Uint8List pcm) {
  final bytes = Uint8List(44 + pcm.length);
  final header = ByteData.sublistView(bytes);
  void text(int offset, String s) =>
      bytes.setRange(offset, offset + s.length, s.codeUnits);
  text(0, 'RIFF');
  text(8, 'WAVE');
  text(12, 'fmt ');
  text(36, 'data');
  header.setUint32(4, 36 + pcm.length, Endian.little);
  header.setUint32(16, 16, Endian.little);
  header.setUint16(20, 1, Endian.little);
  header.setUint16(22, 1, Endian.little);
  header.setUint32(24, 16000, Endian.little);
  header.setUint32(28, 32000, Endian.little);
  header.setUint16(32, 2, Endian.little);
  header.setUint16(34, 16, Endian.little);
  header.setUint32(40, pcm.length, Endian.little);
  bytes.setRange(44, bytes.length, pcm);
  return bytes;
}

class DeviceVoiceMedia implements VoiceMedia {
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();
  Completer<void>? _interrupted;
  int _generation = 0;
  final _levels = StreamController<double>.broadcast();

  Stream<double> get levels => _levels.stream;

  @override
  Future<bool> permission() => _recorder.hasPermission();

  @override
  Future<void> play(Uint8List wav) async {
    final generation = _generation;
    _interrupted = Completer<void>();
    final complete = Completer<void>();
    final subscription = _player.onPlayerComplete.listen(
      (_) {
        if (!complete.isCompleted) complete.complete();
      },
      onError: (Object e) {
        if (!complete.isCompleted) complete.completeError(e);
      },
    );
    try {
      await _player.play(BytesSource(wav, mimeType: 'audio/wav'));
      if (generation != _generation) return;
      await Future.any([
        complete.future,
        _interrupted!.future,
      ]).timeout(const Duration(seconds: 90));
    } finally {
      await _player.stop();
      await subscription.cancel();
    }
  }

  @override
  Future<Uint8List> record({void Function()? onReady}) async {
    final generation = _generation;
    _interrupted = Completer<void>();
    final stream = await _recorder.startStream(
      const RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: 16000,
        numChannels: 1,
        echoCancel: true,
        noiseSuppress: true,
        autoGain: true,
      ),
    );
    if (generation != _generation) {
      await _recorder.stop();
      throw StateError('Recording was paused.');
    }
    final bytes = BytesBuilder(copy: false);
    final done = Completer<void>();
    final clock = Stopwatch()..start();
    final detector = SpeechActivity();
    var ready = false;
    final subscription = stream.listen(
      (chunk) {
        if (bytes.length + chunk.length > 1440000) {
          if (!done.isCompleted) done.complete();
          return;
        }
        bytes.add(chunk);
        final level = detector.add(chunk, clock.elapsedMilliseconds);
        if (!ready && detector.calibrated) {
          ready = true;
          onReady?.call();
        }
        if (!_levels.isClosed) _levels.add(level);
      },
      onError: (Object e) {
        if (!done.isCompleted) done.completeError(e);
      },
      onDone: () {
        if (!done.isCompleted) done.complete();
      },
    );
    final timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      final elapsed = clock.elapsedMilliseconds;
      if (detector.shouldStop(elapsed)) {
        if (!done.isCompleted) done.complete();
      }
    });
    try {
      await Future.any([done.future, _interrupted!.future]);
    } finally {
      timer.cancel();
      await _recorder.stop();
      await subscription.cancel();
    }
    if (!detector.hasSpeech) {
      throw StateError(
        'The microphone did not detect speech. Check Chrome’s microphone selection and speak when Listening appears, then recover the session.',
      );
    }
    final pcm = bytes.takeBytes();
    return pcmToWav(pcm.sublist(0, pcm.length - pcm.length % 2));
  }

  @override
  Future<void> stop() async {
    ++_generation;
    if (_interrupted != null && !_interrupted!.isCompleted) {
      _interrupted!.complete();
    }
    await _player.stop();
    await _recorder.stop();
  }

  @override
  Future<void> dispose() async {
    await stop();
    await _player.dispose();
    await _recorder.dispose();
    await _levels.close();
  }
}

/// Require sustained sound rather than a single click before ending on silence.
class SpeechActivity {
  int _voicedSamples = 0;
  int? _lastVoice;
  final _background = <double>[];
  bool calibrated = false;
  double _threshold = 180;
  bool get hasSpeech => _voicedSamples >= 4000; // 250 ms at 16 kHz.

  double add(Uint8List chunk, int elapsedMs) {
    final data = ByteData.sublistView(chunk);
    final count = chunk.length ~/ 2;
    if (count == 0) return 0;
    var sum = 0.0;
    for (var i = 0; i < count; i++) {
      final sample = data.getInt16(i * 2, Endian.little).toDouble();
      sum += sample * sample;
    }
    final rms = math.sqrt(sum / count);
    if (!calibrated) {
      if (elapsedMs < 600) {
        _background.add(rms);
        return (rms / 4000).clamp(0.0, 1.0);
      }
      _background.sort();
      if (_background.isNotEmpty) {
        // A lower quartile ignores isolated clicks during the quiet lead-in.
        _threshold = math.max(
          180,
          _background[_background.length ~/ 4] * 2.8 + 60,
        );
      }
      calibrated = true;
    }
    if (rms > _threshold) {
      _voicedSamples += count;
      _lastVoice = elapsedMs;
    } else if (!hasSpeech) {
      // Isolated clicks separated by silence must not accumulate into speech.
      _voicedSamples = 0;
    }
    return (rms / 4000).clamp(0.0, 1.0);
  }

  bool shouldStop(int elapsedMs) =>
      (hasSpeech && elapsedMs >= 4000 && elapsedMs - _lastVoice! > 2200) ||
      (!hasSpeech && elapsedMs >= 15000) ||
      elapsedMs >= 45000;
}
