import '../../domain/entities/color_verification_result.dart';
import '../dtos/color_verification_dto.dart';

/// DTO → Entity
extension ColorVerificationDtoMapper on ColorVerificationDto {
  ColorVerificationResult toEntity() {
    // 서버는 1부터, 화면은 0부터 셈. 범위를 벗어나면 표시하지 않음
    final index = matchedIndex == null ? null : matchedIndex! - 1;
    final validIndex =
        index != null && index >= 0 && index < representativeColors.length
        ? index
        : null;

    return ColorVerificationResult(
      isSuccess: isVerified,
      // 없으면 빈 값. 화면에서 오늘의 색 저장값으로 채움
      colorName: targetColorName ?? '',
      colorHexCode: targetColorHexCode ?? '',
      representativeColorHexCodes: representativeColors,
      matchedIndex: validIndex,
      userColorId: userColorId,
    );
  }
}
