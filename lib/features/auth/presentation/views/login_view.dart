import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimens.dart';
import '../widgets/auth_character.dart';
import '../widgets/auth_gradient_background.dart';
import '../widgets/auth_greeting_chip.dart';
import '../widgets/login/login_form.dart';
import '../widgets/login/login_kakao_button.dart';
import '../widgets/login/login_logo.dart';
import '../widgets/login/login_or_divider.dart';
import '../widgets/login/login_sign_up_row.dart';
import '../widgets/login/login_title.dart';
import 'sign_up_view.dart';

/// 로그인 화면.
///
/// 각 조각은 `widgets/`에 있고, 여기서는 위에서 아래로 순서와 간격만 잡음.
/// 간격은 피그마(390 × 844) 기준. 화면이 짧거나 키보드가 올라오면
/// 내용만 스크롤됨 (배경은 고정)
class LoginView extends StatefulWidget {
  const LoginView({super.key});

  // 이 화면이 뜨자마자 보이는 이미지 전부
  static const _imagePaths = [
    AuthGradientBackground.loginImagePath,
    AuthCharacter.imagePath,
    LoginLogo.asset,
    AuthGreetingChip.ballAsset,
    LoginForm.idIconAsset,
    LoginForm.passwordIconAsset,
    LoginKakaoButton.iconAsset,
  ];

  /// 이 화면의 이미지를 미리 올려 둠 (스플래시가 넘어오기 전에 부름).
  /// 안 그러면 화면이 뜬 뒤에 이미지가 하나씩 늦게 나타나 깜빡여 보임
  static Future<void> precacheImages(BuildContext context) {
    return Future.wait([
      for (final path in _imagePaths) precacheImage(AssetImage(path), context),
    ]);
  }

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  // 로고 top 30. 상태바가 로고를 가리는 기기에서는 상태바 아래로 8 띄움
  static const _logoTop = 30.0;
  static const _logoGapFromStatusBar = 8.0;

  // 세로 간격 (위 조각의 아래 → 아래 조각의 위)
  static const _gapLogoToChip = 29.0; // 칩 top 82
  static const _gapChipToTitle = 21.0; // 제목·부제 묶음 top 136
  static const _gapTitleToCharacter = 28.0; // 캐릭터 top 258
  static const _gapCharacterToForm = 28.0; // 입력칸 top 476
  static const _gapFormToDivider = 19.0; // "또는" top 683
  static const _gapDividerToKakao = 14.0; // 카카오 버튼 top 714
  static const _gapKakaoToSignUp = 12.0;
  static const _bottomPadding = 16.0;

  bool _signUpImagesPrecached = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_signUpImagesPrecached) return;
    _signUpImagesPrecached = true;
    // 회원가입 화면 이미지를 미리 올려 둠.
    // 안 그러면 넘어갔을 때 배경과 캐릭터가 따로따로 늦게 뜸
    precacheImage(
      const AssetImage(AuthGradientBackground.signUpImagePath),
      context,
    );
    precacheImage(const AssetImage(SignUpView.characterImagePath), context);
  }

  void _onLogin(String id, String password) {
    // TODO: 자체 로그인 API 연동. 지금은 검사 없이 바로 홈으로 보냄.
    // API가 붙으면 로그인에 성공했을 때만 이동하게 바꿈
    // go로 갈아 끼워서 홈에서 뒤로 가도 로그인으로 안 돌아옴
    context.goNamed('home');
  }

  void _onKakaoLogin() {
    FocusScope.of(context).unfocus();
    // TODO: 카카오 로그인 연동. 서버가 처음 온 사용자라고 할 때만 닉네임 설정으로 보냄.
    // 지금은 화면 확인용으로 항상 닉네임 설정으로 이동
    context.pushNamed('nickname');
  }

  void _onSignUp() {
    FocusScope.of(context).unfocus();
    // push로 쌓아서 회원가입에서 뒤로 가면 로그인으로 돌아옴
    context.pushNamed('signup');
  }

  @override
  Widget build(BuildContext context) {
    final safePadding = MediaQuery.paddingOf(context);
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;
    final topPadding = math.max(
      _logoTop,
      safePadding.top + _logoGapFromStatusBar,
    );

    return Scaffold(
      backgroundColor: AppColors.bgScreen,
      // 키보드가 올라와도 배경이 밀리거나 찌그러지지 않게 함.
      // 대신 아래에서 내용 영역만 키보드 높이만큼 줄임
      resizeToAvoidBottomInset: false,
      body: GestureDetector(
        // 빈 곳을 누르면 키보드를 내림
        onTap: () => FocusScope.of(context).unfocus(),
        child: AuthGradientBackground(
          child: Padding(
            padding: EdgeInsets.only(bottom: keyboardHeight),
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.only(
                top: topPadding,
                bottom: _bottomPadding + safePadding.bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const LoginLogo(),
                  const SizedBox(height: _gapLogoToChip),
                  const Center(
                    child: AuthGreetingChip(text: '오늘의 색이 기다리고 있어요'),
                  ),
                  const SizedBox(height: _gapChipToTitle),
                  const LoginTitle(),
                  const SizedBox(height: _gapTitleToCharacter),
                  const Center(child: AuthCharacter()),
                  const SizedBox(height: _gapCharacterToForm),
                  // 여기부터는 좌우 여백 20 안에 들어감
                  Padding(
                    padding: AppLayout.screenInsets,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        LoginForm(onSubmit: _onLogin),
                        const SizedBox(height: _gapFormToDivider),
                        const LoginOrDivider(),
                        const SizedBox(height: _gapDividerToKakao),
                        LoginKakaoButton(onPressed: _onKakaoLogin),
                        const SizedBox(height: _gapKakaoToSignUp),
                        LoginSignUpRow(onTap: _onSignUp),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
