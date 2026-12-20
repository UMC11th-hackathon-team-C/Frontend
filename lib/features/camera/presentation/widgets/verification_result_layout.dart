import 'package:flutter/material.dart';

/// 인증 결과 카드와 액션을 안전 영역 안에 배치하고, 작은 화면에서는 스크롤합니다.
class VerificationResultLayout extends StatelessWidget {
  const VerificationResultLayout({
    super.key,
    required this.header,
    required this.card,
    required this.actions,
    required this.scrollKey,
  });

  final Widget header;
  final Widget card;
  final Widget actions;
  final Key scrollKey;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          key: scrollKey,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [header, card, actions],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
