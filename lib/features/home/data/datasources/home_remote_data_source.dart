import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:team_c_app/features/color_draw/data/repositories/today_mission_repository_impl.dart';
import 'package:team_c_app/features/color_draw/domain/entities/today_mission_entity.dart';
import 'package:team_c_app/features/color_draw/domain/repositories/today_mission_repository.dart';
import 'package:team_c_app/features/collection/data/repositories/collection_repository.dart';
import 'package:team_c_app/features/collection/domain/entities/collection_calendar.dart';

final homeRemoteDataSourceProvider = Provider<HomeRemoteDataSource>((ref) {
  return HomeRemoteDataSourceImpl(
    ref.watch(authRemoteDataSourceProvider),
    ref.watch(todayMissionRepositoryProvider),
    ref.watch(collectionRepositoryProvider),
  );
});

/// 홈에서 필요한 프로필과 오늘 미션 API를 연결합니다.
abstract interface class HomeRemoteDataSource {
  Future<String?> fetchNickname();

  Future<TodayMissionEntity> fetchTodayMission();

  Future<CollectionCalendar> fetchCalendar(DateTime month);
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  const HomeRemoteDataSourceImpl(
    this._authRemoteDataSource,
    this._todayMissionRepository,
    this._collectionRepository,
  );

  final AuthRemoteDataSource _authRemoteDataSource;
  final TodayMissionRepository _todayMissionRepository;
  final CollectionRepository _collectionRepository;

  @override
  Future<String?> fetchNickname() async {
    final nickname = (await _authRemoteDataSource.getMe()).nickname?.trim();
    return nickname == null || nickname.isEmpty ? null : nickname;
  }

  @override
  Future<TodayMissionEntity> fetchTodayMission() =>
      _todayMissionRepository.fetchTodayMission();

  @override
  Future<CollectionCalendar> fetchCalendar(DateTime month) =>
      _collectionRepository.fetchCalendar(month);
}
