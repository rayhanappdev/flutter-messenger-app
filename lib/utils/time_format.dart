import 'package:intl/intl.dart';

/// Human-friendly timestamps for chat lists, bubbles and presence.
abstract final class TimeFormat {
  static final _time = DateFormat('h:mm a');
  static final _dayMonth = DateFormat('d MMM');
  static final _fullDate = DateFormat('d MMM yyyy');

  static String bubble(DateTime t) => _time.format(t);

  /// Chat-list stamp: time today, "Yesterday", weekday this week, else date.
  static String chatList(DateTime t, {DateTime? now}) {
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    final day = DateTime(t.year, t.month, t.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return _time.format(t);
    if (diff == 1) return 'Yesterday';
    if (diff < 7) return DateFormat('EEEE').format(t);
    if (t.year == ref.year) return _dayMonth.format(t);
    return _fullDate.format(t);
  }

  /// Date-divider label inside a conversation.
  static String dayDivider(DateTime t, {DateTime? now}) {
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    final day = DateTime(t.year, t.month, t.day);
    final diff = today.difference(day).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return DateFormat('EEEE, d MMMM yyyy').format(t);
  }

  /// "online" / "last seen today at 4:32 PM" presence line.
  static String presence({required bool isOnline, DateTime? lastSeen}) {
    if (isOnline) return 'online';
    if (lastSeen == null) return 'offline';
    final label = chatList(lastSeen).toLowerCase();
    return label.contains(':')
        ? 'last seen today at $label'
        : 'last seen $label';
  }

  /// "2h ago" style relative time for stories.
  static String ago(DateTime t, {DateTime? now}) {
    final diff = (now ?? DateTime.now()).difference(t);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  static bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
