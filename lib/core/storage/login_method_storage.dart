import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final loginMethodStorageProvider = Provider<LoginMethodStorage>((ref) {
  return LoginMethodStorage(const FlutterSecureStorage());
});

/// 어떤 방식으로 로그인했는지
enum LoginMethod { local, kakao }

/// 로그인 방식을 기기에 보관함 (서버가 알려 주지 않아서 앱이 기억해 둠).
/// 화면 표시용이라 읽기·쓰기가 실패해도 오류를 던지지 않음
class LoginMethodStorage {
  LoginMethodStorage(this._storage);

  final FlutterSecureStorage _storage;

  static const _key = 'login_method';

  /// 저장된 값이 없거나 읽지 못하면 null
  Future<LoginMethod?> read() async {
    try {
      final name = await _storage.read(key: _key);
      for (final method in LoginMethod.values) {
        if (method.name == name) return method;
      }
      return null;
    } on PlatformException {
      return null;
    }
  }

  Future<void> save(LoginMethod method) async {
    try {
      await _storage.write(key: _key, value: method.name);
    } on PlatformException {
      // 표시용 값이라 못 써도 로그인은 그대로 진행
    }
  }

  Future<void> clear() async {
    try {
      await _storage.delete(key: _key);
    } on PlatformException {
      // 다음 로그인 때 덮어씀
    }
  }
}
