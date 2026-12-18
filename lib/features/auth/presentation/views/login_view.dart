import 'dart:math' as math;
import 'dart:ui';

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
/// → 카카오 버튼 → 회원가입 순서. 간격은 피그마(390 × 844) 기준이고,
/// 화면이 짧거나 키보드가 올라오면 내용만 스크롤됨 (배경은 고정)
class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  // 피그마 로그인 프레임 너비 (390 × 844)
  static const _designWidth = AppLayout.designWidth;

  static const _logoAsset = 'assets/images/logo.png';
  static const _ballAsset = 'assets/icons/auth_login_ball.png';
  static const _idIconAsset = 'assets/icons/auth_login_user.png';
  static const _passwordIconAsset = 'assets/icons/auth_login_lock.png';
  static const _kakaoIconAsset = 'assets/icons/kakao_icon.png';

  // 로고: 피그마 left 25, top 30, 70 × 23.44
  static const _logoLeft = 25.0;
  static const _logoTop = 30.0;
  static const _logoWidth = 70.0;
  // 상태바가 로고를 가리는 기기에서는 상태바 아래로 이만큼 띄움
  static const _logoGapFromStatusBar = 8.0;

  // 세로 간격 (위 요소의 아래 → 아래 요소의 위)
  static const _gapLogoToChip = 29.0; // 칩 top 82
  static const _gapChipToTitle = 21.0; // 제목·부제 묶음 top 136
  static const _gapTitleToSubtitle = 6.0;
  static const _gapSubtitleToCharacter = 28.0;
  static const _gapCharacterToFields = 28.0; // 입력칸 top 476
  static const _gapLoginToDivider = 19.0; // "또는" top 683
  static const _gapDividerToKakao = 14.0; // 카카오 버튼 top 714
  static const _gapKakaoToSignUp = 12.0;
  static const _bottomPadding = 16.0;

  // 제목: 피그마 28 Bold, 줄 높이 34, 자간 -2% (토큰에 없는 크기라 따로 둠)
  static const _titleStyle = TextStyle(
    fontFamily: AppTextStyles.fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 34 / 28,
    letterSpacing: -0.56,
    color: AppColors.textPrimary,
  );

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
                      const SizedBox(height: _gapChipToTitle),
                      const Text(
                        '회색 하루를\n물들여 볼까요?',
                        textAlign: TextAlign.center,
                        style: _titleStyle,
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
              const SizedBox(height: AppLayout.gap10),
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
        const SizedBox(height: _gapLoginToDivider),
        const _OrDivider(),
        const SizedBox(height: _gapDividerToKakao),
        CommonButton(
          text: '카카오로 시작하기',
          variant: CommonButtonVariant.kakaoLogin,
          width: double.infinity,
          // 피그마 아이콘 칸은 20 × 20, 그 안의 말풍선은 16.75 너비
          leadingIcon: SizedBox.square(
            dimension: 20,
            child: Center(
              child: Image.asset(
                _kakaoIconAsset,
                width: 16.75,
                excludeFromSemantics: true,
              ),
            ),
          ),
          onPressed: _onKakaoLogin,
        ),
        const SizedBox(height: _gapKakaoToSignUp),
        _SignUpRow(onTap: _onSignUp),
      ],
    );
  }
}

/// 제목 위 안내 칩 ("오늘의 색이 기다리고 있어요").
///
/// 피그마 177 × 33. 반투명 흰색 면 뒤로 배경이 흐리게 비침
class _GreetingChip extends StatelessWidget {
  const _GreetingChip({required this.ballAsset});

  final String ballAsset;

  // 피그마 값: 면 #FFFFFF 70%, 테두리 #EDEDF0 1px, 배경 블러 12
  static const _fillColor = Color(0xB2FFFFFF);
  static const _borderColor = Color(0xFFEDEDF0);
  static const _blurSigma = 12.0;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppRadius.pill,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: _blurSigma, sigmaY: _blurSigma),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: _fillColor,
            borderRadius: AppRadius.pill,
            border: Border.all(color: _borderColor),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                ballAsset,
                width: 8,
                height: 8,
                excludeFromSemantics: true,
              ),
              const SizedBox(width: 6),
              Text(
                '오늘의 색이 기다리고 있어요',
                style: AppTextStyles.captionL.copyWith(
                  color: AppColors.textBody,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 로그인 버튼과 카카오 버튼 사이의 "또는" 구분선.
///
/// 피그마(390)에서 선은 양쪽 120씩, 가운데 110이 글자 자리.
/// 화면이 넓어지면 선만 늘어남
class _OrDivider extends StatelessWidget {
  const _OrDivider();

  // 글자 양옆 여백. 390 화면에서 선 길이가 120이 되는 값
  static const _textPadding = 44.0;

  @override
  Widget build(BuildContext context) {
    const line = Expanded(
      child: SizedBox(
        height: 1,
        child: ColoredBox(color: AppColors.gray200),
      ),
    );

    return Row(
      children: [
        line,
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: _textPadding),
          child: Text(
            '또는',
            // 피그마 12 Regular (captionL은 Medium이라 굵기만 바꿈)
            style: AppTextStyles.captionL.copyWith(
              fontWeight: FontWeight.w400,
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
