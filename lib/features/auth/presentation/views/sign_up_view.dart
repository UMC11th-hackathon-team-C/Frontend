import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimens.dart';
import '../widgets/auth_back_button.dart';
import '../widgets/auth_gradient_background.dart';
import '../widgets/sign_up/sign_up_character.dart';
import '../widgets/sign_up/sign_up_footer.dart';
import '../widgets/sign_up/sign_up_form.dart';
import '../widgets/sign_up/sign_up_mode.dart';
import '../widgets/sign_up/sign_up_title.dart';

/// 회원가입 화면.
///
/// [mode]에 따라 일반 가입(아이디 · 비밀번호 · 닉네임)이나
/// 카카오 가입(닉네임만)으로 뜸. 틀은 같고 문구와 입력칸만 달라짐.
///
/// 각 조각은 `widgets/`에 있고, 여기서는 순서와 간격만 잡음.
/// 위치는 피그마(390 × 844) 기준. 위쪽 내용은 스크롤되고,
/// 맨 아래 영역은 화면 아래(키보드가 올라오면 키보드 위)에 붙어 있음
class SignUpView extends StatefulWidget {
  const SignUpView({super.key, this.mode = SignUpMode.normal});

  final SignUpMode mode;

  /// 로그인 화면에서 미리 올려 둘 때 쓰는 경로
  static const characterImagePath = SignUpCharacter.imagePath;

  @override
  State<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {

  // 뒤로 가기 화살표: 피그마 left 20, top 30
  static const _backIconTop = 30.0;
  static const _backIconLeft = 20.0;
  // 상태바가 화살표를 가리는 기기에서는 상태바 아래로 이만큼 띄움
  static const _backGapFromStatusBar = 8.0;

  // 별 장식: 피그마 14 × 14, top 40, left 262, 색 #C4C4CA(gray300).
  // 오른쪽 끝에서의 거리로 바꾸면 390 - 262 - 14 = 114
  static const _starAsset = 'assets/icons/star.svg';
  static const _starSize = 14.0;
  static const _starTop = 40.0;
  static const _starRight = 114.0;

  // 세로 위치 (피그마 top)
  static const _titleTop = 96.0;
  static const _gapTitleToForm = 34.0; // 첫 이름표 top 230

  // 스크롤 내용 맨 아래 여유
  static const _contentBottomPadding = 16.0;

  // 맨 아래 영역(가입 버튼 + 안내 문구). 안내 문구가 피그마 top 810,
  // 높이 17이라 화면 아래에서 17
  static const _footerBottom = 17.0;
  // 하단 제스처 바가 있는 기기에서는 그 위로 이만큼 띄움
  static const _footerGapFromSystemBar = 8.0;

  // 가입할 수 있는 상태일 때만 값이 들어 있음. null이면 가입 버튼이 꺼짐
  SignUpInput? _input;

  void _onFormChanged(SignUpInput? input) {
    // 버튼이 켜지고 꺼질 때만 다시 그리면 되지만, 값도 최신으로 들고 있어야 함
    setState(() => _input = input);
  }

  void _onSubmit(SignUpInput input) {
    FocusScope.of(context).unfocus();
    // TODO: 가입 API 연동 (widget.mode가 kakao면 닉네임만 보냄).
    // 지금은 검사 없이 바로 홈으로 보냄. API가 붙으면 성공했을 때만 이동하게 바꿈
    // go로 갈아 끼워서 홈에서 뒤로 가도 가입 화면으로 안 돌아옴
    context.goNamed('home');
  }

  @override
  Widget build(BuildContext context) {
    final input = _input;
    final mode = widget.mode;
    final safePadding = MediaQuery.paddingOf(context);
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;

    // 상태바가 높은 기기에서 위쪽 내용 전체를 아래로 내리는 양
    final topShift = math.max(
      0.0,
      safePadding.top + _backGapFromStatusBar - _backIconTop,
    );
    // 키보드가 올라와 있으면 하단 바는 키보드에 가려져 있으니 기본값만 씀
    final footerBottom = keyboardHeight > 0
        ? _footerBottom
        : math.max(
            _footerBottom,
            safePadding.bottom + _footerGapFromSystemBar,
          );

    return Scaffold(
      backgroundColor: AppColors.bgScreen,
      // 키보드가 올라와도 배경이 밀리지 않게 하고, 아래에서 내용 영역만 줄임
      resizeToAvoidBottomInset: false,
      body: GestureDetector(
        // 빈 곳을 누르면 키보드를 내림
        onTap: () => FocusScope.of(context).unfocus(),
        child: AuthGradientBackground.signUp(
          child: Padding(
            padding: EdgeInsets.only(bottom: keyboardHeight),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: EdgeInsets.only(
                      top: topShift,
                      bottom: _contentBottomPadding,
                    ),
                    child: Stack(
                      // 캐릭터가 왼쪽 내용보다 아래로 길어도 잘리지 않게 함
                      clipBehavior: Clip.none,
                      children: [
                        const Positioned(
                          top: SignUpCharacter.top,
                          right: 0,
                          child: SignUpCharacter(),
                        ),
                        // 캐릭터 위 별 장식. 캐릭터처럼 오른쪽 끝 기준으로 놓음
                        Positioned(
                          top: _starTop,
                          right: _starRight,
                          child: SvgPicture.asset(
                            _starAsset,
                            width: _starSize,
                            height: _starSize,
                            colorFilter: const ColorFilter.mode(
                              AppColors.gray300,
                              BlendMode.srcIn,
                            ),
                            excludeFromSemantics: true,
                          ),
                        ),
                        // 가로를 끝까지 채워야 캐릭터가 오른쪽 끝에 붙음
                        SizedBox(
                          width: double.infinity,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(
                                height: _backIconTop - AuthBackButton.tapInset,
                              ),
                              const Padding(
                                padding: EdgeInsets.only(
                                  left:
                                      _backIconLeft - AuthBackButton.tapInset,
                                ),
                                child: AuthBackButton(),
                              ),
                              const SizedBox(
                                height:
                                    _titleTop -
                                    _backIconTop -
                                    AuthBackButton.iconSize -
                                    AuthBackButton.tapInset,
                              ),
                              Padding(
                                padding: AppLayout.screenInsets,
                                child: SignUpTitle(
                                  title: mode.title,
                                  subtitle: mode.subtitle,
                                ),
                              ),
                              const SizedBox(height: _gapTitleToForm),
                              Padding(
                                padding: AppLayout.screenInsets,
                                child: SignUpForm(
                                  mode: mode,
                                  onChanged: _onFormChanged,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(bottom: footerBottom),
                  child: SignUpFooter(
                    buttonText: mode.submitText,
                    note: mode.footerNote,
                    onSubmit: input == null ? null : () => _onSubmit(input),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
