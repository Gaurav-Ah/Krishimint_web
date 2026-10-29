import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class IntroStorageService {
  static const FlutterSecureStorage _storage = FlutterSecureStorage();

  Future<void> setIntroCompleted(bool completed) async {
    await _storage.write(
      key: 'intro_completed',
      value: completed ? 'true' : 'false',
    );
  }

  Future<bool> isIntroCompleted() async {
    final value = await _storage.read(key: 'intro_completed');
    return value == 'true';
  }
}
