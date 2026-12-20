import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/today_color_draw_entity.dart';
import '../../domain/repositories/today_color_draw_repository.dart';

/// API 연결 전 오늘 결과를 기기에 저장하는 예시 구현입니다.
///
/// 현재는 빨강을 반환합니다. API 연결 후에는 이 구현만 API 기반으로 교체하면
/// 스플래시와 화면에서 사용하는 조회·뽑기 계약은 유지할 수 있습니다.
class TodayColorDrawRepositoryImpl implements TodayColorDrawRepository {
  TodayColorDrawRepositoryImpl({
    TodayColorDrawStorage? storage,
    DateTime Function()? now,
  }) : _storage = storage ?? _SharedPreferencesTodayColorDrawStorage(),
       _now = now ?? DateTime.now;

  // API 연동 이전 데모 저장값이 API 결과 확인을 건너뛰게 하지 않도록
  // 새 키를 사용합니다.
  static const _resultStorageKey = 'today_color_draw.api_result.v1';

  final TodayColorDrawStorage _storage;
  final DateTime Function() _now;
  Future<TodayColorDrawEntity>? _pendingDraw;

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
  Future<TodayColorDrawEntity> drawTodayColor() async {
    var pendingDraw = _pendingDraw;
    if (pendingDraw != null) {
      final pendingResult = await pendingDraw;
      if (_isToday(pendingResult.drawDate)) return pendingResult;
    }

    pendingDraw = _pendingDraw;
    if (pendingDraw != null) return pendingDraw;

    final draw = _drawTodayColor();
    _pendingDraw = draw;
    try {
      return await draw;
    } finally {
      if (identical(_pendingDraw, draw)) _pendingDraw = null;
    }
  }

  Future<TodayColorDrawEntity> _drawTodayColor() async {
    final existingDraw = await fetchTodayDraw();
    if (existingDraw != null) return existingDraw;

    final now = _now();
    final result = TodayColorDrawEntity(
      drawDate: DateTime(now.year, now.month, now.day),
      colorName: '빨강',
      colorHexCode: '#FFA8A0',
    );

    await saveTodayDraw(result);

    return result;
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
