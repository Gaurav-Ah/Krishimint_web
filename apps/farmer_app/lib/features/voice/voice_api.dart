import 'dart:math';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../core/network/api_client.dart';
import '../../core/services/auth_service.dart';

String voiceId() {
  final random = Random.secure();
  final b = List<int>.generate(16, (_) => random.nextInt(256));
  b[6] = (b[6] & 15) | 64;
  b[8] = (b[8] & 63) | 128;
  final h = b.map((n) => n.toRadixString(16).padLeft(2, '0')).join();
  return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
}

abstract class VoiceApi {
  Future<String?> savedSession();
  Future<void> saveSession(String? id);
  Future<Map<String, dynamic>> send(
    Map<String, dynamic> data, {
    Uint8List? audio,
  });
}

class DjangoVoiceApi implements VoiceApi {
  final ApiClient _client = ApiClient();
  final AuthService _auth = AuthService();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  @override
  Future<String?> savedSession() => _storage.read(key: 'voice_session');
  @override
  Future<void> saveSession(String? id) => id == null
      ? _storage.delete(key: 'voice_session')
      : _storage.write(key: 'voice_session', value: id);

  @override
  Future<Map<String, dynamic>> send(
    Map<String, dynamic> data, {
    Uint8List? audio,
  }) async {
    final token = await _auth.getAccessToken();
    if (token == null) throw StateError('Please sign in again.');
    final response = await _client.post(
      'voice-form/',
      data: audio == null
          ? data
          : FormData.fromMap({
              ...data,
              'audio': MultipartFile.fromBytes(
                audio,
                filename: 'answer.wav',
                contentType: DioMediaType('audio', 'wav'),
              ),
            }),
      options: Options(
        headers: {'Authorization': 'Bearer $token'},
        contentType: audio == null
            ? Headers.jsonContentType
            : Headers.multipartFormDataContentType,
        receiveTimeout: const Duration(seconds: 125),
        sendTimeout: const Duration(seconds: 30),
        validateStatus: (status) => status != null && status < 600,
      ),
    );
    if (response.data is! Map<String, dynamic>) {
      throw const FormatException(
        'Voice service returned an unreadable response.',
      );
    }
    return response.data as Map<String, dynamic>;
  }
}
