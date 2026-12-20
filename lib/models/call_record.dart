enum CallType { voice, video }

enum CallDirection { incoming, outgoing, missed }

/// One entry in the calls tab.
class CallRecord {
  const CallRecord({
    required this.id,
    required this.contactId,
    required this.contactName,
    required this.type,
    required this.direction,
    required this.startedAt,
    this.duration = Duration.zero,
  });

  final String id;
  final String contactId;
  final String contactName;
  final CallType type;
  final CallDirection direction;
  final DateTime startedAt;
  final Duration duration;

  bool get isMissed => direction == CallDirection.missed;

  String get durationLabel {
    if (isMissed) return 'Missed';
    final m = duration.inMinutes;
    final s = duration.inSeconds % 60;
    return m == 0 ? '${s}s' : '${m}m ${s.toString().padLeft(2, '0')}s';
  }
}
