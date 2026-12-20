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

  // 시안 간격이 다 들어가는 높이. 이보다 낮으면(SE 등) 간격을 줄여 버튼이 보이게 함
  static const _compactHeight = 720.0;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxHeight < _compactHeight;
          // 시안: 제목 top 88(상태바 44 제외), 카드 top 196 → 위 44, 문구 영역 108
          // 작은 화면: 위 12, 문구 영역 92 (2줄 문구 80 + 간격 12)
          final top = compact ? 12.0 : 44.0;
          final headerHeight = compact ? 92.0 : 108.0;

          return SingleChildScrollView(
            key: scrollKey,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, top, 20, 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        // 문구가 2줄이어도 카드가 안 움직이게 영역 높이 고정
                        // 글자를 키워 넘칠 때만 늘어남
                        ConstrainedBox(
                          constraints: BoxConstraints(minHeight: headerHeight),
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: header,
                          ),
                        ),
                        card,
                      ],
                    ),
                    SizedBox(height: compact ? 0 : 24),
                    actions,
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
