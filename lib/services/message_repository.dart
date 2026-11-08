import 'package:flutter/foundation.dart';

import '../data/dummy_messages.dart';
import '../models/feedback_record.dart';
import '../models/message_item.dart';
import '../models/risk_analysis.dart';
import 'feedback_store.dart';
import 'message_analysis_service.dart';

/// 앱 전체가 함께 쓰는 "문자 보관소"입니다.
/// 메시지함, 스팸함, 상세 화면이 모두 여기 데이터를 보기 때문에
/// 여기서 값이 바뀌면 모든 화면이 같이 바뀝니다. (ChangeNotifier)
class MessageRepository extends ChangeNotifier {
  MessageRepository({
    MessageAnalysisService analysisService = const MessageAnalysisService(),
    FeedbackStore? feedbackStore,
  }) : _analysisService = analysisService,
       _feedbackStore = feedbackStore ?? InMemoryFeedbackStore();

  /// 앱에서 쓰는 공용 보관소
  static final MessageRepository instance = MessageRepository();

  final MessageAnalysisService _analysisService;
  final FeedbackStore _feedbackStore;

  List<MessageItem> _messages = [];
  bool _loaded = false;

  // ---------- 화면에서 읽는 값 ----------

  /// 메시지함 (스팸함으로 분류되지 않은 문자, 최신순)
  List<MessageItem> get inboxMessages => _sortedBy(MessageFolder.inbox);

  /// 스팸함 (최신순)
  List<MessageItem> get spamMessages => _sortedBy(MessageFolder.spam);

  /// 지금까지 쌓인 사용자 피드백 기록
  List<FeedbackRecord> get feedbackRecords => _feedbackStore.getAll();

  MessageItem? findById(int id) {
    for (final m in _messages) {
      if (m.id == id) return m;
    }
    return null;
  }

  List<MessageItem> _sortedBy(MessageFolder folder) {
    final list = _messages.where((m) => m.folder == folder).toList();
    list.sort((a, b) => b.receivedAt.compareTo(a.receivedAt));
    return list;
  }

  // ---------- 시작: 분석하고 자동 분류 ----------

  /// 앱 시작 시 한 번 실행합니다.
  /// 모든 문자를 분석해서 위험도 "높음"(70점 이상)은 스팸함으로 보냅니다.
  Future<void> load() async {
    if (_loaded) return;

    final analyzed = <MessageItem>[];
    for (final message in getDummyMessages()) {
      final result = await _analysisService.analyze(
        sender: message.sender,
        content: message.content,
      );
      analyzed.add(
        message.copyWith(
          analysis: result,
          folder: result.level == RiskLevel.high
              ? MessageFolder.spam
              : MessageFolder.inbox,
        ),
      );
    }

    _messages = analyzed;
    _loaded = true;
    notifyListeners();
  }

  // ---------- 사용자 행동 ----------

  /// 스팸함의 문자를 정상 메시지로 복구 → 메시지함으로 이동, 스팸함에서는 사라짐
  void restoreToInbox(int id) {
    final message = findById(id);
    if (message == null || message.folder != MessageFolder.spam) return;

    _update(
      id,
      (m) => m.copyWith(
        folder: MessageFolder.inbox,
        userVerdict: UserVerdict.safe,
      ),
    );
    _record(message, FeedbackType.restoredAsSafe);
  }

  /// 메시지함의 문자를 스팸으로 직접 신고 → 스팸함으로 이동
  void reportAsSpam(int id) {
    final message = findById(id);
    if (message == null || message.folder != MessageFolder.inbox) return;

    _update(
      id,
      (m) =>
          m.copyWith(folder: MessageFolder.spam, userVerdict: UserVerdict.spam),
    );
    _record(message, FeedbackType.reportedAsSpam);
  }

  /// "이 분석이 맞나요?"에 대한 답을 저장
  void sendAnalysisFeedback(int id, {required bool correct}) {
    final message = findById(id);
    if (message == null || message.analysis == null) return;

    _update(
      id,
      (m) => m.copyWith(
        analysisFeedback: correct
            ? AnalysisFeedback.correct
            : AnalysisFeedback.wrong,
      ),
    );
    _record(
      message,
      correct ? FeedbackType.analysisCorrect : FeedbackType.analysisWrong,
    );
  }

  // ---------- 내부 도우미 ----------

  void _update(int id, MessageItem Function(MessageItem) change) {
    final index = _messages.indexWhere((m) => m.id == id);
    if (index == -1) return;
    _messages[index] = change(_messages[index]);
    notifyListeners();
  }

  void _record(MessageItem message, FeedbackType type) {
    _feedbackStore.add(
      FeedbackRecord(
        messageId: message.id,
        sender: message.sender,
        content: message.content,
        scoreAtTime: message.analysis?.score,
        levelAtTime: message.analysis?.level,
        type: type,
        createdAt: DateTime.now(),
      ),
    );
  }
}
