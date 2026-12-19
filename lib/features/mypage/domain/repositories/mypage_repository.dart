import '../entities/mypage_summary_entity.dart';

/// 마이페이지 기능 목록. 구현은 `MypageRepositoryImpl`
abstract interface class MypageRepository {
  /// 프로필·통계를 한 번에 모아 옴
  Future<MypageSummaryEntity> getSummary();
}
