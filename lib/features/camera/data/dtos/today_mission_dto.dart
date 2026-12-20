import '../../domain/entities/today_mission_color.dart';

/// GET /api/missions/today 응답의 result 중 화면에 쓰는 것만
class TodayMissionDto {
  const TodayMissionDto({required this.colorName, required this.hexCode});

  factory TodayMissionDto.fromJson(Map<String, dynamic> json) {
    return TodayMissionDto(
      colorName: json['colorName'] as String,
      hexCode: json['hexCode'] as String,
    );
  }

  final String colorName;
  final String hexCode;

  TodayMissionColor toEntity() =>
      TodayMissionColor(name: colorName, hexCode: hexCode);
}
