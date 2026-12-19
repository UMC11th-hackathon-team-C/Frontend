import 'package:flutter/material.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/features/color_book/presentation/widgets/color_mixing_animation.dart';

class MixingPreviewView extends StatefulWidget {
  const MixingPreviewView({super.key});

  @override
  State<MixingPreviewView> createState() => _MixingPreviewViewState();
}

class _MixingPreviewViewState extends State<MixingPreviewView> {
  int run = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Stack(
      children: [
        ColorMixingAnimation(
          key: ValueKey(run),
          firstColor: AppColors.red,
          firstName: '빨강',
          secondColor: AppColors.sky,
          resultColor: AppColors.mint,
          resultName: '민트',
          onSaveDecision: (save) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  save
                      ? '미리보기에서 저장을 선택했어요. 실제 도감에는 저장되지 않아요.'
                      : '저장하지 않기로 했어요.',
                ),
              ),
            );
          },
        ),
        SafeArea(
          child: Align(
            alignment: Alignment.topRight,
            child: IconButton(
              tooltip: '다시 재생',
              icon: const Icon(Icons.replay_rounded, color: AppColors.gray600),
              onPressed: () => setState(() => run++),
            ),
          ),
        ),
      ],
    ),
  );
}
