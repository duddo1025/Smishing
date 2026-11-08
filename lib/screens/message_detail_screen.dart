import 'package:flutter/material.dart';

import '../models/message_item.dart';
import '../models/risk_analysis.dart';
import '../services/message_repository.dart';
import '../utils/time_format.dart';
import '../widgets/risk_badge.dart';

/// 문자 상세 화면
/// 문자 객체를 직접 받지 않고 id만 받아서, 보관소(MessageRepository)에서
/// 최신 상태를 읽어요. 그래서 복구/신고 버튼을 누르면 이 화면도 바로 바뀝니다.
class MessageDetailScreen extends StatelessWidget {
  final int messageId;

  const MessageDetailScreen({super.key, required this.messageId});

  @override
  Widget build(BuildContext context) {
    final repository = MessageRepository.instance;

    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        final message = repository.findById(messageId);

        if (message == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('문자를 찾을 수 없어요.')),
          );
        }

        return Scaffold(
          appBar: AppBar(title: Text(message.sender)),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _StatusNotice(message: message),
                Text(
                  message.sender,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatFullTime(message.receivedAt),
                  style: const TextStyle(color: Colors.grey),
                ),
                const Divider(height: 32),
                SelectableText(
                  message.content,
                  style: const TextStyle(fontSize: 16, height: 1.5),
                ),
                const SizedBox(height: 24),
                _AnalysisCard(message: message),
                const SizedBox(height: 16),
                _FeedbackSection(message: message),
                const SizedBox(height: 16),
                _ActionButton(message: message),
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// 맨 위 안내 박스: 스팸함에 있는지, 복구한 문자인지
class _StatusNotice extends StatelessWidget {
  final MessageItem message;

  const _StatusNotice({required this.message});

  @override
  Widget build(BuildContext context) {
    String? text;
    Color color = Colors.red;
    Color background = riskBackground(RiskLevel.high);

    if (message.folder == MessageFolder.spam) {
      text = message.userVerdict == UserVerdict.spam
          ? '직접 스팸으로 신고해서 스팸함에 있는 문자예요.'
          : '위험도가 높아 스팸함으로 자동 분류된 문자예요.';
    } else if (message.userVerdict == UserVerdict.safe) {
      text = '정상 메시지로 복구한 문자예요.';
      color = riskColor(RiskLevel.low);
      background = riskBackground(RiskLevel.low);
    }

    if (text == null) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }
}

/// 분석 결과 카드: 점수, 등급, 발견된 위험 요소, 요약, 주의사항
class _AnalysisCard extends StatelessWidget {
  final MessageItem message;

  const _AnalysisCard({required this.message});

  @override
  Widget build(BuildContext context) {
    final analysis = message.analysis;
    if (analysis == null) {
      return const Text('아직 분석되지 않은 문자예요.');
    }

    final color = riskColor(analysis.level);
    final pointSum = analysis.factors.fold<int>(0, (sum, f) => sum + f.points);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: riskBackground(analysis.level),
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '[위험도 ${analysis.level.label} / ${analysis.score}점]',
            style: TextStyle(
              color: color,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            analysis.type.label,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: analysis.score / 100,
              minHeight: 8,
              color: color,
              backgroundColor: Colors.white,
            ),
          ),

          // 발견된 위험 요소
          _Section(
            title: '분석 결과',
            children: [
              if (analysis.factors.isEmpty)
                const Text('발견된 위험 요소가 없어요.')
              else
                for (final factor in analysis.factors)
                  _FactorRow(factor: factor, color: color),
              if (pointSum > 100)
                const Padding(
                  padding: EdgeInsets.only(top: 4),
                  child: Text(
                    '※ 점수 합계가 100점을 넘어 100점으로 표시했어요.',
                    style: TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ),
            ],
          ),

          if (analysis.safeSignals.isNotEmpty)
            _Section(
              title: '안심 신호',
              children: [
                for (final signal in analysis.safeSignals)
                  _Bullet(text: signal),
              ],
            ),

          _Section(title: '분석 요약', children: [Text(analysis.summary)]),

          // AI 분석: 연결되지 않았다면 솔직하게 표시
          _Section(
            title: 'AI 문맥 분석',
            children: [
              Text(
                analysis.aiSummary ??
                    'AI 분석은 아직 연결되지 않았어요. 지금은 규칙 기반 분석 결과만 보여드려요.',
                style: TextStyle(
                  color: analysis.aiSummary == null ? Colors.black54 : null,
                ),
              ),
            ],
          ),

          _Section(
            title: '주의사항',
            children: [for (final tip in analysis.advice) _Bullet(text: tip)],
          ),

          const SizedBox(height: 8),
          Text(
            '분석 방식: ${analysis.analyzedBy}',
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

/// 제목이 있는 묶음
class _Section extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _Section({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }
}

/// 위험 요소 한 줄 (제목, 설명, 더해진 점수)
class _FactorRow extends StatelessWidget {
  final RiskFactor factor;
  final Color color;

  const _FactorRow({required this.factor, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  factor.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                Text(
                  factor.detail,
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '+${factor.points}점',
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

/// 점(•)으로 시작하는 한 줄
class _Bullet extends StatelessWidget {
  final String text;

  const _Bullet({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('• '),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

/// "이 분석 결과가 맞나요?" 피드백
class _FeedbackSection extends StatelessWidget {
  final MessageItem message;

  const _FeedbackSection({required this.message});

  @override
  Widget build(BuildContext context) {
    if (message.analysis == null) return const SizedBox.shrink();

    final repository = MessageRepository.instance;
    final feedback = message.analysisFeedback;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '이 분석 결과가 맞나요?',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('맞아요'),
              selected: feedback == AnalysisFeedback.correct,
              onSelected: (_) {
                if (feedback != AnalysisFeedback.correct) {
                  repository.sendAnalysisFeedback(message.id, correct: true);
                }
              },
            ),
            ChoiceChip(
              label: const Text('틀렸어요'),
              selected: feedback == AnalysisFeedback.wrong,
              onSelected: (_) {
                if (feedback != AnalysisFeedback.wrong) {
                  repository.sendAnalysisFeedback(message.id, correct: false);
                }
              },
            ),
          ],
        ),
        if (feedback != AnalysisFeedback.none)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              '의견을 기록했어요. 아직 AI 학습에는 사용되지 않아요. (기록은 앱을 끄면 사라져요)',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ),
      ],
    );
  }
}

/// 하단 버튼: 스팸함이면 "정상 메시지로 복구", 메시지함이면 "스팸으로 신고"
class _ActionButton extends StatelessWidget {
  final MessageItem message;

  const _ActionButton({required this.message});

  @override
  Widget build(BuildContext context) {
    final repository = MessageRepository.instance;

    if (message.folder == MessageFolder.spam) {
      return SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          icon: const Icon(Icons.restore),
          label: const Text('정상 메시지로 복구'),
          onPressed: () {
            repository.restoreToInbox(message.id);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('정상 메시지로 복구했어요. 메시지함으로 이동했어요.')),
            );
          },
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        icon: const Icon(Icons.report_gmailerrorred),
        label: const Text('스팸으로 신고'),
        onPressed: () {
          repository.reportAsSpam(message.id);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('스팸으로 신고했어요. 스팸함으로 이동했어요.')),
          );
        },
      ),
    );
  }
}
