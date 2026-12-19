import 'package:team_c_app/features/color_book/domain/entities/color_collection.dart';

class ParentColor {
  const ParentColor({
    required this.colorId,
    required this.name,
    required this.hexCode,
  });

  factory ParentColor.fromJson(Map<String, dynamic> json) => ParentColor(
    colorId: json['colorId'] as int,
    name: json['name'] as String,
    hexCode: json['hexCode'] as String,
  );

  final int colorId;
  final String name;
  final String hexCode;
}

class ColorDetail {
  const ColorDetail({
    required this.userColorId,
    required this.colorId,
    required this.colorName,
    required this.hexCode,
    required this.type,
    required this.acquiredDate,
    required this.verifyCount,
    this.representativePhotoUrl,
    this.parentColor1,
    this.parentColor2,
  });

  factory ColorDetail.fromJson(Map<String, dynamic> json) => ColorDetail(
    userColorId: json['userColorId'] as int,
    colorId: json['colorId'] as int,
    colorName: json['colorName'] as String,
    hexCode: json['hexCode'] as String,
    type: ColorCardType.fromServer(json['acquireType']),
    acquiredDate: json['acquiredDate'] as String,
    verifyCount: json['verifyCount'] as int,
    representativePhotoUrl: json['representativePhotoUrl'] as String?,
    // 일반 색은 부모 색이 없을 수 있어 null이면 변환하지 않는다
    parentColor1: json['parentColor1'] == null
        ? null
        : ParentColor.fromJson(json['parentColor1'] as Map<String, dynamic>),
    parentColor2: json['parentColor2'] == null
        ? null
        : ParentColor.fromJson(json['parentColor2'] as Map<String, dynamic>),
  );

  final int userColorId;
  final int colorId;
  final String colorName;
  final String hexCode;
  final ColorCardType type;
  final String acquiredDate;
  final int verifyCount;
  final String? representativePhotoUrl;
  final ParentColor? parentColor1;
  final ParentColor? parentColor2;
}
