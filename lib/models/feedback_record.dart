import 'risk_analysis.dart';

/// 사용자가 남긴 피드백의 종류
enum FeedbackType {
  restoredAsSafe, // 스팸함에서 정상 메시지로 복구
  reportedAsSpam, // 스팸으로 직접 신고
  analysisCorrect, // "분석이 맞아요"
  analysisWrong, // "분석이 틀렸어요"
}

/// 피드백 1건의 기록
/// 나중에 AI 판별 개선에 쓸 수 있도록, 당시의 점수와 등급도 함께 남깁니다.
/// (주의: 아직 AI 학습에는 사용되지 않습니다. 기록만 합니다.)
class FeedbackRecord {
  final int messageId;
  final String sender;
  final String content; // 문자 내용 (서버로 보낼 때는 사용자 동의가 필요해요)
  final int? scoreAtTime; // 피드백 당시 위험도 점수
  final RiskLevel? levelAtTime; // 피드백 당시 위험 등급
  final FeedbackType type;
  final DateTime createdAt;

  const FeedbackRecord({
    required this.messageId,
    required this.sender,
    required this.content,
    required this.scoreAtTime,
    required this.levelAtTime,
    required this.type,
    required this.createdAt,
  });

  /// 나중에 파일/서버로 저장하거나 보낼 때 쓰는 형태
  Map<String, dynamic> toJson() => {
    'messageId': messageId,
    'sender': sender,
    'content': content,
    'scoreAtTime': scoreAtTime,
    'levelAtTime': levelAtTime?.name,
    'type': type.name,
    'createdAt': createdAt.toIso8601String(),
  };
}
