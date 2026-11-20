import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:farmer_app/features/voice/voice_api.dart';
import 'package:farmer_app/features/voice/voice_controller.dart';
import 'package:farmer_app/features/voice/voice_media.dart';

class FakeApi implements VoiceApi {
  String? saved;
  final calls = <Map<String, dynamic>>[];
  final replies = <Map<String, dynamic>>[];
  @override
  Future<String?> savedSession() async => saved;
  @override
  Future<void> saveSession(String? id) async {
    saved = id;
  }

  @override
  Future<Map<String, dynamic>> send(
    Map<String, dynamic> data, {
    Uint8List? audio,
  }) async {
    calls.add(data);
    final result = replies.removeAt(0);
    return {...result, 'session_id': data['session_id']};
  }
}

class FakeMedia implements VoiceMedia {
  bool allowed = true;
  int plays = 0;
  int records = 0;
  Completer<void>? playback;
  @override
  Future<bool> permission() async => allowed;
  @override
  Future<void> play(Uint8List bytes) async {
    plays++;
    await playback?.future;
  }

  @override
  Future<Uint8List> record({void Function()? onReady}) async {
    onReady?.call();
    records++;
    return Uint8List(100);
  }

  @override
  Future<void> stop() async {}
  @override
  Future<void> dispose() async {}
}

Map<String, dynamic> answer({
  bool confirm = false,
  bool completed = false,
  String id = '1:0',
}) => {
  'success': true,
  'question_id': id,
  'language': 'mr-IN',
  'question': 'प्रश्न',
  'audio': {'mime_type': 'audio/wav', 'data': base64Encode(Uint8List(50))},
  'awaiting_confirmation': confirm,
  'completed': completed,
  'session_status': completed ? 'submitted' : 'active',
};

void main() {
  Uint8List samples(int count, int amplitude) {
    final bytes = Uint8List(count * 2);
    final data = ByteData.sublistView(bytes);
    for (var i = 0; i < count; i++) {
      data.setInt16(i * 2, i.isEven ? amplitude : -amplitude, Endian.little);
    }
    return bytes;
  }

  test('a microphone click does not trigger early silence submission', () {
    final detector = SpeechActivity();
    detector.add(samples(1600, 0), 100);
    detector.add(samples(512, 2000), 700);
    detector.add(samples(16000, 0), 2000);
    expect(detector.hasSpeech, isFalse);
    expect(detector.shouldStop(4000), isFalse);
    expect(detector.shouldStop(14999), isFalse);
    expect(detector.shouldStop(15000), isTrue);
  });

  test('quiet sustained speech waits for a pause before submission', () {
    final detector = SpeechActivity();
    detector.add(samples(1600, 20), 100);
    expect(detector.add(samples(4800, 250), 2000), greaterThan(0));
    expect(detector.hasSpeech, isTrue);
    expect(detector.shouldStop(4000), isFalse);
    expect(detector.shouldStop(4300), isTrue);
    detector.add(samples(4800, 250), 4400);
    expect(detector.shouldStop(5000), isFalse);
  });

  test('steady background noise is not speech after calibration', () {
    final detector = SpeechActivity();
    for (var t = 100; t <= 500; t += 100) {
      detector.add(samples(1600, 350), t);
    }
    for (var t = 600; t <= 3000; t += 100) {
      detector.add(samples(1600, 350), t);
    }
    expect(detector.calibrated, isTrue);
    expect(detector.hasSpeech, isFalse);
    detector.add(samples(4800, 1800), 4000);
    expect(detector.hasSpeech, isTrue);
  });

  test('separated clicks cannot accumulate into a spoken answer', () {
    final detector = SpeechActivity();
    detector.add(samples(1600, 0), 100);
    for (var i = 0; i < 12; i++) {
      detector.add(samples(512, 3000), 700 + i * 200);
      detector.add(samples(1600, 0), 800 + i * 200);
    }
    expect(detector.hasSpeech, isFalse);
    expect(detector.shouldStop(5000), isFalse);
  });

  test('permission denial never creates a session', () async {
    final api = FakeApi();
    final media = FakeMedia()..allowed = false;
    final c = VoiceController(api, media);
    await c.start();
    expect(c.phase, VoicePhase.error);
    expect(api.calls, isEmpty);
    expect(api.saved, isNull);
    c.dispose();
  });
  test('speaks, records, advances, confirms and waits for thank-you', () async {
    final api = FakeApi()
      ..replies.addAll([
        answer(),
        answer(confirm: true, id: '2:5'),
        answer(completed: true, id: '3:5'),
      ]);
    final media = FakeMedia();
    final c = VoiceController(api, media);
    await c.start();
    expect(c.phase, VoicePhase.confirmation);
    expect(media.records, 1);
    expect(media.plays, 2);
    expect(api.calls[1]['question_id'], '1:0');
    media.playback = Completer<void>();
    final confirm = c.confirm();
    await Future<void>.delayed(Duration.zero);
    expect(c.phase, VoicePhase.speaking);
    expect(api.saved, isNotNull);
    await c.confirm(); // Duplicate tap cannot submit again.
    expect(api.calls.length, 3);
    media.playback!.complete();
    await confirm;
    expect(c.phase, VoicePhase.completed);
    expect(api.saved, isNull);
    c.dispose();
  });
  test(
    'network uncertainty recovers using status, not answer replay',
    () async {
      final api = FakeApi()
        ..replies.addAll([
          {
            'success': false,
            'error': {'code': 'workflow_unavailable', 'message': 'Recover'},
          },
          answer(confirm: true),
        ]);
      final c = VoiceController(api, FakeMedia());
      await c.start();
      expect(c.phase, VoicePhase.error);
      await c.start();
      expect(api.calls.map((c) => c['action']), ['start', 'status']);
      expect(c.phase, VoicePhase.confirmation);
      c.dispose();
    },
  );
  test('missing final audio does not falsely show completion', () async {
    final finalReply = answer(completed: true)..['audio'] = null;
    final api = FakeApi()..replies.add(finalReply);
    final c = VoiceController(api, FakeMedia());
    await c.start();
    expect(c.phase, VoicePhase.error);
    expect(api.saved, isNotNull);
    c.dispose();
  });
  test('WAV header describes mono 16k PCM16 samples', () {
    final wav = pcmToWav(Uint8List.fromList([1, 2, 3, 4]));
    final h = ByteData.sublistView(wav);
    expect(String.fromCharCodes(wav.sublist(0, 4)), 'RIFF');
    expect(h.getUint32(24, Endian.little), 16000);
    expect(h.getUint16(22, Endian.little), 1);
    expect(h.getUint32(40, Endian.little), 4);
    expect(wav.sublist(44), [1, 2, 3, 4]);
  });
}
