import 'package:flutter/material.dart';

import '../data/dummy_messages.dart';
import '../models/message_item.dart';
import '../utils/time_format.dart';
import 'message_detail_screen.dart';

class MessageListScreen extends StatelessWidget {
  const MessageListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final messages = getDummyMessages();

    return Scaffold(
      appBar: AppBar(title: const Text('문자함')),
      body: ListView.separated(
        itemCount: messages.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final message = messages[index];
          return _MessageTile(
            message: message,
            onTap: () {
              // 문자를 누르면 상세 화면으로 이동
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MessageDetailScreen(messageId: message.id),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// 목록의 문자 한 줄
class _MessageTile extends StatelessWidget {
  final MessageItem message;
  final VoidCallback onTap;

  const _MessageTile({required this.message, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isSpam = message.isSpam;

    return ListTile(
      onTap: onTap,
      // 스팸 의심 문자는 배경을 연한 빨강으로 구분
      tileColor: isSpam ? Colors.red.shade50 : null,
      leading: CircleAvatar(
        backgroundColor: isSpam ? Colors.red.shade100 : Colors.blue.shade100,
        child: Icon(
          isSpam ? Icons.warning_amber_rounded : Icons.person,
          color: isSpam ? Colors.red : Colors.blue,
        ),
      ),
      title: Row(
        children: [
          // 발신자 이름
          Flexible(
            child: Text(
              message.sender,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          if (isSpam) ...[const SizedBox(width: 8), const _SpamBadge()],
        ],
      ),
      // 문자 내용 미리보기 (한 줄만)
      subtitle: Text(
        message.content,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      // 수신 시간
      trailing: Text(
        formatListTime(message.receivedAt),
        style: const TextStyle(fontSize: 12, color: Colors.grey),
      ),
    );
  }
}

/// "스팸 의심" 작은 라벨
class _SpamBadge extends StatelessWidget {
  const _SpamBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.red,
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Text(
        '스팸 의심',
        style: TextStyle(color: Colors.white, fontSize: 11),
      ),
    );
  }
}
