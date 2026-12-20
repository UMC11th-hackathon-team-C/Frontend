import 'package:flutter_test/flutter_test.dart';
import 'package:team_c_app/features/camera/data/datasources/color_verification_remote_data_source.dart';

void main() {
  test('파일 앞부분이 PNG 시그니처면 PNG로 본다', () {
    expect(
      isPngBytes([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]),
      isTrue,
    );
  });

  test('JPEG(FF D8 FF)나 짧은 파일은 PNG가 아니다', () {
    expect(isPngBytes([0xFF, 0xD8, 0xFF, 0xE0]), isFalse);
    expect(isPngBytes([0x89, 0x50]), isFalse);
  });
}
