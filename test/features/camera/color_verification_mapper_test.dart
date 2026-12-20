import 'package:flutter_test/flutter_test.dart';
import 'package:team_c_app/features/camera/data/dtos/color_verification_dto.dart';
import 'package:team_c_app/features/camera/data/mappers/color_verification_mapper.dart';

void main() {
  Map<String, dynamic> response({Object? matchedIndex, bool verified = true}) {
    return {
      'isVerified': verified,
      'targetColor': {'name': '빨강', 'hexCode': '#FFA8A0'},
      'representativeColors': [
        '#8C7A6B',
        '#D32F2F',
        '#F5EFE6',
        '#4A5568',
        '#D6C7B2',
      ],
      'matchedIndex': matchedIndex,
      'similarityScore': 94.5,
      'photoUrl': verified ? 'https://example.com/photo.jpg' : null,
      'userColorId': verified ? 1 : null,
    };
  }

  test('서버의 matchedIndex(1부터)를 0부터 세는 위치로 바꾼다', () {
    final result = ColorVerificationDto.fromJson(response(matchedIndex: 2))
        .toEntity();

    expect(result.isSuccess, isTrue);
    expect(result.colorName, '빨강');
    expect(result.colorHexCode, '#FFA8A0');
    expect(result.representativeColorHexCodes, hasLength(5));
    expect(result.matchedIndex, 1);
    expect(result.userColorId, 1);
  });

  test('인증 실패 응답은 일치 위치와 도감 ID가 없다', () {
    final result = ColorVerificationDto.fromJson(response(verified: false))
        .toEntity();

    expect(result.isSuccess, isFalse);
    expect(result.matchedIndex, isNull);
    expect(result.isSavedToCollection, isFalse);
  });

  test('실패 응답에 targetColor가 없어도 읽는다', () {
    final json = response(verified: false)..remove('targetColor');
    final result = ColorVerificationDto.fromJson(json).toEntity();

    expect(result.isSuccess, isFalse);
    expect(result.colorName, isEmpty);
    expect(result.colorHexCode, isEmpty);
  });

  test('대표색은 최대 5개까지만 쓴다', () {
    final json = response(matchedIndex: 2)
      ..['representativeColors'] = [
        '#111111',
        '#222222',
        '#333333',
        '#444444',
        '#555555',
        '#666666',
        '#777777',
      ];
    final result = ColorVerificationDto.fromJson(json).toEntity();

    expect(result.representativeColorHexCodes, hasLength(5));
    expect(result.matchedIndex, 1);
  });

  test('범위를 벗어난 matchedIndex는 표시하지 않는다', () {
    expect(
      ColorVerificationDto.fromJson(response(matchedIndex: 0))
          .toEntity()
          .matchedIndex,
      isNull,
    );
    expect(
      ColorVerificationDto.fromJson(response(matchedIndex: 6))
          .toEntity()
          .matchedIndex,
      isNull,
    );
  });
}
