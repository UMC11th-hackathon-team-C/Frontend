import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/core/widgets/common_app_bar.dart';
import 'package:team_c_app/features/color_draw/presentation/routes/color_draw_entry.dart';

import '../states/sign_up_input.dart';
import '../states/sign_up_mode.dart';
import '../states/sign_up_state.dart';
import '../view_models/sign_up_view_model.dart';
import '../widgets/auth_gradient_background.dart';
import '../widgets/sign_up/sign_up_character.dart';
import '../widgets/sign_up/sign_up_footer.dart';
import '../widgets/sign_up/sign_up_form.dart';
import '../widgets/sign_up/sign_up_title.dart';

/// 회원가입 화면. [mode]에 따라 일반 가입이나 카카오 가입(닉네임만)으로 뜸.
/// 위쪽은 스크롤되고 하단 버튼 영역은 화면 아래(키보드 위)에 붙어 있음.
/// 위치는 피그마(390 × 844) 기준
class SignUpView extends ConsumerStatefulWidget {
  const SignUpView({super.key, this.mode = SignUpMode.normal});

  final SignUpMode mode;

  /// 로그인 화면에서 미리 올려 둘 때 쓰는 경로
  static const characterImagePath = SignUpCharacter.imagePath;

  @override
  ConsumerState<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends ConsumerState<SignUpView> {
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
    setState(() => _input = input);
  }

  // 스플래시에서 바로 온 경우(카카오 가입 후 닉네임 미설정)에는
  // 돌아갈 화면이 없어서 로그인으로 보냄
  void _onBack() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/auth/login');
    }
  }

  // 오늘 색을 아직 안 뽑았으면 색 뽑기로, 뽑았으면 홈으로
  Future<void> _goAfterSignUp() async {
    final location = await resolveEntryLocation();
    if (!mounted) return;
    context.go(location);
  }

  void _onSubmit(SignUpInput input) {
    FocusScope.of(context).unfocus();

    final notifier = ref.read(signUpProvider.notifier);

    if (widget.mode == SignUpMode.kakao) {
      notifier.setNickname(input.nickname);
      return;
    }

    notifier.signUp(
      loginId: input.id!,
      password: input.password!,
      nickname: input.nickname,
    );
  }

  @override
  Widget build(BuildContext context) {
    final input = _input;
    final mode = widget.mode;
    final state = ref.watch(signUpProvider);
    final notifier = ref.read(signUpProvider.notifier);

    // 가입 성공 → 색 뽑기나 홈
    ref.listen(signUpProvider.select((s) => s.isSignedUp), (_, isSignedUp) {
      if (isSignedUp) _goAfterSignUp();
    });

    // 입력 조건을 채우고 중복 확인까지 통과해야 가입할 수 있음
    final checksPassed =
        state.nicknameCheck == SignUpCheckResult.available &&
        (mode == SignUpMode.kakao ||
            state.idCheck == SignUpCheckResult.available);
    final canSubmit = input != null && checksPassed;
    final safePadding = MediaQuery.paddingOf(context);
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;

    // 상태바가 높은 기기에서 위쪽 내용 전체를 아래로 내리는 양
    final topShift = CommonAppBar.topOffsetOf(context) - CommonAppBar.designTop;
    // 키보드가 올라와 있으면 하단 바는 키보드에 가려져 있으니 기본값만 씀
    final footerBottom = keyboardHeight > 0
        ? _footerBottom
        : math.max(_footerBottom, safePadding.bottom + _footerGapFromSystemBar);

    return Scaffold(
      backgroundColor: AppColors.bgScreen,
      // 키보드가 올라와도 배경은 그대로 두고 내용 영역만 줄임
      resizeToAvoidBottomInset: false,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: AuthGradientBackground.signUp(
          child: Padding(
            padding: EdgeInsets.only(bottom: keyboardHeight),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  // 키보드가 떠 있어도 스크롤되게 함 (키보드는 빈 곳을 탭하면 닫힘)
                  child: SingleChildScrollView(
                    padding: EdgeInsets.only(
                      top: topShift,
                      bottom: _contentBottomPadding,
                    ),
                    child: Stack(
                      // 캐릭터가 왼쪽 내용보다 아래로 길어도 잘리지 않게 함
                      clipBehavior: Clip.none,
                      children: [
                        // 별과 캐릭터 (한 장). 오른쪽 끝을 조금 넘어가서 화면에서 잘림
                        const Positioned(
                          top: SignUpCharacter.top,
                          right: -SignUpCharacter.rightOverflow,
                          child: SignUpCharacter(),
                        ),
                        // 가로를 끝까지 채워야 캐릭터가 오른쪽 끝에 붙음
                        SizedBox(
                          width: double.infinity,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 상단 바 (뒤로 가기). 위 여백 20 + 바 44 = 64
                              const SizedBox(height: CommonAppBar.designTop),
                              CommonAppBar(primary: false, onBack: _onBack),
                              const SizedBox(
                                height:
                                    _titleTop -
                                    CommonAppBar.designTop -
                                    CommonAppBar.barHeight,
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
                                  idCheck: state.idCheck,
                                  nicknameCheck: state.nicknameCheck,
                                  isCheckingId: state.isCheckingId,
                                  isCheckingNickname: state.isCheckingNickname,
                                  onCheckId: notifier.checkLoginId,
                                  onCheckNickname: notifier.checkNickname,
                                  onIdEdited: notifier.resetIdCheck,
                                  onNicknameEdited: notifier.resetNicknameCheck,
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
                    onSubmit: input == null || !canSubmit
                        ? null
                        : () => _onSubmit(input),
                    isLoading: state.isLoading,
                    errorMessage: state.errorMessage,
                    // 키보드가 떠 있으면 입력칸 보일 자리를 넓히려고 안내 문구를 숨김
                    showNote: keyboardHeight == 0,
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
