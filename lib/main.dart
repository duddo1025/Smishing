import 'package:flutter/material.dart';

import 'models/message_item.dart';
import 'models/risk_analysis.dart';
import 'screens/message_detail_screen.dart';
import 'services/message_repository.dart';
import 'utils/time_format.dart';
import 'widgets/risk_badge.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 앱을 켜기 전에 문자를 분석하고 스팸함 분류까지 끝내 둡니다.
  await MessageRepository.instance.load();
  runApp(const SafeMessageApp());
}

class SafeMessageApp extends StatelessWidget {
  const SafeMessageApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '메시지',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3978E8)),
        scaffoldBackgroundColor: Colors.white,
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  final List<Widget> pages = const [MessagePage(), SpamPage(), SettingsPage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: '메시지',
          ),
          NavigationDestination(
            icon: Icon(Icons.shield_outlined),
            selectedIcon: Icon(Icons.shield),
            label: '스팸함',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: '설정',
          ),
        ],
      ),
    );
  }
}

// 메시지 목록 화면
class MessagePage extends StatelessWidget {
  const MessagePage({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = MessageRepository.instance;

    // 보관소의 데이터가 바뀌면(복구, 신고 등) 이 화면도 자동으로 다시 그려집니다.
    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        final messages = repository.inboxMessages;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.white,
            title: const Text(
              '메시지',
              style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
            ),
            actions: [
              IconButton(onPressed: () {}, icon: const Icon(Icons.search)),
              IconButton(onPressed: () {}, icon: const Icon(Icons.more_vert)),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () {},
            backgroundColor: const Color(0xFF3978E8),
            foregroundColor: Colors.white,
            child: const Icon(Icons.edit),
          ),
          body: Column(
            children: [
              // AI 요약 배너 (기존 그대로)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F5FF),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.auto_awesome,
                        color: Color(0xFF3978E8),
                        size: 26,
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'AI 대화 요약',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: Color(0xFF245BB5),
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              '읽지 않은 대화와 중요한 내용을 확인해 보세요.',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right, color: Color(0xFF3978E8)),
                    ],
                  ),
                ),
              ),

              const Divider(height: 1),

              // 대화 목록
              Expanded(
                child: ListView.separated(
                  itemCount: messages.length,
                  separatorBuilder: (context, index) =>
                      const Divider(height: 1, indent: 76, endIndent: 16),
                  itemBuilder: (context, index) {
                    return _MessageTile(message: messages[index]);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// 스팸함 화면
class SpamPage extends StatelessWidget {
  const SpamPage({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = MessageRepository.instance;

    return ListenableBuilder(
      listenable: repository,
      builder: (context, _) {
        final spamMessages = repository.spamMessages;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              '스팸함',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          body: spamMessages.isEmpty
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.shield_outlined, size: 65, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        '의심스러운 문자를 모아두는 공간이에요.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.fromLTRB(16, 4, 16, 12),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          '위험도 ${RiskLevel.highMinScore}점 이상 문자가 자동으로 모여요. '
                          '정상 문자는 오른쪽 복구 버튼으로 되돌릴 수 있어요.',
                          style: TextStyle(fontSize: 12, color: Colors.black54),
                        ),
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: ListView.separated(
                        itemCount: spamMessages.length,
                        separatorBuilder: (context, index) =>
                            const Divider(height: 1, indent: 76, endIndent: 16),
                        itemBuilder: (context, index) {
                          return _MessageTile(message: spamMessages[index]);
                        },
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}

// 설정 화면
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('설정', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: ListView(
        children: const [
          ListTile(
            leading: Icon(Icons.security),
            title: Text('스팸 문자 자동 분류'),
            trailing: Icon(Icons.chevron_right),
          ),
          ListTile(
            leading: Icon(Icons.auto_awesome),
            title: Text('AI 분석 설정'),
            trailing: Icon(Icons.chevron_right),
          ),
          ListTile(
            leading: Icon(Icons.notifications_outlined),
            title: Text('알림 설정'),
            trailing: Icon(Icons.chevron_right),
          ),
          ListTile(
            leading: Icon(Icons.privacy_tip_outlined),
            title: Text('개인정보 및 보안'),
            trailing: Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}

/// 메시지함과 스팸함이 함께 쓰는 문자 한 줄
/// - 메시지함: 주의/위험 라벨만 표시 (기존 디자인 유지)
/// - 스팸함: 빨간 경고 아이콘 + 점수 라벨 + 오른쪽 "복구" 버튼
class _MessageTile extends StatelessWidget {
  final MessageItem message;

  const _MessageTile({required this.message});

  @override
  Widget build(BuildContext context) {
    final inSpamBox = message.folder == MessageFolder.spam;
    final analysis = message.analysis;

    // 사용자가 "정상"으로 복구한 문자에는 라벨을 붙이지 않습니다.
    Widget? badge;
    if (analysis != null) {
      if (inSpamBox) {
        badge = RiskBadge(level: analysis.level, score: analysis.score);
      } else if (message.userVerdict != UserVerdict.safe &&
          analysis.level != RiskLevel.low) {
        badge = RiskBadge(level: analysis.level);
      }
    }
    // 사용자가 직접 신고한 문자는 점수가 낮아도 스팸함에서 구분되도록 표시
    if (inSpamBox && message.userVerdict == UserVerdict.spam) {
      badge = const _ReportedBadge();
    }

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      tileColor: inSpamBox ? riskBackground(RiskLevel.high) : null,
      leading: CircleAvatar(
        radius: 25,
        backgroundColor: inSpamBox ? const Color(0xFFFEE2E2) : message.color,
        child: Icon(
          inSpamBox ? Icons.warning_amber_rounded : message.icon,
          color: inSpamBox ? riskColor(RiskLevel.high) : Colors.black54,
        ),
      ),
      title: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    message.sender,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
                if (badge != null) ...[const SizedBox(width: 8), badge],
              ],
            ),
          ),
          Text(
            formatListTime(message.receivedAt),
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 6),
        child: Row(
          children: [
            Expanded(
              child: Text(
                message.content,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.black54, fontSize: 13),
              ),
            ),
            if (message.unreadCount > 0)
              CircleAvatar(
                radius: 10,
                backgroundColor: const Color(0xFF3978E8),
                child: Text(
                  '${message.unreadCount}',
                  style: const TextStyle(color: Colors.white, fontSize: 10),
                ),
              ),
          ],
        ),
      ),
      // 스팸함에서만 바로 복구 버튼을 보여줍니다.
      trailing: inSpamBox
          ? IconButton(
              tooltip: '정상 메시지로 복구',
              icon: const Icon(Icons.restore),
              onPressed: () {
                MessageRepository.instance.restoreToInbox(message.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${message.sender} 문자를 메시지함으로 복구했어요.'),
                  ),
                );
              },
            )
          : null,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MessageDetailScreen(messageId: message.id),
          ),
        );
      },
    );
  }
}

/// 사용자가 직접 신고한 문자에 붙는 라벨
class _ReportedBadge extends StatelessWidget {
  const _ReportedBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.grey.shade700,
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Text(
        '신고함',
        style: TextStyle(color: Colors.white, fontSize: 11),
      ),
    );
  }
}
