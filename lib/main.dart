import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kakao_flutter_sdk_user/kakao_flutter_sdk_user.dart';

import 'app/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();
  await KakaoSdk.init(nativeAppKey: dotenv.env['KAKAO_NATIVE_APP_KEY'] ?? '');

  runApp(
    ProviderScope(
      // Riverpod 기본 자동 재시도를 끔. 켜져 있으면 실패해도 계속 불러오는 중이라
      // 새로고침이 안 끝나고 오류 화면도 안 뜸 (다시 시도는 오류 화면 버튼으로)
      retry: (retryCount, error) => null,
      child: const App(),
    ),
  );
}
