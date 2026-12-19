import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';

/// 입력칸 테두리로 보여 주는 상태
enum AuthFieldStatus {
  /// 평소. 테두리 1, 포커스가 들어오면 진해짐
  normal,

  /// 오류 (예: 이미 사용 중인 아이디). 테두리 1.5, 붉은색
  error,

  /// 통과 (예: 조건을 다 채운 비밀번호). 테두리 1.5, 초록색
  success,
}

/// 로그인 계열 화면 입력칸.
///
/// 높이 52, 모서리 16. 왼쪽 아이콘([iconAsset])과 오른쪽 버튼([trailing])은
/// 필요할 때만 넣음
class AuthTextField extends StatefulWidget {
  const AuthTextField({
    super.key,
    required this.controller,
    this.hintText = '',
    this.iconAsset,
    this.trailing,
    this.status = AuthFieldStatus.normal,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onSubmitted,
    this.scrollPadding = const EdgeInsets.all(20),
  });

  final TextEditingController controller;
  final String hintText;

  /// 왼쪽 아이콘 이미지 경로 (18 × 18로 그림). 없으면 글자가 바로 시작함
  final String? iconAsset;

  /// 칸 안 오른쪽에 놓는 위젯 (예: 중복 확인 버튼).
  /// 있으면 오른쪽 안쪽 여백이 16에서 8로 줄어듦
  final Widget? trailing;

  final AuthFieldStatus status;

  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;

  /// 키보드가 올라왔을 때 이 칸 둘레로 최소한 이만큼은 보이게 스크롤함.
  /// 아래쪽 값을 키우면 칸 아래 버튼까지 키보드 위로 올라옴
  final EdgeInsets scrollPadding;

  @override
  State<AuthTextField> createState() => _AuthTextFieldState();
}

class _AuthTextFieldState extends State<AuthTextField> {
  static const _iconSize = 18.0;
  static const _iconGap = 10.0;
  static const _leftPadding = 16.0;
  static const _rightPadding = 16.0;
  static const _rightPaddingWithTrailing = 8.0;
  static const _trailingGap = 8.0;

  // 피그마 상태 테두리: 오류 #F2A3A3, 통과 #A8DDBF, 굵기 1.5
  // (토큰에 없는 색이라 따로 둠)
  static const _errorBorderColor = Color(0xFFF2A3A3);
  static const _successBorderColor = Color(0xFFA8DDBF);
  static const _statusBorderWidth = 1.5;

  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // 포커스 여부에 따라 테두리 색을 바꿈
    _focusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() => setState(() {});

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
    super.dispose();
  }

  Border _border() {
    switch (widget.status) {
      case AuthFieldStatus.error:
        return Border.all(color: _errorBorderColor, width: _statusBorderWidth);
      case AuthFieldStatus.success:
        return Border.all(
          color: _successBorderColor,
          width: _statusBorderWidth,
        );
      case AuthFieldStatus.normal:
        return Border.all(
          color: _focusNode.hasFocus
              ? AppColors.borderSelected
              : AppColors.borderField,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final iconAsset = widget.iconAsset;
    final trailing = widget.trailing;

    return GestureDetector(
      // 아이콘이나 여백을 눌러도 입력이 시작되게 함
      behavior: HitTestBehavior.opaque,
      onTap: _focusNode.requestFocus,
      child: Container(
        height: AppLayout.fieldHeight,
        padding: EdgeInsets.only(
          left: _leftPadding,
          right: trailing == null ? _rightPadding : _rightPaddingWithTrailing,
        ),
        decoration: BoxDecoration(
          color: AppColors.surfaceField,
          borderRadius: AppRadius.field,
          border: _border(),
        ),
        child: Row(
          children: [
            if (iconAsset != null) ...[
              Image.asset(
                iconAsset,
                width: _iconSize,
                height: _iconSize,
                excludeFromSemantics: true,
              ),
              const SizedBox(width: _iconGap),
            ],
            Expanded(
              child: TextField(
                controller: widget.controller,
                focusNode: _focusNode,
                obscureText: widget.obscureText,
                keyboardType: widget.keyboardType,
                textInputAction: widget.textInputAction,
                autofillHints: widget.autofillHints,
                onSubmitted: widget.onSubmitted,
                scrollPadding: widget.scrollPadding,
                autocorrect: false,
                enableSuggestions: false,
                cursorColor: AppColors.textPrimary,
                style: AppTextStyles.bodyM.copyWith(
                  color: AppColors.textPrimary,
                ),
                decoration: InputDecoration.collapsed(
                  hintText: widget.hintText,
                  hintStyle: AppTextStyles.bodyM.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: _trailingGap),
              trailing,
            ],
          ],
        ),
      ),
    );
  }
}
