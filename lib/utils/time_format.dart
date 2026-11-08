/// 목록용: 오늘이면 "오후 3:20", 어제면 "어제", 그 외 "11월 7일"
String formatListTime(DateTime time) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final day = DateTime(time.year, time.month, time.day);
  final diffDays = today.difference(day).inDays;

  if (diffDays == 0) return _formatClock(time);
  if (diffDays == 1) return '어제';
  return '${time.month}월 ${time.day}일';
}

/// 상세 화면용: "2026년 11월 9일 오후 3:20"
String formatFullTime(DateTime time) {
  return '${time.year}년 ${time.month}월 ${time.day}일 ${_formatClock(time)}';
}

String _formatClock(DateTime time) {
  final period = time.hour < 12 ? '오전' : '오후';
  final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
  final minute = time.minute.toString().padLeft(2, '0');
  return '$period $hour:$minute';
}
