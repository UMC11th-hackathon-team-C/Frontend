import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/features/collection/data/repositories/collection_repository.dart';
import 'package:team_c_app/features/collection/domain/entities/collection_calendar.dart';

// autoDispose: 로그아웃 등으로 화면을 벗어나면 캐시를 버려 다른 계정에 이전 계정 데이터가 안 보이게 함
final collectionCalendarProvider = FutureProvider.autoDispose
    .family<CollectionCalendar, DateTime>((ref, month) async {
      return ref.watch(collectionRepositoryProvider).fetchCalendar(month);
    });
