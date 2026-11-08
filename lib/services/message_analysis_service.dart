import '../models/risk_analysis.dart';
import 'ai_analyzer.dart';
import 'rule_based_analyzer.dart';

/// 문자 분석을 총괄하는 서비스
/// 1) 규칙 기반 분석을 항상 먼저 실행합니다.
/// 2) AI 분석기가 연결되어 있을 때만 AI 결과를 합칩니다.
///    (지금은 연결된 AI가 없으므로 항상 규칙 기반 결과만 사용합니다.)
class MessageAnalysisService {
  final RuleBasedAnalyzer ruleAnalyzer;
  final AiAnalyzer? aiAnalyzer; // null이면 AI 미연결

  const MessageAnalysisService({
    this.ruleAnalyzer = const RuleBasedAnalyzer(),
    this.aiAnalyzer,
  });

  Future<RiskAnalysis> analyze({
    required String sender,
    required String content,
  }) async {
    final ruleResult = ruleAnalyzer.analyze(sender: sender, content: content);

    final ai = aiAnalyzer;
    if (ai == null) return ruleResult;

    try {
      final aiResult = await ai.analyze(
        sender: sender,
        content: content,
        ruleResult: ruleResult,
      );
      if (aiResult == null) return ruleResult;

      // 규칙 60% + AI 40%로 합칩니다. (비율은 AI 연결 후 실제 데이터로 조정 필요)
      final mixed = (ruleResult.score * 0.6 + aiResult.score * 0.4).round();
      final score = mixed.clamp(0, 100).toInt();
      return ruleResult.copyWith(
        score: score,
        level: RiskLevel.fromScore(score),
        aiSummary: aiResult.reason,
        analyzedBy: '규칙 + AI 분석',
      );
    } catch (_) {
      // AI 호출이 실패해도 규칙 기반 결과로 계속 동작합니다.
      return ruleResult;
    }
  }
}
