import '../../domain/entities/today_mission_entity.dart';

/// `GET /api/missions/today`의 result 객체입니다.
class TodayMissionResponseDto {
  const TodayMissionResponseDto({
    required this.missionId,
    required this.missionDate,
    required this.colorId,
    required this.colorName,
    required this.hexCode,
    required this.isVerified,
    required this.sourceType,
    required this.tomorrowColor,
  });

  factory TodayMissionResponseDto.fromJson(Map<String, dynamic> json) {
    final tomorrowColorJson = json['tomorrowColor'];
    return TodayMissionResponseDto(
      missionId: json['missionId'] as int,
      missionDate: DateTime.parse(json['missionDate'] as String),
      colorId: json['colorId'] as int,
      colorName: json['colorName'] as String,
      hexCode: json['hexCode'] as String,
      isVerified: json['isVerified'] as bool,
      sourceType: json['sourceType'] as String,
      tomorrowColor: tomorrowColorJson == null
          ? null
          : TomorrowColorResponseDto.fromJson(
              tomorrowColorJson as Map<String, dynamic>,
            ),
    );
  }

  final int missionId;
  final DateTime missionDate;
  final int colorId;
  final String colorName;
  final String hexCode;
  final bool isVerified;
  final String sourceType;
  final TomorrowColorResponseDto? tomorrowColor;

  TodayMissionEntity toEntity() => TodayMissionEntity(
    missionId: missionId,
    missionDate: missionDate,
    colorId: colorId,
    colorName: colorName,
    hexCode: hexCode,
    isVerified: isVerified,
    sourceType: sourceType,
    tomorrowColor: tomorrowColor?.toEntity(),
  );
}

class TomorrowColorResponseDto {
  const TomorrowColorResponseDto({
    required this.colorId,
    required this.name,
    required this.hexCode,
  });

  factory TomorrowColorResponseDto.fromJson(Map<String, dynamic> json) =>
      TomorrowColorResponseDto(
        colorId: json['colorId'] as int,
        name: json['name'] as String,
        hexCode: json['hexCode'] as String,
      );

  final int colorId;
  final String name;
  final String hexCode;

  TomorrowColorEntity toEntity() =>
      TomorrowColorEntity(colorId: colorId, name: name, hexCode: hexCode);
}
