import '../../domain/entities/color_verification_result.dart';
import '../dtos/color_verification_dto.dart';

/// 대표색 최대 개수 (백엔드 확인: 최대 5개). 카드 한 줄(폭 222)도 5개까지 들어감
const maxRepresentativeColors = 5;

/// DTO → Entity
extension ColorVerificationDtoMapper on ColorVerificationDto {
  ColorVerificationResult toEntity() {
    // 서버는 최대 5개지만, 혹시 더 와도 줄이 넘치지 않게 5개에서 자름
    final colors = representativeColors.take(maxRepresentativeColors).toList();

    // 서버는 1부터, 화면은 0부터 셈. 범위를 벗어나면 표시하지 않음
    final index = matchedIndex == null ? null : matchedIndex! - 1;
    final validIndex = index != null && index >= 0 && index < colors.length
        ? index
        : null;

    return ColorVerificationResult(
      isSuccess: isVerified,
      // 없으면 빈 값. 화면에서 오늘의 색 저장값으로 채움
      colorName: targetColorName ?? '',
      colorHexCode: targetColorHexCode ?? '',
      representativeColorHexCodes: colors,
      matchedIndex: validIndex,
      userColorId: userColorId,
    );
  }
}
