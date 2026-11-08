/// 위험 등급
/// 기준 점수는 이 파일 한 곳에서만 관리합니다. (바꾸고 싶으면 아래 두 숫자만 수정)
enum RiskLevel {
  low, // 0~29점
  caution, // 30~69점
  high; // 70~100점

  static const int cautionMinScore = 30;
  static const int highMinScore = 70;

  /// 점수로 등급을 계산합니다.
  static RiskLevel fromScore(int score) {
    if (score >= highMinScore) return RiskLevel.high;
    if (score >= cautionMinScore) return RiskLevel.caution;
    return RiskLevel.low;
  }

  String get label {
    switch (this) {
      case RiskLevel.low:
        return '낮음';
      case RiskLevel.caution:
        return '주의';
      case RiskLevel.high:
        return '높음';
    }
  }
}

/// 의심 유형
enum SuspectedType {
  none('정상으로 보임'),
  spam('스팸·사기 의심'),
  smishing('스미싱 의심'),
  unclear('주의 필요');

  final String label;
  const SuspectedType(this.label);
}

/// 위험 요소의 종류 (요구사항의 ①~⑥ 기준과 대응)
enum RiskCategory {
  url('링크'),
  personalInfo('개인정보 요구'),
  money('금전 유도'),
  impersonation('기관 사칭'),
  urgency('긴급성·압박'),
  reward('보상·유혹'),
  combination('복합 신호');

  final String label;
  const RiskCategory(this.label);
}

/// 발견된 위험 요소 1개 (점수와 함께 화면에 그대로 표시됩니다)
class RiskFactor {
  final RiskCategory category;
  final String title; // 짧은 제목
  final String detail; // 실제로 발견된 내용
  final int points; // 더해진 점수

  const RiskFactor({
    required this.category,
    required this.title,
    required this.detail,
    required this.points,
  });
}

/// 문자 1통의 분석 결과
class RiskAnalysis {
  final int score; // 0~100
  final RiskLevel level;
  final SuspectedType type;
  final List<RiskFactor> factors; // 발견된 위험 요소
  final List<String> safeSignals; // 발견된 안심 신호 (점수에는 영향 없음)
  final String summary; // 규칙 기반 요약 (발견된 요소만 사용)
  final List<String> advice; // 사용자 주의사항
  final String? aiSummary; // AI 문맥 분석 결과. AI가 연결되지 않으면 null
  final String analyzedBy; // 어떤 방식으로 분석했는지

  const RiskAnalysis({
    required this.score,
    required this.level,
    required this.type,
    required this.factors,
    required this.safeSignals,
    required this.summary,
    required this.advice,
    this.aiSummary,
    this.analyzedBy = '규칙 기반 분석',
  });

  RiskAnalysis copyWith({
    int? score,
    RiskLevel? level,
    String? aiSummary,
    String? analyzedBy,
  }) {
    return RiskAnalysis(
      score: score ?? this.score,
      level: level ?? this.level,
      type: type,
      factors: factors,
      safeSignals: safeSignals,
      summary: summary,
      advice: advice,
      aiSummary: aiSummary ?? this.aiSummary,
      analyzedBy: analyzedBy ?? this.analyzedBy,
    );
  }
}
