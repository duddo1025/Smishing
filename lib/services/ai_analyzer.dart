import '../models/risk_analysis.dart';

/// AI가 돌려주는 결과
class AiAnalysisResult {
  final int score; // AI가 판단한 위험도 0~100
  final String reason; // AI가 만든 판별 근거 문장

  const AiAnalysisResult({required this.score, required this.reason});
}

/// AI 문맥 분석기를 꽂는 "연결 자리"입니다.
///
/// 중요: 지금은 이 설계도(인터페이스)만 있고, 실제 AI 구현은 없습니다.
/// 그래서 앱은 규칙 기반 분석 결과만 사용하고, 화면에도 "AI 미연결"이라고 표시해요.
///
/// 나중에 연결하는 방법:
/// 1) 이 클래스를 implements 하는 클래스를 만든다. (예: FastApiAiAnalyzer)
/// 2) analyze() 안에서 FastAPI 서버로 요청을 보낸다.
/// 3) MessageAnalysisService(aiAnalyzer: FastApiAiAnalyzer()) 처럼 넣어 준다.
///
/// API 키는 앱 코드에 직접 쓰지 마세요.
/// 키는 FastAPI 서버(환경변수)에만 두고, 앱은 서버 주소만 알면 됩니다.
abstract class AiAnalyzer {
  /// 결과를 못 받으면 null을 돌려주세요. (그러면 규칙 기반 결과만 사용합니다)
  Future<AiAnalysisResult?> analyze({
    required String sender,
    required String content,
    required RiskAnalysis ruleResult,
  });
}
