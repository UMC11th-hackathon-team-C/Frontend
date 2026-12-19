import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) {
  return TokenStorage(const FlutterSecureStorage());
});

/// 로그인 토큰을 기기의 보안 저장소에 보관함.
class TokenStorage {
  TokenStorage(this._storage);

  final FlutterSecureStorage _storage;

  static const _accessTokenKey = 'access_token';
  static const _refreshTokenKey = 'refresh_token';

  // 요청마다 저장소를 읽지 않도록 한 번 읽은 값을 들고 있음
  String? _accessToken;
  bool _loaded = false;

  Future<String?> readAccessToken() async {
    if (!_loaded) {
      _accessToken = await _storage.read(key: _accessTokenKey);
      _loaded = true;
    }
    return _accessToken;
  }

  Future<String?> readRefreshToken() => _storage.read(key: _refreshTokenKey);

  /// 로그인돼 있는지 (저장된 토큰이 있는지)
  Future<bool> hasToken() async => (await readAccessToken()) != null;

  Future<void> save({required String accessToken, String? refreshToken}) async {
    await _storage.write(key: _accessTokenKey, value: accessToken);
    if (refreshToken != null) {
      await _storage.write(key: _refreshTokenKey, value: refreshToken);
    } else {
      // 이전 로그인의 리프레시 토큰이 새 세션에 섞이지 않게 지움
      await _storage.delete(key: _refreshTokenKey);
    }
    _accessToken = accessToken;
    _loaded = true;
  }

  /// 로그아웃하거나 토큰이 만료됐을 때 지움
  Future<void> clear() async {
    await _storage.delete(key: _accessTokenKey);
    // 리프레시 토큰 삭제가 실패해도 지운 액세스 토큰이 캐시에 남지 않게 먼저 비움
    _accessToken = null;
    _loaded = true;
    try {
      await _storage.delete(key: _refreshTokenKey);
    } on PlatformException {
      // 액세스 토큰은 이미 지웠으니 로그아웃 흐름은 그대로 이어감
    }
  }

  /// 저장된 토큰이 [accessToken]일 때만 지우고, 지웠는지 돌려줌.
  /// 늦게 도착한 401이 그사이 새로 로그인한 토큰을 지우지 않게 함
  Future<bool> clearIfCurrent(String accessToken) async {
    if (await readAccessToken() != accessToken) return false;
    await clear();
    return true;
  }
}
