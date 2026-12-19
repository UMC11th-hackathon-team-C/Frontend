import 'package:flutter/material.dart';

import '../auth_text_field.dart';
import 'sign_up_check_button.dart';
import 'sign_up_field.dart';
import 'sign_up_helper_text.dart';
import 'sign_up_mode.dart';
import 'sign_up_rules.dart';

/// 가입에 쓸 입력값. 카카오 가입은 닉네임만 받아서 [id]와 [password]가 null
class SignUpInput {
  const SignUpInput({this.id, this.password, required this.nickname});

  final String? id;
  final String? password;
  final String nickname;
}

/// 중복 확인 결과
enum SignUpCheckResult { unchecked, available, taken }

/// 회원가입 입력칸 모음. 카카오 가입은 닉네임 칸만 보임.
///
/// 입력이 바뀔 때마다 [onChanged]로 알림 (가입할 수 없는 상태면 null)
class SignUpForm extends StatefulWidget {
  const SignUpForm({
    super.key,
    required this.mode,
    required this.onChanged,
    this.initialId = '',
    this.initialPassword = '',
    this.initialNickname = '',
    this.initialIdCheck = SignUpCheckResult.unchecked,
    this.initialNicknameCheck = SignUpCheckResult.unchecked,
  });

  final SignUpMode mode;
  final ValueChanged<SignUpInput?> onChanged;

  // 처음 값. 미리 보기와 테스트에서 상태를 만들어 볼 때 씀
  final String initialId;
  final String initialPassword;
  final String initialNickname;
  final SignUpCheckResult initialIdCheck;
  final SignUpCheckResult initialNicknameCheck;

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  // 묶음 사이 간격 (피그마 값)
  static const _fieldGap = 13.0;

  late final _idController = TextEditingController(text: widget.initialId);
  late final _passwordController = TextEditingController(
    text: widget.initialPassword,
  );
  late final _nicknameController = TextEditingController(
    text: widget.initialNickname,
  );

  // TODO: 중복 확인 API를 붙이면 그 결과로 바꿈
  late SignUpCheckResult _idCheck = widget.initialIdCheck;
  late SignUpCheckResult _nicknameCheck = widget.initialNicknameCheck;

  // 글자 수가 모자란 채로 중복 확인을 눌렀는지. 글자를 고치면 풀림
  bool _idTooShortError = false;
  bool _nicknameCheckError = false;

  String get _id => _idController.text;
  String get _password => _passwordController.text;
  String get _nickname => _nicknameController.text;

  bool get _isKakao => widget.mode == SignUpMode.kakao;

  @override
  void initState() {
    super.initState();
    _idController.addListener(_onIdChanged);
    _passwordController.addListener(_onChanged);
    _nicknameController.addListener(_onNicknameChanged);
  }

  // 글자를 고치면 전에 받은 중복 확인 결과는 버림
  void _onIdChanged() {
    _idCheck = SignUpCheckResult.unchecked;
    _idTooShortError = false;
    _onChanged();
  }

  void _onNicknameChanged() {
    _nicknameCheck = SignUpCheckResult.unchecked;
    _nicknameCheckError = false;
    _onChanged();
  }

  void _onChanged() {
    setState(() {});
    widget.onChanged(_currentInput());
  }

  SignUpInput? _currentInput() {
    // TODO: 중복 확인 API를 붙이면 아이디·닉네임이 available인지도 봄
    final nicknameReady =
        SignUpRules.nicknameOk(_nickname) &&
        _nicknameCheck != SignUpCheckResult.taken;
    if (!nicknameReady) return null;

    if (_isKakao) return SignUpInput(nickname: _nickname);

    final accountReady =
        SignUpRules.idOk(_id) &&
        SignUpRules.passwordOk(_password) &&
        _idCheck != SignUpCheckResult.taken;
    if (!accountReady) return null;

    return SignUpInput(id: _id, password: _password, nickname: _nickname);
  }

  void _onCheckId() {
    if (!SignUpRules.idOk(_id)) {
      setState(() => _idTooShortError = true);
      return;
    }
    // TODO: 아이디 중복 확인 API 연동 → _idCheck 갱신
  }

  void _onCheckNickname() {
    if (!SignUpRules.nicknameOk(_nickname)) {
      setState(() => _nicknameCheckError = true);
      return;
    }
    // TODO: 닉네임 중복 확인 API 연동 → _nicknameCheck 갱신
  }

  @override
  void dispose() {
    _idController.dispose();
    _passwordController.dispose();
    _nicknameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final nicknameError = _nicknameError();
    final nicknameField = SignUpField(
      label: '닉네임',
      controller: _nicknameController,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.nickname],
      trailing: SignUpCheckButton(onPressed: _onCheckNickname),
      status: nicknameError != null
          ? AuthFieldStatus.error
          : _statusOf(_nicknameCheck),
      helpers: [
        nicknameError != null
            ? SignUpHelperText.error(text: nicknameError)
            : _checkHelper(
                check: _nicknameCheck,
                ready: SignUpRules.nicknameOk(_nickname),
                guide: '사용할 닉네임을 적어주세요 (한글 ${SignUpRules.nicknameRange})',
                available: '사용할 수 있어요 (${SignUpRules.nicknameRange})',
              ),
      ],
    );

    if (_isKakao) return nicknameField;

    final idError = _idError();
    final passwordError = _passwordError();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SignUpField(
          label: '아이디',
          controller: _idController,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.newUsername],
          trailing: SignUpCheckButton(onPressed: _onCheckId),
          status: idError != null ? AuthFieldStatus.error : _statusOf(_idCheck),
          helpers: [
            idError != null
                ? SignUpHelperText.error(text: idError)
                : _checkHelper(
                    check: _idCheck,
                    ready: SignUpRules.idOk(_id),
                    guide: '사용할 아이디를 적어주세요 (영문·숫자 ${SignUpRules.idRange})',
                    available: '사용할 수 있어요',
                  ),
          ],
        ),
        const SizedBox(height: _fieldGap),
        SignUpField(
          label: '비밀번호',
          controller: _passwordController,
          obscureText: true,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.newPassword],
          // 조건 세 줄 자리를 늘 비워 둬서 오류 문구(한 줄)로 바뀌어도 아래가 안 움직임
          helperLines: 3,
          status: passwordError != null
              ? AuthFieldStatus.error
              : SignUpRules.passwordOk(_password)
              ? AuthFieldStatus.success
              : AuthFieldStatus.normal,
          helpers: passwordError != null
              ? [SignUpHelperText.error(text: passwordError)]
              : [
                  _rule(
                    SignUpRules.passwordRange,
                    SignUpRules.passwordLengthOk(_password),
                  ),
                  _rule('영문 포함', SignUpRules.passwordHasLetter(_password)),
                  _rule('숫자 포함', SignUpRules.passwordHasDigit(_password)),
                ],
        ),
        const SizedBox(height: _fieldGap),
        nicknameField,
      ],
    );
  }

  // 아래 오류 문구들은 시안에 없어서 임시로 정함

  /// 아이디 칸에 바로 보여 줄 오류. 없으면 null
  String? _idError() {
    if (!SignUpRules.idCharsOk(_id)) return '영문, 숫자만 쓸 수 있어요';
    if (SignUpRules.idTooLong(_id) || _idTooShortError) {
      return '${SignUpRules.idRange}로 적어주세요';
    }
    return null;
  }

  String? _passwordError() {
    if (!SignUpRules.passwordCharsOk(_password)) return '한글과 공백은 쓸 수 없어요';
    if (SignUpRules.passwordTooLong(_password)) {
      return '${SignUpRules.passwordRange}로 적어주세요';
    }
    return null;
  }

  String? _nicknameError() {
    if (!SignUpRules.nicknameCharsOk(_nickname)) return '한글만 쓸 수 있어요';
    if (SignUpRules.nicknameTooLong(_nickname)) {
      return '${SignUpRules.nicknameRange}로 적어주세요';
    }
    // 조건을 못 채운 채로 중복 확인을 눌렀을 때
    if (_nicknameCheckError) {
      return SignUpRules.nicknameLengthOk(_nickname)
          ? '완성된 글자로 적어주세요'
          : '${SignUpRules.nicknameRange}로 적어주세요';
    }
    return null;
  }

  /// 중복 확인이 있는 칸의 안내.
  /// 입력 안내(회색) → 조건을 채우면 확인 안내(초록) → 통과(초록) / 중복(빨강)
  Widget _checkHelper({
    required SignUpCheckResult check,
    required bool ready,
    required String guide,
    required String available,
  }) {
    switch (check) {
      case SignUpCheckResult.unchecked:
        return ready
            ? const SignUpHelperText.success(text: '중복 확인을 눌러주세요')
            : SignUpHelperText.pending(text: guide);
      case SignUpCheckResult.available:
        return SignUpHelperText.success(text: available);
      case SignUpCheckResult.taken:
        return const SignUpHelperText.error(text: '이미 사용 중이에요');
    }
  }

  AuthFieldStatus _statusOf(SignUpCheckResult check) {
    switch (check) {
      case SignUpCheckResult.unchecked:
        return AuthFieldStatus.normal;
      case SignUpCheckResult.available:
        return AuthFieldStatus.success;
      case SignUpCheckResult.taken:
        return AuthFieldStatus.error;
    }
  }

  /// 조건 한 개. 채웠으면 초록, 아니면 회색
  Widget _rule(String text, bool satisfied) {
    return satisfied
        ? SignUpHelperText.success(text: text)
        : SignUpHelperText.pending(text: text);
  }
}
