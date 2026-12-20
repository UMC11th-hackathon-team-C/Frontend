import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/core/error/app_exception.dart';
import 'package:team_c_app/core/widgets/calendar/calendar_date_grid.dart';
import 'package:team_c_app/core/widgets/calendar/calendar_legend.dart';
import 'package:team_c_app/core/widgets/color_mark.dart';
import 'package:team_c_app/core/widgets/common_app_bar.dart';
import 'package:team_c_app/core/widgets/common_error_view.dart';
import 'package:team_c_app/core/widgets/common_refresh.dart';
import 'package:team_c_app/features/collection/data/repositories/collection_repository.dart';
import 'package:team_c_app/features/collection/domain/entities/collection_calendar.dart';
import 'package:team_c_app/features/collection/presentation/view_models/collection_view_model.dart';
import 'package:team_c_app/core/widgets/gradation_glow.dart';
import 'package:team_c_app/features/camera/presentation/routes/photo_verification_flow.dart';
import 'package:team_c_app/features/collection/presentation/widgets/collection_delete_sheet.dart';
import 'package:team_c_app/features/collection/presentation/widgets/collection_empty_card.dart';
import 'package:team_c_app/features/collection/presentation/widgets/collection_photo_modal.dart';
import 'package:team_c_app/features/mypage/presentation/view_models/mypage_view_model.dart';

class CollectionView extends ConsumerStatefulWidget {
  const CollectionView({super.key});

  @override
  ConsumerState<CollectionView> createState() => _CollectionViewState();
}

class _CollectionViewState extends ConsumerState<CollectionView> {
  DateTime _today = DateUtils.dateOnly(DateTime.now());
  // 보고 있는 달 (항상 1일로 둠)
  late DateTime _month = DateTime(_today.year, _today.month);
  DateTime? _selectedDate;

  // 화면을 켜둔 채 자정을 넘기거나, 백그라운드에서 날짜가 바뀐 뒤 돌아와도 오늘을 갱신
  Timer? _midnightTimer;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _refreshToday);
    _scheduleMidnight();
  }

  @override
  void dispose() {
    _midnightTimer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _scheduleMidnight() {
    _midnightTimer?.cancel();
    final now = DateTime.now();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1);
    _midnightTimer = Timer(nextMidnight.difference(now), _refreshToday);
  }

  void _refreshToday() {
    _scheduleMidnight();
    final today = DateUtils.dateOnly(DateTime.now());
    if (today != _today) setState(() => _today = today);
  }

  // DateTime이 13월·0월을 알아서 다음 해·이전 해로 넘겨줌
  void _moveMonth(int delta) {
    setState(() => _month = DateTime(_month.year, _month.month + delta));
  }

  @override
  Widget build(BuildContext context) {
    final calendarAsync = ref.watch(collectionCalendarProvider(_month));
    // 다시 받는 중에는 이전 달력을 그대로 보여 줌
    final calendar = calendarAsync.value;
    // 첫 인증 전이면 달력 대신 빈 화면. 인증 횟수를 모르면(불러오는 중·실패) 달력을 보여 줌
    final summary = ref.watch(mypageSummaryProvider);
    final isFirstTime =
        !summary.hasError && summary.value?.verifiedDayCount == 0;

    // 마지막으로 받은 결과가 실패면 오류 화면 (새로고침 실패 포함)
    if (calendarAsync.hasError && !calendarAsync.isLoading) {
      return CommonErrorView.fromError(
        calendarAsync.error,
        onRetry: () => ref.invalidate(collectionCalendarProvider(_month)),
        onHome: () => context.go('/home'),
      );
    }

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          const Positioned(
            top: -90,
            right: -90,
            child: GradationGlow(color: AppColors.gradationPink, opacity: 0.4),
          ),
          const Positioned(
            bottom: 144,
            left: -120,
            child: GradationGlow(color: AppColors.gradationBlue, opacity: 0.4),
          ),
          CommonRefresh(
            onRefresh: () async {
              try {
                ref.invalidate(collectionCalendarProvider(_month));
                ref.invalidate(mypageSummaryProvider);
                await ref.read(collectionCalendarProvider(_month).future);
              } catch (_) {
                // 실패하면 build에서 오류 화면을 그림
              }
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              // 로고를 내용과 함께 올리므로 상단 여백을 직접 줌
              padding: EdgeInsets.only(
                top: CommonAppBar.topOffsetOf(context),
                bottom: MediaQuery.paddingOf(context).bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 로고는 자체 좌우 여백이 있어 screenInsets 바깥에 둠
                  const CommonAppBar.logo(primary: false),
                  Padding(
                    padding: AppLayout.screenInsets,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),
                        const Text('컬렉션', style: AppTextStyles.titleL),
                        const SizedBox(height: 4),
                        Text(
                          isFirstTime
                              ? '사진으로 인증한 날이 여기에 모여요'
                              : '인증한 날을 눌러 그날의 사진을 볼 수 있어요',
                          style: AppTextStyles.bodyM.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        SizedBox(height: 18),
                        if (isFirstTime)
                          CollectionEmptyCard(
                            onTakePhoto: () => openPhotoVerification(
                              context,
                              ref,
                              useCamera: true,
                            ),
                          )
                        else
                          Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16.15,
                            vertical: 19.74,
                          ),
                          decoration: BoxDecoration(
                            color: Color(0xFFF9F9F9),
                            borderRadius: BorderRadius.circular(21.538),
                            border: Border.all(color: const Color(0xFFEEEEEE)),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x1A555555),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              _CalendarHeader(
                                month: _month,
                                onPrevious: () => _moveMonth(-1),
                                // 이번 달보다 뒤로는 못 넘김 (시안에서 회색 화살표)
                                onNext:
                                    _month.isBefore(
                                      DateTime(_today.year, _today.month),
                                    )
                                    ? () => _moveMonth(1)
                                    : null,
                              ),
                              const SizedBox(height: 12.56),
                              CalendarDateGrid(
                                month: _month,
                                inMonthCellColor: const Color(0xFFF9F9F9),
                                today: _today,
                                selectedDate: _selectedDate,
                                onDateSelected: (date) {
                                  // 선택 상태로 바꾸고
                                  setState(() => _selectedDate = date);

                                  final day = calendar?.dayOf(date);
                                  // 사진을 보여줄 수 없으면 얼리리턴
                                  if (day == null || !day.isVerified) return;

                                  // 모달을 먼저 띄우고, 사진은 모달 안에서 받아옴
                                  final repository = ref.read(
                                    collectionRepositoryProvider,
                                  );
                                  int? userColorId;
                                  showCollectionPhotoModal(
                                    context,
                                    date: date,
                                    colorName: day.colorName,
                                    colorHex: day.hexCode,
                                    loadPhotos: () async {
                                      final photo = await repository.fetchPhoto(
                                        day.missionId,
                                      );
                                      userColorId = photo.userColorId;
                                      final url = photo.photoUrl;
                                      return url == null ? const [] : [url];
                                    },
                                    // 사진을 받아온 뒤에만 보이는 버튼이라 userColorId가 채워져 있음
                                    onViewColor: () {
                                      final id = userColorId;
                                      if (id == null) return;
                                      Navigator.of(
                                        context,
                                        rootNavigator: true,
                                      ).pop();
                                      context.push('/color-book/$id');
                                    },
                                    onDelete: (_) async {
                                      final confirmed =
                                          await showDeletePhotoSheet(context);
                                      if (!confirmed || !context.mounted) {
                                        return;
                                      }

                                      // 사진 모달부터 닫음 (모달이 root Navigator에 떠 있음)
                                      // 실패 스낵바가 모달 딤 밑에 깔리지 않게 하려는 것
                                      Navigator.of(
                                        context,
                                        rootNavigator: true,
                                      ).pop();

                                      try {
                                        await repository.deletePhoto(
                                          day.missionId,
                                        );
                                        if (!context.mounted) return;
                                        // 달력 데이터를 새로 받아 사진 상태를 반영
                                        ref.invalidate(
                                          collectionCalendarProvider(_month),
                                        );
                                      } on AppException catch (e) {
                                        if (!context.mounted) return;
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(content: Text(e.message)),
                                        );
                                      }
                                    },
                                  );
                                },
                                markBuilder: (date) {
                                  final day = calendar?.dayOf(date);
                                  return day == null
                                      ? null
                                      : _DayMark(day: day, today: _today);
                                },
                              ),
                              const SizedBox(height: 12.56),
                              const Align(
                                alignment: Alignment.centerLeft,
                                child: CalendarLegend(showReserved: false),
                              ),
                              // 처음 받는 중
                              if (calendar == null) ...[
                                const SizedBox(height: 16),
                                const SizedBox.square(
                                  dimension: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CalendarHeader extends StatelessWidget {
  const _CalendarHeader({
    required this.month,
    required this.onPrevious,
    required this.onNext,
  });

  final DateTime month;
  final VoidCallback onPrevious;

  /// null이면 화살표가 회색으로 비활성화됨
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: onPrevious,
          tooltip: '이전 달',
          color: AppColors.iconStrong,
          icon: const Icon(Icons.chevron_left),
        ),
        Text('${month.year}년 ${month.month}월', style: AppTextStyles.titleS),
        IconButton(
          onPressed: onNext,
          tooltip: '다음 달',
          color: AppColors.iconStrong,
          disabledColor: AppColors.textDisabled,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}

/// 날짜 숫자 아래 붓자국 (+ 조합 색이면 오른쪽 위 ✦, 내일 예약이면 숫자 옆 '내일')
class _DayMark extends StatelessWidget {
  const _DayMark({required this.day, required this.today});

  final CollectionDay day;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    // shortcut: 인증 안 된 날은 오늘 기준 과거면 놓친 날, 미래면 예약으로 봄. 서버가 상태를 따로 주면 그걸로 교체
    final ColorMarkType? type = day.isVerified
        ? ColorMarkType.filled
        : day.date.isBefore(today)
        ? ColorMarkType.missed
        : day.date.isAfter(today)
        ? ColorMarkType.reserved
        : null;
    if (type == null) return const SizedBox.shrink();

    // Duration 대신 달력 필드로 더해야 DST 바뀌는 날에도 다음 날 자정이 나옴
    final isTomorrow = DateUtils.isSameDay(
      day.date,
      DateTime(today.year, today.month, today.day + 1),
    );

    return Stack(
      children: [
        Positioned(
          left: 4,
          bottom: 6,
          child: ColorMark(
            type: type,
            colorHex: day.hexCode,
            width: 30,
            height: 17,
          ),
        ),
        if (type == ColorMarkType.reserved && isTomorrow)
          Positioned(
            left: 24,
            top: 8,
            child: Text(
              '내일',
              style: AppTextStyles.captionS.copyWith(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF5FCFA6), // 범례의 예약 점선 색
              ),
            ),
          ),
        if (day.isMixed && day.isVerified)
          const Positioned(
            top: 5,
            right: 5,
            child: Icon(Icons.auto_awesome, size: 10, color: AppColors.gray700),
          ),
      ],
    );
  }
}
