import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../view_models/home_view_model.dart';

class HomeView extends ConsumerWidget {
  const HomeView({super.key});

  static const _weekdays = ['월요일', '화요일', '수요일', '목요일', '금요일', '토요일', '일요일'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeAsync = ref.watch(homeViewModelProvider);

    return Scaffold(
      backgroundColor: AppColors.bgScreen,
      body: homeAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) =>
            const Center(child: Text('홈 정보를 불러오지 못했어요.')),
        data: (state) {
          final home = state.home;
          final today = home.today.date;
          final dateLabel =
              '${today.month}월 ${today.day}일 ${_weekdays[today.weekday - 1]}';
          return Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                right: -147,
                top: -166,
                width: 420,
                height: 420,
                child: IgnorePointer(
                  child: ImageFiltered(
                    imageFilter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: const Center(
                      child: SizedBox(
                        width: 300,
                        height: 300,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Color(0x80FFDDDD),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: -137,
                top: 16,
                width: 320,
                height: 320,
                child: IgnorePointer(
                  child: ImageFiltered(
                    imageFilter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                    child: const Center(
                      child: SizedBox(
                        width: 200,
                        height: 200,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: Color(0x80F59494),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        dateLabel,
                        style: AppTextStyles.bodyL.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text.rich(
                        TextSpan(
                          style: AppTextStyles.titleL.copyWith(
                            color: AppColors.textPrimary,
                          ),
                          children: [
                            TextSpan(text: '${home.nickname}님, 내일은\n'),
                            TextSpan(
                              text: '어떤 색',
                              style: TextStyle(color: AppColors.red500),
                            ),
                            const TextSpan(text: '으로 물들여볼까요?'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
