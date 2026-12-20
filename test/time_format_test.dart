import 'package:flutter_messenger_app/utils/time_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 12, 20, 15, 0); // Sunday afternoon

  group('TimeFormat.chatList', () {
    test('today shows the time', () {
      expect(
        TimeFormat.chatList(DateTime(2026, 12, 20, 9, 5), now: now),
        '9:05 AM',
      );
    });

    test('yesterday is labelled', () {
      expect(
        TimeFormat.chatList(DateTime(2026, 12, 19, 22, 0), now: now),
        'Yesterday',
      );
    });

    test('earlier this week shows the weekday', () {
      expect(
        TimeFormat.chatList(DateTime(2026, 12, 17, 10, 0), now: now),
        'Thursday',
      );
    });

    test('older dates show day and month', () {
      expect(
        TimeFormat.chatList(DateTime(2026, 11, 3, 10, 0), now: now),
        '3 Nov',
      );
    });
  });

  group('TimeFormat.dayDivider', () {
    test('today and yesterday', () {
      expect(TimeFormat.dayDivider(now, now: now), 'Today');
      expect(
        TimeFormat.dayDivider(DateTime(2026, 12, 19), now: now),
        'Yesterday',
      );
    });
  });

  group('TimeFormat.presence', () {
    test('online wins', () {
      expect(TimeFormat.presence(isOnline: true), 'online');
    });

    test('offline without last seen', () {
      expect(TimeFormat.presence(isOnline: false), 'offline');
    });
  });

  group('TimeFormat.ago', () {
    test('minutes and hours', () {
      expect(
        TimeFormat.ago(now.subtract(const Duration(minutes: 5)), now: now),
        '5m ago',
      );
      expect(
        TimeFormat.ago(now.subtract(const Duration(hours: 3)), now: now),
        '3h ago',
      );
      expect(TimeFormat.ago(now, now: now), 'just now');
    });
  });
}
