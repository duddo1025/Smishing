import 'package:flutter/foundation.dart';

import '../models/feedback_record.dart';

/// 피드백을 저장하는 "자리"입니다.
/// 나중에 파일, 로컬 DB, 서버(FastAPI)에 저장하고 싶으면
/// 이 클래스를 상속(implements)한 새 클래스를 만들어 교체하면 됩니다.
abstract class FeedbackStore {
  void add(FeedbackRecord record);
  List<FeedbackRecord> getAll();
}

/// 지금 사용하는 저장소: 앱이 켜져 있는 동안만 기억합니다.
/// (앱을 껐다 켜면 사라져요. 영구 저장은 아직 구현하지 않았습니다.)
class InMemoryFeedbackStore implements FeedbackStore {
  final List<FeedbackRecord> _records = [];

  @override
  void add(FeedbackRecord record) {
    _records.add(record);
    // 테스트할 때 VS Code 디버그 콘솔에서 기록이 쌓이는지 확인할 수 있어요.
    debugPrint(
      '[피드백 기록] ${record.type.name} / '
      '문자 ${record.messageId} / ${record.levelAtTime?.label} '
      '${record.scoreAtTime}점',
    );
  }

  @override
  List<FeedbackRecord> getAll() => List.unmodifiable(_records);
}
