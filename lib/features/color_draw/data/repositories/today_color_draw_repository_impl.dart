import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/today_color_draw_entity.dart';
import '../../domain/repositories/today_color_draw_repository.dart';

/// 서버에서 받은 오늘 결과를 기기에 기록함 (색 뽑기 화면 재진입 확인용)
class TodayColorDrawRepositoryImpl implements TodayColorDrawRepository {
  TodayColorDrawRepositoryImpl({
    TodayColorDrawStorage? storage,
    DateTime Function()? now,
  }) : _storage = storage ?? _SharedPreferencesTodayColorDrawStorage(),
       _now = now ?? DateTime.now;

  // 예전 키에 남은 값과 섞이지 않게 새 키를 씀
  static const _resultStorageKey = 'today_color_draw.api_result.v1';

  final TodayColorDrawStorage _storage;
  final DateTime Function() _now;

  @override
  Future<TodayColorDrawEntity?> fetchTodayDraw() async {
    final storedResult = await _storage.read(_resultStorageKey);
    if (storedResult == null) return null;

    try {
      final json = jsonDecode(storedResult) as Map<String, dynamic>;
      final result = TodayColorDrawEntity(
        drawDate: DateTime.parse(json['drawDate'] as String),
        colorName: json['colorName'] as String,
        colorHexCode: json['colorHexCode'] as String,
        missionId: json['missionId'] as int?,
      );

      return _isToday(result.drawDate) ? result : null;
    } on FormatException {
      await _storage.remove(_resultStorageKey);
      return null;
    } on TypeError {
      await _storage.remove(_resultStorageKey);
      return null;
    }
  }

  @override
  Future<void> saveTodayDraw(TodayColorDrawEntity result) => _storage.write(
    _resultStorageKey,
    jsonEncode({
      'drawDate': _dateKey(result.drawDate),
      'colorName': result.colorName,
      'colorHexCode': result.colorHexCode,
      'missionId': result.missionId,
    }),
  );

  bool _isToday(DateTime date) {
    final now = _now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  String _dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}

/// 저장 구현을 바꿔도 Repository와 화면 계약을 유지하기 위한 로컬 저장소입니다.
abstract interface class TodayColorDrawStorage {
  Future<String?> read(String key);

  Future<void> write(String key, String value);

  Future<void> remove(String key);
}

class _SharedPreferencesTodayColorDrawStorage implements TodayColorDrawStorage {
  final _preferences = SharedPreferencesAsync();

  @override
  Future<String?> read(String key) => _preferences.getString(key);

  @override
  Future<void> write(String key, String value) =>
      _preferences.setString(key, value);

  @override
  Future<void> remove(String key) => _preferences.remove(key);
}
