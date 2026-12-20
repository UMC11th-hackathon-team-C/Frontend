import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:team_c_app/features/camera/domain/entities/color_verification_result.dart';
import 'package:team_c_app/features/camera/domain/repositories/color_verification_repository.dart';
import 'package:team_c_app/features/camera/presentation/providers/color_verification_repository_provider.dart';
import 'package:team_c_app/features/camera/presentation/views/color_verification_failure_view.dart';
import 'package:team_c_app/features/camera/presentation/views/color_verification_pending_view.dart';
import 'package:team_c_app/features/camera/presentation/views/color_verification_success_view.dart';
import 'package:team_c_app/features/camera/presentation/views/verification_copy.dart';
import 'package:team_c_app/features/collection/presentation/view_models/collection_view_model.dart';
import 'package:team_c_app/features/color_book/presentation/view_models/color_book_view_model.dart';
import 'package:team_c_app/features/color_draw/data/repositories/today_mission_repository_impl.dart';
import 'package:team_c_app/features/home/presentation/view_models/home_view_model.dart';
import 'package:team_c_app/features/mypage/presentation/view_models/mypage_view_model.dart';

/// 사진을 인증하는 동안 진행 화면을 보여주고 결과에 따라 성공·실패 화면으로 전환합니다.
class ColorVerificationView extends ConsumerStatefulWidget {
  const ColorVerificationView({super.key, required this.image, this.onRetry});

  final XFile image;
  final Future<void> Function()? onRetry;

  @override
  ConsumerState<ColorVerificationView> createState() =>
      _ColorVerificationViewState();
}

class _ColorVerificationViewState extends ConsumerState<ColorVerificationView> {
  ColorVerificationResult? _result;
  bool _isVerifying = true;
  ColorVerificationErrorType? _error;

  // 오늘의 색. 이름은 제목, 색은 사진 자리 그라데이션에 씀
  String? _todayColorName;
  String? _todayColorHex;

  @override
  void initState() {
    super.initState();
    _loadTodayColor();
    _verifyPhoto();
  }

  // 오늘의 색 API (홈·색 뽑기와 같은 저장소). 인증 요청과 동시에 보냄
  Future<void> _loadTodayColor() async {
    try {
      final mission = await ref
          .read(todayMissionRepositoryProvider)
          .fetchTodayMission();
      if (!mounted) return;
      setState(() {
        _todayColorName = mission.colorName;
        _todayColorHex = mission.hexCode;
      });
    } catch (_) {
      // 못 받아도 분석 화면은 그대로 보여 줌 (제목 "오늘의 색", 회색 사진 자리)
    }
  }

  Future<void> _verifyPhoto() async {
    setState(() {
      _isVerifying = true;
      _error = null;
      _result = null;
    });

    // 취소로 화면이 먼저 닫혀도 갱신은 해야 해서 컨테이너를 미리 잡아 둠
    // (닫힌 뒤엔 ref를 못 씀)
    final container = ProviderScope.containerOf(context, listen: false);

    try {
      final result = await ref
          .read(colorVerificationRepositoryProvider)
          .verifyPhoto(widget.image.path);
      // 성공하면 서버에 저장됐으니 홈·컬렉션 달력·컬러 도감·인증 횟수를 다시 받게 함
      // ("홈으로"는 탭 이동이 아니라 탭의 새로고침을 안 거침)
      if (result.isSuccess) {
        container
          ..invalidate(homeViewModelProvider)
          ..invalidate(collectionCalendarProvider)
          ..invalidate(colorBookProvider)
          // 컬렉션 빈 화면(첫 인증 전) 판단에도 씀
          ..invalidate(mypageSummaryProvider);
      }
      if (!mounted) return;
      setState(() {
        _result = result;
        _isVerifying = false;
      });
    } on ColorVerificationException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.type;
        _isVerifying = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = ColorVerificationErrorType.unknown;
        _isVerifying = false;
      });
    }
  }

  // 다른 사진으로 다시 인증 (카메라를 다시 열거나 이전 화면으로)
  Future<void> _retake() async {
    if (widget.onRetry != null) {
      await widget.onRetry!();
    } else if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  // 분석 중 취소. 이미 보낸 요청의 결과는 무시함
  void _cancel() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isVerifying) {
      return ColorVerificationPendingView(
        colorName: _todayColorName,
        colorHex: _todayColorHex,
        onCancel: _cancel,
      );
    }

    final result = _result;
    final error = _error;
    if (error == null && result != null && result.isSuccess) {
      return ColorVerificationSuccessView(result: result);
    }

    final copy = error != null
        ? VerificationFailureCopy.error(error)
        : VerificationFailureCopy.mismatch(
            _nonEmpty(result?.colorName) ?? _todayColorName,
          );

    return ColorVerificationFailureView(
      copy: copy,
      representativeColorHexCodes: result?.representativeColorHexCodes,
      onRetry: switch (copy.retry) {
        VerificationRetry.none => null,
        VerificationRetry.retake => _retake,
        VerificationRetry.resend => _verifyPhoto,
      },
    );
  }
}

String? _nonEmpty(String? value) =>
    value == null || value.isEmpty ? null : value;
