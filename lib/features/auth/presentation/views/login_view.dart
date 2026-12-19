import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/core/widgets/common_app_bar.dart';
import 'package:team_c_app/core/widgets/common_logo.dart';
import 'package:team_c_app/features/color_draw/presentation/providers/today_color_draw_repository_provider.dart';

import '../view_models/login_view_model.dart';
import '../widgets/auth_character.dart';
import '../widgets/auth_gradient_background.dart';
import '../widgets/auth_greeting_chip.dart';
import '../widgets/login/login_form.dart';
import '../widgets/login/login_kakao_button.dart';
import '../widgets/login/login_or_divider.dart';
import '../widgets/login/login_sign_up_row.dart';
import '../widgets/login/login_title.dart';
import 'sign_up_view.dart';

/// 로그인 화면.
///
/// 각 조각은 `widgets/`에 있고, 여기서는 위에서 아래로 순서와 간격만 잡음.
/// 간격은 피그마(390 × 844) 기준. 화면이 짧거나 키보드가 올라오면
/// 내용만 스크롤됨 (배경은 고정)
class LoginView extends ConsumerStatefulWidget {
  const LoginView({super.key});

  // 이 화면이 뜨자마자 보이는 이미지 전부
  static const _imagePaths = [
    AuthGradientBackground.loginImagePath,
    AuthCharacter.imagePath,
    CommonLogo.asset,
    AuthGreetingChip.ballAsset,
    LoginForm.idIconAsset,
    LoginForm.passwordIconAsset,
  ];

  /// 이 화면의 이미지를 미리 올려 둠 (스플래시가 넘어오기 전에 부름).
  /// 안 그러면 화면이 뜬 뒤에 이미지가 하나씩 늦게 나타나 깜빡여 보임
  static Future<void> precacheImages(BuildContext context) {
    return Future.wait([
      for (final path in _imagePaths) precacheImage(AssetImage(path), context),
    ]);
  }

  @override
  ConsumerState<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends ConsumerState<LoginView> {
  // 세로 간격 (위 조각의 아래 → 아래 조각의 위)
  static const _gapLogoToChip = 18.0; // 상단 바가 64에서 끝나고 칩 top 82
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
    ref.read(loginProvider.notifier).login(loginId: id, password: password);
  }

  // 오늘 색을 아직 안 뽑았으면 색 뽑기로, 뽑았으면 홈으로
  Future<void> _goAfterLogin() async {
    var destination = '/color-draw/today';
    try {
      final todayDraw = await ref
          .read(todayColorDrawRepositoryProvider)
          .fetchTodayDraw();
      if (todayDraw != null) destination = '/home';
    } catch (_) {
      // 조회 실패 시 색 뽑기 화면에서 다시 확인할 수 있게 함
    }

    if (!mounted) return;
    context.go(destination);
  }

  void _onKakaoLogin() {
    FocusScope.of(context).unfocus();
    ref.read(loginProvider.notifier).loginWithKakao();
  }

  void _onSignUp() {
    // 로그인 요청 중에 넘어가면 성공 시 가입 화면이 통째로 갈아 끼워짐
    final loginState = ref.read(loginProvider);
    if (loginState.isLoading || loginState.isKakaoLoading) return;
    FocusScope.of(context).unfocus();
    // push로 쌓아서 회원가입에서 뒤로 가면 로그인으로 돌아옴
    context.push('/auth/signup');
  }

  @override
  Widget build(BuildContext context) {
    final loginState = ref.watch(loginProvider);

    // 로그인에 성공하면 색 뽑기나 홈으로 (카카오 첫 가입은 닉네임 설정으로).
    // go로 갈아 끼워서 뒤로 가도 로그인으로 안 돌아옴
    ref.listen(loginProvider.select((s) => s.isLoggedIn), (_, isLoggedIn) {
      if (!isLoggedIn) return;
      if (ref.read(loginProvider).needsNickname) {
        context.go('/auth/nickname');
      } else {
        _goAfterLogin();
      }
    });

    ref.listen(loginProvider.select((s) => s.kakaoErrorMessage), (_, message) {
      if (message == null) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    });

    final safePadding = MediaQuery.paddingOf(context);
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;
    // 상단 바(로고)가 시작하는 높이. 상태바가 높은 기기에서는 그만큼 내려감
    final topPadding = CommonAppBar.topOffsetOf(context);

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
                  const CommonAppBar.logo(primary: false),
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
                        LoginForm(
                          onSubmit: _onLogin,
                          onEdited: ref.read(loginProvider.notifier).clearError,
                          isLoading: loginState.isLoading,
                          errorMessage: loginState.errorMessage,
                        ),
                        const SizedBox(height: _gapFormToDivider),
                        const LoginOrDivider(),
                        const SizedBox(height: _gapDividerToKakao),
                        LoginKakaoButton(
                          onPressed: _onKakaoLogin,
                          isLoading: loginState.isKakaoLoading,
                        ),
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
