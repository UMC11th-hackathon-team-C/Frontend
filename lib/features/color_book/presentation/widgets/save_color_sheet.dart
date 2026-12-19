part of 'color_mixing_animation.dart';

class _SaveColorSheet extends StatelessWidget {
  const _SaveColorSheet({required this.mixing});

  final ColorMixingAnimation mixing;

  @override
  Widget build(BuildContext context) {
    final first =
        mixing.firstName ?? jarColorNameFromHex(_hex(mixing.firstColor));
    final second =
        mixing.secondName ?? jarColorNameFromHex(_hex(mixing.secondColor));
    final description =
        first == null || second == null || first.isEmpty || second.isEmpty
        ? '두 색으로 만든 '
        : '$first${_jongseong(first) != 0 ? '과' : '와'} $second${!const [0, 8].contains(_jongseong(second)) ? '으로' : '로'} 만든 ';
    const strong = TextStyle(fontWeight: FontWeight.w600);
    return PopScope(
      canPop: false,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: MixingSheetStyle.bottomPadding),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppLayout.screenPadding,
            MixingSheetStyle.topPadding,
            AppLayout.screenPadding,
            0,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: const BoxDecoration(
                  color: AppColors.gray200,
                  borderRadius: AppRadius.pill,
                ),
              ),
              const SizedBox(height: MixingSheetStyle.handleGap),
              ColorJar(color: mixing.resultColor, width: 96, height: 60),
              const SizedBox(height: AppLayout.gap16),
              Text(
                '새로운 색을 도감에 저장할까요?',
                textAlign: TextAlign.center,
                style: AppTextStyles.titleS.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppLayout.gap10),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: description),
                    TextSpan(text: mixing.resultName, style: strong),
                    TextSpan(
                      text: '(${_hex(mixing.resultColor)})\n저장하지 않으면 이 색은 사라져요',
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
                style: AppTextStyles.bodyS.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: MixingSheetStyle.actionGap),
              DecoratedBox(
                decoration: const BoxDecoration(
                  borderRadius: AppRadius.button,
                  boxShadow: AppShadows.button,
                ),
                child: CommonButton(
                  text: '도감에 저장하기',
                  width: double.infinity,
                  onPressed: () => Navigator.pop(context, true),
                ),
              ),
              const SizedBox(height: AppLayout.gap10),
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(
                    double.infinity,
                    AppLayout.buttonHeightM,
                  ),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadius.button,
                  ),
                  backgroundColor: AppColors.actionSecondary,
                  foregroundColor: AppColors.gray600,
                  textStyle: AppTextStyles.buttonM,
                ),
                onPressed: () => Navigator.pop(context, false),
                child: const Text('저장하지 않을래요'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _hex(Color color) =>
    '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';

// 종성이 없거나 ㄹ(8)일 때는 '로'를 붙인다.
int _jongseong(String name) {
  final code = name.runes.last;
  return code >= 0xac00 && code <= 0xd7a3 ? (code - 0xac00) % 28 : 0;
}
