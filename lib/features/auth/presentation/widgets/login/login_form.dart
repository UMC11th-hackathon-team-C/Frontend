import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/core/widgets/common_button.dart';

import '../auth_text_field.dart';

/// 아이디·비밀번호 입력칸과 로그인 버튼.
///
/// 입력값은 여기서 들고 있고, 로그인 버튼을 누르면 [onSubmit]으로 넘김.
/// 아이디·비밀번호가 둘 다 있어야 버튼이 켜짐
class LoginForm extends StatefulWidget {
  const LoginForm({
    super.key,
    required this.onSubmit,
    this.onEdited,
    this.isLoading = false,
    this.errorMessage,
  });

  // 로그인 화면을 띄우기 전에 미리 올려 둘 때도 같은 경로를 씀
  static const idIconAsset = 'assets/icons/auth_login_user.png';
  static const passwordIconAsset = 'assets/icons/auth_login_lock.png';

  /// 로그인 버튼이나 키보드의 완료를 눌렀을 때 (아이디는 앞뒤 공백을 뺀 값)
  final void Function(String id, String password) onSubmit;

  /// 입력을 고쳤을 때 (전에 뜬 오류를 지울 때 씀)
  final VoidCallback? onEdited;

  final bool isLoading;

  /// 로그인 실패 문구. 있으면 두 칸이 빨개지고 버튼 위에 문구가 뜸
  final String? errorMessage;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  // 키보드가 올라와도 로그인 버튼까지 보이게 하는 스크롤 여유.
  // 비밀번호 칸 아래: 버튼 간격 20 + 버튼 54 + 여유 20
  static const _passwordScrollBottom =
      AppLayout.gap20 + AppLayout.buttonHeightL + 20;
  // 아이디 칸 아래: 칸 간격 10 + 비밀번호 칸 52 + 위 값
  static const _idScrollBottom =
      AppLayout.gap10 + AppLayout.fieldHeight + _passwordScrollBottom;

  final _idController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _canSubmit = false;
  String _lastText = '\n';

  @override
  void initState() {
    super.initState();
    _idController.addListener(_updateCanSubmit);
    _passwordController.addListener(_updateCanSubmit);
  }

  void _updateCanSubmit() {
    // 커서만 옮겨도 알림이 와서, 글자가 실제로 바뀌었을 때만 알림
    final text = '${_idController.text}\n${_passwordController.text}';
    if (text != _lastText) {
      _lastText = text;
      widget.onEdited?.call();
    }

    final canSubmit =
        _idController.text.trim().isNotEmpty &&
        _passwordController.text.isNotEmpty;
    if (canSubmit != _canSubmit) setState(() => _canSubmit = canSubmit);
  }

  void _submit() {
    if (!_canSubmit || widget.isLoading) return;
    FocusScope.of(context).unfocus();
    widget.onSubmit(_idController.text.trim(), _passwordController.text);
  }

  @override
  void dispose() {
    _idController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final errorMessage = widget.errorMessage;
    final status = errorMessage == null
        ? AuthFieldStatus.normal
        : AuthFieldStatus.error;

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
                iconAsset: LoginForm.idIconAsset,
                status: status,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.username],
                scrollPadding: const EdgeInsets.only(
                  top: 20,
                  bottom: _idScrollBottom,
                ),
              ),
              const SizedBox(height: AppLayout.gap10),
              AuthTextField(
                controller: _passwordController,
                hintText: '비밀번호',
                iconAsset: LoginForm.passwordIconAsset,
                status: status,
                obscureText: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onSubmitted: (_) => _submit(),
                scrollPadding: const EdgeInsets.only(
                  top: 20,
                  bottom: _passwordScrollBottom,
                ),
              ),
            ],
          ),
        ),
        // 입력칸과 버튼 사이 간격(20). 오류 문구는 이 안에 떠서 버튼이 밀리지 않음
        SizedBox(
          height: AppLayout.gap20,
          child: errorMessage == null
              ? null
              : Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 16),
                    child: Text(
                      errorMessage,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.captionL.copyWith(
                        color: AppColors.textError,
                      ),
                    ),
                  ),
                ),
        ),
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
            isLoading: widget.isLoading,
            onPressed: _submit,
          ),
        ),
      ],
    );
  }
}
