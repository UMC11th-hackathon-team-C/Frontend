import 'package:flutter/material.dart';

import '../auth_text_field.dart';
import 'sign_up_check_button.dart';
import 'sign_up_field.dart';
import 'sign_up_helper_text.dart';
import 'sign_up_mode.dart';

/// 가입에 쓸 입력값 한 벌.
///
/// 카카오 가입([SignUpMode.kakao])은 닉네임만 받아서 [id]와 [password]가 null
class SignUpInput {
  const SignUpInput({this.id, this.password, required this.nickname});

  final String? id;
  final String? password;
  final String nickname;
}

/// 중복 확인 결과
enum _CheckResult {
  /// 아직 확인 안 함 (또는 확인한 뒤 글자를 고침)
  unchecked,

  /// 쓸 수 있음. 초록 테두리 + "사용할 수 있어요"
  available,

  /// 이미 쓰는 중. 붉은 테두리 + "이미 사용 중이에요"
  taken,
}

/// 회원가입 입력칸 모음.
///
/// 일반 가입은 아이디 · 비밀번호 · 닉네임, 카카오 가입은 닉네임만 보임.
///
/// 입력값은 여기서 들고 있고, 바뀔 때마다 [onChanged]로 알림.
/// 가입할 수 있는 상태면 값을, 아니면 null을 넘김
class SignUpForm extends StatefulWidget {
  const SignUpForm({super.key, required this.mode, required this.onChanged});

  final SignUpMode mode;

  final ValueChanged<SignUpInput?> onChanged;

  @override
  State<SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<SignUpForm> {
  // 묶음 사이 간격. 이름표 top이 230 → 344 → 458로 114씩 내려가고,
  // 한 묶음 높이가 101(이름표 18 + 6 + 입력칸 52 + 8 + 안내 17)이라 13이 남음
  static const _fieldGap = 13.0;

  static const _passwordMinLength = 8;

  // 닉네임 글자 수 (시안의 "2~10자")
  static const _nicknameMinLength = 2;
  static const _nicknameMaxLength = 10;
  static final _letterPattern = RegExp('[A-Za-z]');
  static final _digitPattern = RegExp('[0-9]');

  final _idController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nicknameController = TextEditingController();

  // TODO: 중복 확인 API를 붙이면 결과로 바꿈. 지금은 계속 unchecked
  // (화면만 미리 보려면 여기 처음 값을 taken이나 available로 바꿔 보면 됨)
  _CheckResult _idCheck = _CheckResult.unchecked;
  _CheckResult _nicknameCheck = _CheckResult.unchecked;

  // 글자 수가 안 맞는 닉네임으로 중복 확인을 눌렀는지.
  // true면 붉은 테두리와 글자 수 안내가 보이고, 닉네임을 고치면 풀림
  bool _nicknameLengthError = false;

  @override
  void initState() {
    super.initState();
    _idController.addListener(_onIdChanged);
    _passwordController.addListener(_onChanged);
    _nicknameController.addListener(_onNicknameChanged);
  }

  // 글자를 고치면 전에 받은 중복 확인 결과는 버림
  void _onIdChanged() {
    _idCheck = _CheckResult.unchecked;
    _onChanged();
  }

  void _onNicknameChanged() {
    _nicknameCheck = _CheckResult.unchecked;
    _nicknameLengthError = false;
    _onChanged();
  }

  void _onChanged() {
    setState(() {});
    widget.onChanged(_currentInput());
  }

  bool get _passwordLongEnough =>
      _passwordController.text.length >= _passwordMinLength;

  bool get _passwordHasLetter =>
      _letterPattern.hasMatch(_passwordController.text);

  bool get _passwordHasDigit =>
      _digitPattern.hasMatch(_passwordController.text);

  /// 비밀번호 조건 세 개를 다 채웠는지
  bool get _passwordOk =>
      _passwordLongEnough && _passwordHasLetter && _passwordHasDigit;

  bool get _isKakao => widget.mode == SignUpMode.kakao;

  /// 닉네임이 2~10자인지 (한글도 한 글자로 셈)
  bool get _nicknameLengthOk {
    final length = _nicknameController.text.trim().runes.length;
    return length >= _nicknameMinLength && length <= _nicknameMaxLength;
  }

  /// 닉네임이 10자를 넘었는지. 넘는 순간 바로 오류로 보여 줌
  /// (모자란 쪽은 아직 입력 중일 수 있어서 중복 확인을 눌렀을 때만 알림)
  bool get _nicknameTooLong =>
      _nicknameController.text.trim().runes.length > _nicknameMaxLength;

  bool get _nicknameShowsLengthError =>
      _nicknameLengthError || _nicknameTooLong;

  /// 가입할 수 있는 상태면 입력값, 아니면 null
  SignUpInput? _currentInput() {
    final nickname = _nicknameController.text.trim();
    // TODO: 중복 확인 API를 붙이면 아이디·닉네임이 available인지도 봄
    final nicknameReady =
        _nicknameLengthOk && _nicknameCheck != _CheckResult.taken;
    if (!nicknameReady) return null;

    if (_isKakao) return SignUpInput(nickname: nickname);

    final id = _idController.text.trim();
    final accountReady =
        id.isNotEmpty &&
        _passwordOk &&
        _idCheck != _CheckResult.taken;
    if (!accountReady) return null;

    return SignUpInput(
      id: id,
      password: _passwordController.text,
      nickname: nickname,
    );
  }

  void _onCheckId() {
    // TODO: 아이디 중복 확인 API 연동 → _idCheck 갱신
  }

  void _onCheckNickname() {
    // 글자 수가 안 맞으면 서버에 묻지 않고 바로 오류로 보여 줌
    if (!_nicknameLengthOk) {
      setState(() => _nicknameLengthError = true);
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

    final nicknameField = SignUpField(
      label: '닉네임',
      controller: _nicknameController,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.nickname],
      trailing: SignUpCheckButton(onPressed: _onCheckNickname),
      status: _nicknameShowsLengthError
          ? AuthFieldStatus.error
          : _statusOf(_nicknameCheck),
      helpers: _nicknameHelpers(),
    );

    // 카카오 가입은 닉네임 칸만 보임
    if (_isKakao) return nicknameField;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SignUpField(
          label: '아이디',
          controller: _idController,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.newUsername],
          trailing: SignUpCheckButton(onPressed: _onCheckId),
          status: _statusOf(_idCheck),
          helpers: _helpersOf(_idCheck),
        ),
        const SizedBox(height: _fieldGap),
        SignUpField(
          label: '비밀번호',
          controller: _passwordController,
          obscureText: true,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.newPassword],
          // 조건 세 개를 다 채우면 초록 테두리
          status: _passwordOk
              ? AuthFieldStatus.success
              : AuthFieldStatus.normal,
          helpers: [
            _rule('8자 이상', _passwordLongEnough),
            _rule('영문 포함', _passwordHasLetter),
            _rule('숫자 포함', _passwordHasDigit),
          ],
        ),
        const SizedBox(height: _fieldGap),
        nicknameField,
      ],
    );
  }

  /// 닉네임 안내. 일반 가입과 카카오 가입이 같은 문구를 씀.
  ///
  /// 빈칸 → 입력 안내(회색), 글자 수를 채우면 → 중복 확인 안내(문구만 초록),
  /// 통과하면 → 문구와 입력칸 테두리 모두 초록
  // TODO: 통과·중복 문구 말고는 시안에 없어서 임시로 정한 문구
  List<Widget> _nicknameHelpers() {
    if (_nicknameShowsLengthError) {
      return const [SignUpHelperText.error(text: '2~10자로 적어주세요')];
    }
    switch (_nicknameCheck) {
      case _CheckResult.unchecked:
        // 글자 수를 채우면 문구만 초록. 입력칸 테두리는 통과해야 초록이 됨
        return [
          _nicknameLengthOk
              ? const SignUpHelperText.success(text: '중복 확인을 눌러주세요')
              : const SignUpHelperText.pending(
                  text: '사용할 닉네임을 적어주세요 (2~10자)',
                ),
        ];
      case _CheckResult.available:
        return const [SignUpHelperText.success(text: '사용할 수 있어요 (2~10자)')];
      case _CheckResult.taken:
        return const [SignUpHelperText.error(text: '이미 사용 중이에요')];
    }
  }

  /// 중복 확인 결과에 맞는 입력칸 테두리 상태
  AuthFieldStatus _statusOf(_CheckResult check) {
    switch (check) {
      case _CheckResult.unchecked:
        return AuthFieldStatus.normal;
      case _CheckResult.available:
        return AuthFieldStatus.success;
      case _CheckResult.taken:
        return AuthFieldStatus.error;
    }
  }

  /// 아이디 안내. 중복 확인 결과가 있을 때만 문구가 나옴
  List<Widget> _helpersOf(_CheckResult check) {
    switch (check) {
      case _CheckResult.unchecked:
        return const [];
      case _CheckResult.available:
        return const [SignUpHelperText.success(text: '사용할 수 있어요')];
      case _CheckResult.taken:
        return const [SignUpHelperText.error(text: '이미 사용 중이에요')];
    }
  }

  /// 입력 조건 한 개. 채웠으면 초록, 아니면 회색
  Widget _rule(String text, bool satisfied) {
    return satisfied
        ? SignUpHelperText.success(text: text)
        : SignUpHelperText.pending(text: text);
  }
}
