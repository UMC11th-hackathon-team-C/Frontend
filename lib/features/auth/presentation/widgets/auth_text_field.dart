import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimens.dart';
import '../../../../app/theme/app_text_styles.dart';

/// 로그인 계열 화면 입력칸 (왼쪽 아이콘 + 입력).
///
/// 높이 52, 모서리 16. 포커스가 들어오면 테두리가 진해짐
class AuthTextField extends StatefulWidget {
  const AuthTextField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.iconAsset,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onSubmitted,
    this.scrollPadding = const EdgeInsets.all(20),
  });

  final TextEditingController controller;
  final String hintText;

  /// 왼쪽 아이콘 이미지 경로 (18 × 18로 그림)
  final String iconAsset;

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
  static const _horizontalPadding = 16.0;
  static const _iconGap = 10.0;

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

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // 아이콘이나 여백을 눌러도 입력이 시작되게 함
      behavior: HitTestBehavior.opaque,
      onTap: _focusNode.requestFocus,
      child: Container(
        height: AppLayout.fieldHeight,
        padding: const EdgeInsets.symmetric(horizontal: _horizontalPadding),
        decoration: BoxDecoration(
          color: AppColors.surfaceField,
          borderRadius: AppRadius.field,
          border: Border.all(
            color: _focusNode.hasFocus
                ? AppColors.borderSelected
                : AppColors.borderField,
          ),
        ),
        child: Row(
          children: [
            Image.asset(
              widget.iconAsset,
              width: _iconSize,
              height: _iconSize,
              excludeFromSemantics: true,
            ),
            const SizedBox(width: _iconGap),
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
          ],
        ),
      ),
    );
  }
}
