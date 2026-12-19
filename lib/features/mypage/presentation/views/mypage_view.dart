import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:team_c_app/core/widgets/common_button.dart';
import 'package:team_c_app/features/auth/data/repositories/auth_repository_impl.dart';

class MypageView extends ConsumerWidget {
  const MypageView({super.key});

  // TODO: 임시 로그아웃 (테스트용). 마이페이지 UI 작업 때 ViewModel로 옮기고
  // 서버 로그아웃 API가 나오면 같이 호출
  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    await ref.read(authRepositoryProvider).logout();
    if (!context.mounted) return;
    context.go('/auth/login');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('마이페이지 화면'),
            const SizedBox(height: 24),
            CommonButton(
              text: '로그아웃 (임시)',
              variant: CommonButtonVariant.secondary,
              width: 200,
              onPressed: () => _logout(context, ref),
            ),
          ],
        ),
      ),
    );
  }
}
