import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:team_c_app/features/collection/data/repositories/collection_repository.dart';
import 'package:team_c_app/features/collection/domain/entities/collection_calendar.dart';

final collectionCalendarProvider =
    FutureProvider.family<CollectionCalendar, DateTime>((ref, month) async {
      return ref.watch(collectionRepositoryProvider).fetchCalendar(month);
    });
