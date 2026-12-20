import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:team_c_app/app/theme/app_colors.dart';
import 'package:team_c_app/app/theme/app_dimens.dart';
import 'package:team_c_app/app/theme/app_text_styles.dart';
import 'package:team_c_app/core/widgets/color_mark.dart';
import 'package:team_c_app/core/widgets/modal.dart';

/// 컬렉션에서 인증한 날을 눌렀을 때 그날의 사진을 보여주는 모달
Future<void> showCollectionPhotoModal(
  BuildContext context, {
  required DateTime date,
  required String colorName,
  required String colorHex,
  required Future<List<String>> Function() loadPhotos,
  ValueChanged<int>? onDelete,
  VoidCallback? onViewColor,
}) {
  return showModal(
    context,
    child: CollectionPhotoModal(
      date: date,
      colorName: colorName,
      colorHex: colorHex,
      loadPhotos: loadPhotos,
      onDelete: onDelete,
      onViewColor: onViewColor,
    ),
  );
}

class CollectionPhotoModal extends StatefulWidget {
  const CollectionPhotoModal({
    super.key,
    required this.date,
    required this.colorName,
    required this.colorHex,
    required this.loadPhotos,
    this.onDelete,
    this.onViewColor,
  });

  final DateTime date;
  final String colorName;
  final String colorHex;

  /// 사진 URL을 받아오는 함수. 모달 안에서 로딩·실패·다시 시도를 처리하려고 함수로 받음
  final Future<List<String>> Function() loadPhotos;

  /// 지금 보고 있는 사진의 index를 넘겨준다. null이면 삭제 버튼을 숨긴다.
  final ValueChanged<int>? onDelete;

  /// 사진을 삭제한 날에 보이는 "도감에서 색 보기". null이면 숨긴다.
  final VoidCallback? onViewColor;

  @override
  State<CollectionPhotoModal> createState() => _CollectionPhotoModalState();
}

class _CollectionPhotoModalState extends State<CollectionPhotoModal> {
  static const _weekdays = ['월', '화', '수', '목', '금', '토', '일'];

  final _pageController = PageController();
  int _page = 0;

  List<String> _imageUrls = const [];
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final urls = await widget.loadPhotos();
      if (!mounted) return;
      setState(() {
        _imageUrls = urls;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  // 사진 URL은 1시간 뒤 만료되므로, 이미지가 깨진 경우에도 URL부터 다시 받음
  void _retry() {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    _load();
  }

  bool get _isDeleted => !_isLoading && !_hasError && _imageUrls.isEmpty;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  String get _dateLabel {
    final d = widget.date;
    final mm = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    return '${d.year}.$mm.$dd (${_weekdays[d.weekday - 1]})';
  }

  void _go(int page) => _pageController.animateToPage(
    page,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  /// 사진 칸: 불러오는 중 → 스피너, 실패 → 안내 + 다시 시도, 성공 → 사진
  Widget _buildPhotos(int count) {
    if (_isLoading) return const _PhotoSpinner();
    if (_hasError) return _PhotoError(onRetry: _retry);
    // 인증한 날인데 사진이 없으면 삭제한 날
    if (count == 0) return const _PhotoDeleted();

    return Stack(
      children: [
        PageView.builder(
          controller: _pageController,
          itemCount: count,
          onPageChanged: (page) => setState(() => _page = page),
          itemBuilder: (_, i) => Image.network(
            _imageUrls[i],
            cacheWidth: 810,
            fit: BoxFit.cover,
            // URL을 받은 뒤 이미지 자체를 받는 동안에도 스피너를 유지
            loadingBuilder: (_, child, progress) =>
                progress == null ? child : const _PhotoSpinner(),
            // URL은 받았지만 이미지가 안 받아진 경우 (만료 등)
            errorBuilder: (_, _, _) => _PhotoError(onRetry: _retry),
          ),
        ),
        if (_page > 0)
          _ArrowButton(
            alignment: Alignment.centerLeft,
            icon: Icons.chevron_left,
            tooltip: '이전 사진',
            onTap: () => _go(_page - 1),
          ),
        if (_page < count - 1)
          _ArrowButton(
            alignment: Alignment.centerRight,
            icon: Icons.chevron_right,
            tooltip: '다음 사진',
            onTap: () => _go(_page + 1),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final count = _imageUrls.length;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(_dateLabel, style: AppTextStyles.titleS)),
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.close, color: AppColors.iconDefault),
              tooltip: '닫기',
            ),
          ],
        ),
        const SizedBox(height: AppLayout.gap8),
        Row(
          children: [
            ColorMark(colorHex: widget.colorHex),
            const SizedBox(width: AppLayout.gap8),
            Text(widget.colorName, style: AppTextStyles.bodyMStrong),
            const SizedBox(width: AppLayout.gap8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: const BoxDecoration(
                color: AppColors.bgSubtle,
                borderRadius: AppRadius.pill,
              ),
              child: Text(
                widget.colorHex.toUpperCase(),
                style: AppTextStyles.captionM.copyWith(
                  color: AppColors.textBody,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppLayout.gap16),
        AspectRatio(
          aspectRatio: 1,
          child: ClipRRect(
            borderRadius: AppRadius.card,
            child: ColoredBox(
              color: AppColors.bgSubtle,
              child: _buildPhotos(count),
            ),
          ),
        ),
        if (widget.onDelete != null && count > 0) ...[
          const SizedBox(height: AppLayout.gap12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => widget.onDelete!(_page),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
              ),
              icon: const Icon(Icons.delete_outline, size: 16),
              label: Text('사진 삭제', style: AppTextStyles.bodyS),
            ),
          ),
        ],
        if (widget.onViewColor != null && _isDeleted) ...[
          const SizedBox(height: AppLayout.gap12),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: widget.onViewColor,
              style: TextButton.styleFrom(foregroundColor: AppColors.textBody),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('도감에서 색 보기', style: AppTextStyles.bodyS),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.chevron_right,
                    size: 16,
                    color: AppColors.iconDefault,
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _ArrowButton extends StatelessWidget {
  const _ArrowButton({
    required this.alignment,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final Alignment alignment;
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppLayout.gap10),
        child: IconButton.filled(
          onPressed: onTap,
          tooltip: tooltip,
          style: IconButton.styleFrom(
            backgroundColor: AppColors.white90,
            foregroundColor: AppColors.iconStrong,
          ),
          icon: Icon(icon),
        ),
      ),
    );
  }
}

class _PhotoSpinner extends StatelessWidget {
  const _PhotoSpinner();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: CircularProgressIndicator(semanticsLabel: '사진 불러오는 중'),
    );
  }
}

/// 사진을 못 불러왔을 때 사진 칸에 보여주는 안내 + 다시 시도
class _PhotoError extends StatelessWidget {
  const _PhotoError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppLayout.gap16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.hide_image_outlined,
              size: 32,
              color: AppColors.iconDefault,
            ),
            const SizedBox(height: AppLayout.gap12),
            const Text(
              '사진을 불러오지 못했어요',
              style: AppTextStyles.bodyMStrong,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              '네트워크를 확인하고 다시 시도해 주세요',
              style: AppTextStyles.captionM.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppLayout.gap16),
            OutlinedButton.icon(
              onPressed: onRetry,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.textStrong,
                backgroundColor: AppColors.gray0,
                side: const BorderSide(color: AppColors.gray200),
                shape: const RoundedRectangleBorder(
                  borderRadius: AppRadius.button,
                ),
              ),
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('다시 시도', style: AppTextStyles.bodySStrong),
            ),
          ],
        ),
      ),
    );
  }
}

/// 사진을 삭제한 날 사진 칸에 보여주는 안내
class _PhotoDeleted extends StatelessWidget {
  const _PhotoDeleted();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppLayout.gap16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              'assets/icons/photo.svg',
              width: 40,
              height: 40,
              excludeFromSemantics: true,
            ),
            const SizedBox(height: AppLayout.gap12),
            const Text(
              '사진을 삭제한 날이에요',
              style: AppTextStyles.bodyMStrong,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              '그날 모은 색은 도감에 남아 있어요',
              style: AppTextStyles.captionM.copyWith(color: AppColors.gray400),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
