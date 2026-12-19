import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/features/collection/data/collection_calendar_mock.dart';
import 'package:team_c_app/features/collection/domain/entities/collection_calendar.dart';

/// 달(그 달 1일)마다 따로 불러오는 컬렉션 캘린더
final collectionCalendarProvider =
    FutureProvider.family<CollectionCalendar, DateTime>((ref, month) async {
      // shortcut: 목데이터는 2026년 10~12월뿐이라 다른 달은 빈 달력, API 연결 시 교체
      for (final response in collectionCalendarMocks) {
        final result = response['result'] as Map<String, dynamic>;
        if (result['year'] == month.year && result['month'] == month.month) {
          return CollectionCalendar.fromJson(result);
        }
      }
      return const CollectionCalendar(days: []);
    });
