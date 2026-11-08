import 'package:flutter/material.dart';

import '../models/risk_analysis.dart';

/// 등급별 진한 색
Color riskColor(RiskLevel level) {
  switch (level) {
    case RiskLevel.low:
      return const Color(0xFF2E7D32); // 초록
    case RiskLevel.caution:
      return const Color(0xFFE65100); // 주황
    case RiskLevel.high:
      return const Color(0xFFD32F2F); // 빨강
  }
}

/// 등급별 연한 배경색
Color riskBackground(RiskLevel level) {
  switch (level) {
    case RiskLevel.low:
      return const Color(0xFFF1F8F1);
    case RiskLevel.caution:
      return const Color(0xFFFFF4E5);
    case RiskLevel.high:
      return const Color(0xFFFFF5F5);
  }
}

/// 목록에서 발신자 이름 옆에 붙는 작은 라벨 ("주의", "위험 92점")
/// 낮음 등급이면 아무것도 보여주지 않습니다.
class RiskBadge extends StatelessWidget {
  final RiskLevel level;
  final int? score; // 값이 있으면 라벨 끝에 "92점"을 붙임

  const RiskBadge({super.key, required this.level, this.score});

  @override
  Widget build(BuildContext context) {
    if (level == RiskLevel.low) return const SizedBox.shrink();

    final name = level == RiskLevel.high ? '위험' : '주의';
    final text = score == null ? name : '$name $score점';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: riskColor(level),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 11),
      ),
    );
  }
}
