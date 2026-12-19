import 'package:dio/dio.dart';
import 'package:team_c_app/core/error/app_exception.dart';

/// Dio 오류를 앱 공통 오류([AppException])로 바꿈.
///
/// DataSource에서 `catch (e) { throw toAppException(e); }`로 씀
AppException toAppException(Object error) {
  if (error is AppException) return error;
  if (error is! DioException) return const UnknownException();

  switch (error.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
    case DioExceptionType.connectionError:
      return const NetworkException();
    case DioExceptionType.badResponse:
      return _fromResponse(error.response);
    case DioExceptionType.cancel:
    case DioExceptionType.badCertificate:
    case DioExceptionType.unknown:
      return const UnknownException();
  }
}

AppException _fromResponse(Response<dynamic>? response) {
  final statusCode = response?.statusCode;
  final data = response?.data;

  // 오류 응답: { isSuccess: false, code, message, result: null }
  String? code;
  String? message;
  if (data is Map<String, dynamic>) {
    code = data['code']?.toString();
    message = data['message']?.toString();
  }

  if (statusCode == 401) {
    return message == null
        ? const UnauthorizedException()
        : UnauthorizedException(message);
  }

  return message == null
      ? ServerException(statusCode: statusCode, code: code)
      : ServerException(message: message, statusCode: statusCode, code: code);
}
