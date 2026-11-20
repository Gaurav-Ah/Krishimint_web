import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'voice_api.dart';

enum VoicePhase {
  idle,
  permission,
  processing,
  speaking,
  preparing,
  listening,
  confirmation,
  paused,
  completed,
  stopped,
  error,
}

abstract class VoiceMedia {
  Future<bool> permission();
  Future<void> play(Uint8List wav);
  Future<Uint8List> record({void Function()? onReady});
  Future<void> stop();
  Future<void> dispose();
}

class VoiceController extends ChangeNotifier {
  VoiceController(this.api, this.media);
  final VoiceApi api;
  final VoiceMedia media;
  VoicePhase phase = VoicePhase.idle;
  String language = 'en-IN';
  String? sessionId;
  Map<String, dynamic>? reply;
  String? error;
  bool _busy = false;
  bool _disposed = false;
  int _generation = 0;

  void _set(VoicePhase next) {
    if (_disposed) return;
    phase = next;
    notifyListeners();
  }

  Future<void> start({bool fresh = false}) async {
    if (_busy || _disposed) return;
    _busy = true;
    final generation = ++_generation;
    try {
      error = null;
      _set(VoicePhase.permission);
      if (!await media.permission()) {
        throw StateError(
          'Microphone permission is required. Enable it in device settings and try again.',
        );
      }
      if (!_current(generation)) return;
      sessionId = fresh ? null : await api.savedSession();
      final action = sessionId == null ? 'start' : 'status';
      sessionId ??= voiceId();
      await api.saveSession(sessionId);
      await _request(action, generation);
    } catch (e) {
      _fail(e, generation);
    } finally {
      _busy = false;
    }
  }

  Future<void> confirm({bool accepted = true, String? field}) async {
    if (_busy || phase != VoicePhase.confirmation) return;
    _busy = true;
    final generation = _generation;
    try {
      await _request(
        'confirm',
        generation,
        extra: {'confirm': accepted, 'field': ?field},
      );
    } catch (e) {
      _fail(e, generation);
    } finally {
      _busy = false;
    }
  }

  Future<void> _request(
    String action,
    int generation, {
    Uint8List? audio,
    Map<String, dynamic> extra = const {},
  }) async {
    while (_current(generation)) {
      _set(VoicePhase.processing);
      final result = await api.send({
        'action': action,
        'session_id': sessionId,
        'request_id': voiceId(),
        'language': language,
        if (action == 'answer' || action == 'confirm')
          'question_id': reply?['question_id'],
        ...extra,
      }, audio: audio);
      if (!_current(generation)) return;
      if (result['success'] != true) {
        final code = result['error']?['code'];
        if (code == 'session_not_found' || code == 'session_expired') {
          await api.saveSession(null);
          sessionId = null;
        }
        throw StateError(
          result['error']?['message']?.toString() ??
              'Voice request failed. Please sign in again if your session expired.',
        );
      }
      if (result['session_id'] != sessionId ||
          result['question_id'] is! String) {
        throw const FormatException('Voice session metadata did not match.');
      }
      reply = result;
      language = result['language'] as String? ?? language;
      final sound = result['audio'];
      if (result['question'] is! String ||
          (result['question'] as String).isEmpty) {
        throw const FormatException('The workflow omitted its spoken message.');
      }
      if (result['question'] != null) {
        if (sound is! Map ||
            sound['data'] is! String ||
            sound['mime_type'] != 'audio/wav') {
          throw StateError(
            'Question audio is unavailable. Recover to replay the question.',
          );
        }
        _set(VoicePhase.speaking);
        await media.play(base64Decode(sound['data'] as String));
        if (!_current(generation)) return;
      }
      if (result['completed'] == true) {
        await api.saveSession(null);
        _set(VoicePhase.completed);
        return;
      }
      if (result['session_status'] == 'stopped') {
        await api.saveSession(null);
        _set(VoicePhase.stopped);
        return;
      }
      if (result['awaiting_confirmation'] == true) {
        _set(VoicePhase.confirmation);
        return;
      }
      _set(VoicePhase.preparing);
      audio = await media.record(
        onReady: () {
          if (_current(generation)) _set(VoicePhase.listening);
        },
      );
      if (!_current(generation)) return;
      if (audio.length <= 44) {
        throw StateError('No speech was detected. Recover and try again.');
      }
      action = 'answer';
      extra = const {};
    }
  }

  bool _current(int generation) => !_disposed && generation == _generation;
  void _fail(Object e, int generation) {
    if (!_current(generation)) return;
    error = e is StateError
        ? e.message
        : 'Voice processing was interrupted. Recover the session before answering again.';
    _set(VoicePhase.error);
  }

  Future<void> pause() async {
    ++_generation;
    await media.stop();
    _set(VoicePhase.paused);
  }

  @override
  void dispose() {
    _disposed = true;
    ++_generation;
    media.dispose();
    super.dispose();
  }
}
