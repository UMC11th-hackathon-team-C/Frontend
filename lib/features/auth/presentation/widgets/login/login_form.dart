import 'package:flutter/material.dart';

import '../../../../../app/theme/app_dimens.dart';
import '../../../../../core/widgets/common_button.dart';
import '../auth_text_field.dart';

/// 아이디·비밀번호 입력칸과 로그인 버튼.
///
/// 입력값은 여기서 들고 있고, 로그인 버튼을 누르면 [onSubmit]으로 넘김.
/// 아이디·비밀번호가 둘 다 있어야 버튼이 켜짐
class LoginForm extends StatefulWidget {
  const LoginForm({super.key, required this.onSubmit});

  // 로그인 화면을 띄우기 전에 미리 올려 둘 때도 같은 경로를 씀
  static const idIconAsset = 'assets/icons/auth_login_user.png';
  static const passwordIconAsset = 'assets/icons/auth_login_lock.png';

  /// 로그인 버튼이나 키보드의 완료를 눌렀을 때 (아이디는 앞뒤 공백을 뺀 값)
  final void Function(String id, String password) onSubmit;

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

  void _submit() {
    if (!_canSubmit) return;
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
            onPressed: _submit,
          ),
        ),
      ],
    );
  }
}
