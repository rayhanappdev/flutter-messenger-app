import 'dart:math';

import 'package:flutter_messenger_app/services/reply_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final engine = ReplyEngine(random: Random(7));

  test('greeting gets a greeting back', () {
    final reply = engine.replyTo('আসসালামু আলাইকুম');
    expect(reply, isNotEmpty);
    expect(
      ['ওয়ালাইকুম', 'হ্যালো', 'আরে'].any(reply.contains),
      isTrue,
      reason: 'unexpected greeting reply: $reply',
    );
  });

  test('thanks gets a welcome', () {
    final reply = engine.replyTo('অনেক ধন্যবাদ!');
    expect(
      ['কোনো ব্যাপার না', 'স্বাগতম', 'বন্ধু'].any(reply.contains),
      isTrue,
      reason: 'unexpected thanks reply: $reply',
    );
  });

  test('every message gets some reply', () {
    for (final text in ['hello', 'কী করছো?', 'কালকে আড্ডা হবে', 'xyz']) {
      expect(engine.replyTo(text), isNotEmpty);
    }
  });

  test('typing delay grows with reply length', () {
    expect(
      engine.typingDelay('a' * 100),
      greaterThan(engine.typingDelay('hi')),
    );
  });
}
