import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimens.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../domain/entities/home_day_entity.dart';

class TodayColorCard extends StatelessWidget {
  const TodayColorCard({required this.today, super.key});

  static const _mascotAsset = 'assets/images/characters/muldeum_front.svg';
  static final _mascotSource = rootBundle.loadString(_mascotAsset);

  final HomeDayEntity today;

  @override
  Widget build(BuildContext context) {
    final color = _colorFromHex(today.color?.hexCode) ?? AppColors.gray300;

    return Container(
      key: const ValueKey('today-color-card'),
      width: double.infinity,
      height: 84,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Colors.white, Color.lerp(color, Colors.white, 0.88)!],
        ),
        borderRadius: BorderRadius.circular(AppRadius.r16),
        border: Border.all(color: Color(0xFFECECEF)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F17171C),
            offset: Offset(0, 6),
            blurRadius: 20,
          ),
        ],
      ),
      child: Row(
        children: [
          SizedBox(
            width: 60,
            height: 50,
            child: FutureBuilder<String>(
              future: _mascotSource,
              builder: (context, snapshot) {
                if (!snapshot.hasData) return const SizedBox.shrink();
                return Center(
                  child: SizedBox(
                    width: 46,
                    height: 50,
                    child: SvgPicture.string(
                      _recolorMascot(snapshot.data!, color),
                      fit: BoxFit.contain,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '오늘의 물듦',
                  style: AppTextStyles.captionL.copyWith(
                    height: 1,
                    color: AppColors.textBody,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        today.color?.name ?? '색상 미정',
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.titleS.copyWith(height: 1),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (today.color != null)
                      Text(
                        today.color!.hexCode.toUpperCase(),
                        style: AppTextStyles.bodyM.copyWith(
                          height: 1,
                          color: AppColors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _StatusBadge(status: today.status),
        ],
      ),
    );
  }

  String _recolorMascot(String source, Color color) {
    final darkerColor = Color.lerp(color, Colors.black, 0.08)!;
    final lighterColor = Color.lerp(color, Colors.white, 0.42)!;
    final cheekColor = Color.lerp(color, Colors.white, 0.12)!;

    return source
        .replaceAll('#FF5959', _toHex(darkerColor))
        .replaceAll('#FFBFBF', _toHex(lighterColor))
        .replaceAll('#FD9191', _toHex(cheekColor));
  }

  Color? _colorFromHex(String? hexCode) {
    if (hexCode == null) return null;
    final value = int.tryParse(hexCode.replaceFirst('#', ''), radix: 16);
    if (value == null || hexCode.replaceFirst('#', '').length != 6) {
      return null;
    }
    return Color(0xFF000000 | value);
  }

  String _toHex(Color color) =>
      '#${color.toARGB32().toRadixString(16).substring(2)}'.toUpperCase();
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final HomeDayStatus status;

  @override
  Widget build(BuildContext context) {
    final isVerified = status == HomeDayStatus.verified;
    final label = switch (status) {
      HomeDayStatus.unverified => '미인증',
      HomeDayStatus.verified => '인증 완료',
      HomeDayStatus.missed => '놓친 날',
      HomeDayStatus.reserved => '예약',
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isVerified
            ? AppColors.green600.withValues(alpha: 0.12)
            : AppColors.gray50,
        borderRadius: AppRadius.pill,
        border: Border.all(
          color: isVerified
              ? AppColors.green600.withValues(alpha: 0.4)
              : AppColors.gray100,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (status != HomeDayStatus.unverified && !isVerified) ...[
            Container(
              width: 6,
              height: 6,
              decoration: const BoxDecoration(
                color: AppColors.gray400,
                borderRadius: AppRadius.pill,
              ),
            ),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: AppTextStyles.captionL.copyWith(
              color: isVerified ? AppColors.textSuccess : AppColors.textBody,
            ),
          ),
        ],
      ),
    );
  }
}
