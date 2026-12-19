/// 앱 공통 오류 타입.
///
/// DataSource나 Repository에서 발생한 오류를 이 타입으로 바꿔서 던지고,
/// ViewModel은 이 타입만 처리한다. [message]는 사용자에게 보여 줄 문구다.
sealed class AppException implements Exception {
  const AppException(this.message);

  /// 원인을 사용자가 고칠 수 없을 때 보여 주는 기본 문구
  static const defaultMessage = '잠시 후 다시 시도해 주세요.';

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// 인터넷 연결이 없거나 요청 시간이 초과된 경우.
class NetworkException extends AppException {
  const NetworkException([super.message = '네트워크 연결을 확인해 주세요.']);
}

/// 서버가 오류 응답을 준 경우.
///
/// [statusCode]는 HTTP 상태 코드, [code]는 서버가 내려 주는 오류 코드다.
class ServerException extends AppException {
  const ServerException({
    String message = AppException.defaultMessage,
    this.statusCode,
    this.code,
  }) : super(message);

  final int? statusCode;
  final String? code;

  @override
  String toString() => '$runtimeType($statusCode, $code): $message';
}

/// 로그인이 필요하거나 인증이 만료된 경우.
class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = '다시 로그인해 주세요.']);
}

/// 위 경우에 해당하지 않는 오류.
class UnknownException extends AppException {
  const UnknownException([super.message = AppException.defaultMessage]);
}
