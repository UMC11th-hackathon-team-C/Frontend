import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakao_flutter_sdk_user/kakao_flutter_sdk_user.dart';
import 'package:team_c_app/core/error/app_exception.dart';

final kakaoAuthDataSourceProvider = Provider<KakaoAuthDataSource>((ref) {
  return KakaoAuthDataSourceImpl();
});

abstract interface class KakaoAuthDataSource {
  /// 카카오 로그인 창을 띄워 카카오 액세스 토큰을 받음.
  /// 사용자가 창을 닫으면 null
  Future<String?> login();

  /// 기기에 남은 카카오 로그인 정보를 지움. 실패해도 오류를 던지지 않음
  Future<void> logout();
}

class KakaoAuthDataSourceImpl implements KakaoAuthDataSource {
  static const _logoutTimeout = Duration(seconds: 3);
  static const _failMessage = '카카오 로그인에 실패했어요. 다시 시도해 주세요.';

  @override
  Future<String?> login() async {
    try {
      final token = await _requestToken();
      return token?.accessToken;
    } on AppException {
      rethrow;
    } catch (e) {
      if (kDebugMode) debugPrint('[kakao] login failed: $e');
      throw const UnknownException(_failMessage);
    }
  }

  @override
  Future<void> logout() async {
    try {
      await UserApi.instance.logout().timeout(_logoutTimeout);
    } catch (e) {
      // 자체 로그인 사용자는 카카오 토큰이 없어서 실패함. 무시
      if (kDebugMode) debugPrint('[kakao] logout skipped: $e');
    }
  }

  // 카카오톡이 있으면 카카오톡으로, 없거나 실패하면 카카오 계정(웹)으로 로그인
  Future<OAuthToken?> _requestToken() async {
    if (await isKakaoTalkInstalled()) {
      try {
        return await UserApi.instance.loginWithKakaoTalk();
      } catch (e) {
        if (_isCanceled(e)) return null;
        // 카카오톡에 로그인돼 있지 않은 경우 등은 계정 로그인으로 넘어감
        if (kDebugMode) debugPrint('[kakao] talk login failed: $e');
      }
    }

    try {
      return await UserApi.instance.loginWithKakaoAccount();
    } catch (e) {
      if (_isCanceled(e)) return null;
      rethrow;
    }
  }

  bool _isCanceled(Object e) {
    if (e is PlatformException) return e.code == 'CANCELED';
    if (e is KakaoAuthException) return e.error == AuthErrorCause.accessDenied;
    return false;
  }
}
