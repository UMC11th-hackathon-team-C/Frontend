import '../../domain/entities/auth_token_entity.dart';
import '../dtos/auth_token_dto.dart';

/// DTO → Entity
extension AuthTokenDtoMapper on AuthTokenDto {
  AuthTokenEntity toEntity() {
    return AuthTokenEntity(
      accessToken: accessToken,
      needsNickname: needsNickname,
    );
  }
}
