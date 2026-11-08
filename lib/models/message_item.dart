import 'package:flutter/material.dart';

import 'risk_analysis.dart';

/// 문자가 들어 있는 보관함
enum MessageFolder { inbox, spam }

/// 사용자가 직접 내린 판단 (없으면 none)
enum UserVerdict { none, safe, spam }

/// AI(분석) 결과에 대한 사용자 피드백
enum AnalysisFeedback { none, correct, wrong }

/// 문자 1통의 정보
class MessageItem {
  final int id;
  final String sender; // 보낸 사람
  final String content; // 내용
  final DateTime receivedAt; // 받은 시간
  final int unreadCount; // 안 읽은 개수
  final IconData icon; // 프로필 아이콘
  final Color color; // 프로필 배경색

  final RiskAnalysis? analysis; // 위험도 분석 결과 (분석 전에는 null)
  final MessageFolder folder; // 지금 들어 있는 보관함
  final UserVerdict userVerdict; // 사용자가 정상/스팸으로 직접 처리했는지
  final AnalysisFeedback analysisFeedback; // 분석 결과에 대한 피드백

  const MessageItem({
    required this.id,
    required this.sender,
    required this.content,
    required this.receivedAt,
    this.unreadCount = 0,
    this.icon = Icons.person,
    this.color = const Color(0xFFDCEBFF),
    this.analysis,
    this.folder = MessageFolder.inbox,
    this.userVerdict = UserVerdict.none,
    this.analysisFeedback = AnalysisFeedback.none,
  });

  /// 스팸함에 들어 있는지
  bool get isSpam => folder == MessageFolder.spam;

  MessageItem copyWith({
    int? unreadCount,
    RiskAnalysis? analysis,
    MessageFolder? folder,
    UserVerdict? userVerdict,
    AnalysisFeedback? analysisFeedback,
  }) {
    return MessageItem(
      id: id,
      sender: sender,
      content: content,
      receivedAt: receivedAt,
      unreadCount: unreadCount ?? this.unreadCount,
      icon: icon,
      color: color,
      analysis: analysis ?? this.analysis,
      folder: folder ?? this.folder,
      userVerdict: userVerdict ?? this.userVerdict,
      analysisFeedback: analysisFeedback ?? this.analysisFeedback,
    );
  }
}
