import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimens.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/common_button.dart';
import '../widgets/auth_character.dart';
import '../widgets/auth_gradient_background.dart';
import '../widgets/auth_text_field.dart';

/// 로그인 화면.
///
/// 위에서부터 로고 → 안내 칩 → 제목·부제 → 캐릭터 → 입력칸 → 로그인 버튼
/// → 카카오 버튼 → 회원가입 순서. 간격은 피그마(393 × 852) 기준이고,
/// 화면이 짧거나 키보드가 올라오면 내용만 스크롤됨 (배경은 고정)
class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  // 피그마 로그인 프레임 너비
  static const _designWidth = 393.0;

  static const _logoAsset = 'assets/images/logo.png';
  static const _ballAsset = 'assets/icons/auth_login_ball.png';
  static const _idIconAsset = 'assets/icons/auth_login_user.png';
  static const _passwordIconAsset = 'assets/icons/auth_login_lock.png';
  static const _kakaoIconAsset = 'assets/icons/kakao_icon.png';

  // 로고: 피그마 left 24, top 30, 너비 72
  static const _logoLeft = 24.0;
  static const _logoTop = 30.0;
  static const _logoWidth = 72.0;
  // 상태바가 로고를 가리는 기기에서는 상태바 아래로 이만큼 띄움
  static const _logoGapFromStatusBar = 8.0;

  // 세로 간격 (위 요소의 아래 → 아래 요소의 위)
  static const _gapLogoToChip = 30.0;
  static const _gapTitleToSubtitle = 6.0;
  static const _gapSubtitleToCharacter = 28.0;
  static const _gapCharacterToFields = 30.0;
  static const _gapKakaoToSignUp = 12.0;
  static const _bottomPadding = 16.0;

  final _idController = TextEditingController();
  final _passwordController = TextEditingController();

  // 아이디·비밀번호가 둘 다 있어야 로그인 버튼이 켜짐
  bool _canSubmit = false;

  @override
  void initState() {
    super.initState();
    _idController.addListener(_updateCanSubmit);
    _passwordController.addListener(_updateCanSubmit);
  }

  void _updateCanSubmit() {
    final canSubmit =
        _idController.text.trim().isNotEmpty &&
        _passwordController.text.isNotEmpty;
    if (canSubmit != _canSubmit) setState(() => _canSubmit = canSubmit);
  }

  @override
  void dispose() {
    _idController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLogin() {
    FocusScope.of(context).unfocus();
    // TODO: 자체 로그인 API 연동
  }

  void _onKakaoLogin() {
    // TODO: 카카오 로그인 연동
  }

  void _onSignUp() {
    // TODO: 회원가입 화면으로 이동
  }

  @override
  Widget build(BuildContext context) {
    final safePadding = MediaQuery.paddingOf(context);
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;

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
            child: LayoutBuilder(
              builder: (context, constraints) {
                // 피그마보다 좁은 화면에서만 캐릭터를 같은 비율로 줄임
                final scale = math.min(
                  constraints.maxWidth / _designWidth,
                  1.0,
                );
                final logoTop = math.max(
                  _logoTop,
                  safePadding.top + _logoGapFromStatusBar,
                );

                return SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.only(
                    top: logoTop,
                    bottom: _bottomPadding + safePadding.bottom,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(left: _logoLeft),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Image(
                            image: AssetImage(_logoAsset),
                            width: _logoWidth,
                            semanticLabel: '물듦',
                          ),
                        ),
                      ),
                      const SizedBox(height: _gapLogoToChip),
                      const Center(child: _GreetingChip(ballAsset: _ballAsset)),
                      const SizedBox(height: AppLayout.gap16),
                      Text(
                        '회색 하루를\n물들여 볼까요?',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.titleL.copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: _gapTitleToSubtitle),
                      Text(
                        '매일 하나의 색을 찾아 사진으로 남겨요',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyM.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: _gapSubtitleToCharacter),
                      Center(child: AuthCharacter(scale: scale)),
                      const SizedBox(height: _gapCharacterToFields),
                      Padding(
                        padding: AppLayout.screenInsets,
                        child: _buildForm(),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthTextField(
                controller: _idController,
                hintText: '아이디',
                iconAsset: _idIconAsset,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username],
              ),
              const SizedBox(height: AppLayout.gap12),
              AuthTextField(
                controller: _passwordController,
                hintText: '비밀번호',
                iconAsset: _passwordIconAsset,
                obscureText: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onSubmitted: (_) {
                  if (_canSubmit) _onLogin();
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: AppLayout.gap20),
        // 버튼이 꺼져 있을 때는 반투명이라 그림자가 비쳐 보여서 뺌
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: AppRadius.button,
            boxShadow: _canSubmit ? AppShadows.button : null,
          ),
          child: CommonButton(
            text: '로그인',
            width: double.infinity,
            disabled: !_canSubmit,
            onPressed: _onLogin,
          ),
        ),
        const SizedBox(height: AppLayout.gap16),
        const _OrDivider(),
        const SizedBox(height: AppLayout.gap16),
        CommonButton(
          text: '카카오로 시작하기',
          variant: CommonButtonVariant.kakaoLogin,
          width: double.infinity,
          leadingIcon: Image.asset(
            _kakaoIconAsset,
            width: 18,
            excludeFromSemantics: true,
          ),
          onPressed: _onKakaoLogin,
        ),
        const SizedBox(height: _gapKakaoToSignUp),
        _SignUpRow(onTap: _onSignUp),
      ],
    );
  }
}

/// 제목 위 안내 칩 ("오늘의 색이 기다리고 있어요")
class _GreetingChip extends StatelessWidget {
  const _GreetingChip({required this.ballAsset});

  final String ballAsset;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: AppLayout.chipHeight,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: AppColors.bgScreen,
        borderRadius: AppRadius.pill,
        border: Border.all(color: AppColors.borderDefault),
        boxShadow: AppShadows.s1,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(ballAsset, width: 8, height: 8, excludeFromSemantics: true),
          const SizedBox(width: 6),
          Text(
            '오늘의 색이 기다리고 있어요',
            style: AppTextStyles.captionL.copyWith(color: AppColors.textStrong),
          ),
        ],
      ),
    );
  }
}

/// 로그인 버튼과 카카오 버튼 사이의 "또는" 구분선
class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    const line = Expanded(
      child: SizedBox(
        height: 1,
        child: ColoredBox(color: AppColors.borderDefault),
      ),
    );

    return Row(
      children: [
        line,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 44),
          child: Text(
            '또는',
            style: AppTextStyles.captionL.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ),
        line,
      ],
    );
  }
}

/// 맨 아래 "아직 계정이 없나요? 회원가입"
class _SignUpRow extends StatelessWidget {
  const _SignUpRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '아직 계정이 없나요?',
          style: AppTextStyles.bodyS.copyWith(color: AppColors.textBody),
        ),
        const SizedBox(width: 2),
        // 누르는 영역을 글자보다 넉넉하게 잡음
        Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: const BorderRadius.all(Radius.circular(AppRadius.r8)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Text(
                '회원가입',
                style: AppTextStyles.bodySStrong.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
