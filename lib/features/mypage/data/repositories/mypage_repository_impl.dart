import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/core/storage/login_method_storage.dart';

import '../../domain/entities/mypage_summary_entity.dart';
import '../../domain/repositories/mypage_repository.dart';
import '../datasources/mypage_remote_data_source.dart';
import '../dtos/mypage_color_dto.dart';
import '../dtos/mypage_day_dto.dart';
import '../dtos/mypage_profile_dto.dart';

final mypageRepositoryProvider = Provider<MypageRepository>((ref) {
  return MypageRepositoryImpl(
    ref.watch(mypageRemoteDataSourceProvider),
    ref.watch(loginMethodStorageProvider),
  );
});

/// 내 정보·도감·월간 기록 API를 같이 불러 화면용 값으로 묶음
class MypageRepositoryImpl implements MypageRepository {
  MypageRepositoryImpl(this._remote, this._loginMethodStorage);

  final MypageRemoteDataSource _remote;
  final LoginMethodStorage _loginMethodStorage;

  @override
  Future<MypageSummaryEntity> getSummary() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // 이번 주 월요일
    final weekStart = DateTime(
      today.year,
      today.month,
      today.day - (today.weekday - DateTime.monday),
    );

    // 주가 두 달에 걸치면 지난달 기록도 필요함
    final months = [
      if (weekStart.month != today.month) weekStart,
      today,
    ];

    // 하나라도 실패하면 전체를 실패로 봄
    final results = await Future.wait<Object?>([
      _remote.getProfile(),
      _remote.getColors(),
      Future.wait([
        for (final month in months)
          _remote.getMonthlyDays(year: month.year, month: month.month),
      ]),
      _loginMethodStorage.read(),
    ]);
    final profile = results[0] as MypageProfileDto;
    final colors = results[1] as List<MypageColorDto>;
    final monthlyDays = results[2] as List<List<MypageDayDto>>;
    final loginMethod = results[3] as LoginMethod?;

    final weekVerifiedDates = {
      for (final days in monthlyDays)
        for (final day in days)
          if (day.isVerified &&
              !day.date.isBefore(weekStart) &&
              !day.date.isAfter(today))
            DateTime(day.date.year, day.date.month, day.date.day),
    };

    return MypageSummaryEntity(
      nickname: profile.nickname ?? '',
      isKakaoAccount: loginMethod == LoginMethod.kakao,
      verifiedDayCount: profile.verifiedDayCount,
      weekVerifiedCount: weekVerifiedDates.length,
      colorCount: profile.colorCount,
      colorHexes: [for (final color in colors) color.hexCode],
    );
  }
}
