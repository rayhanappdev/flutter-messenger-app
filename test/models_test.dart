import 'package:flutter_messenger_app/models/conversation.dart';
import 'package:flutter_messenger_app/models/message.dart';
import 'package:flutter_messenger_app/models/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UserProfile', () {
    test('initials from first and last name', () {
      expect(const UserProfile(id: 'a', name: 'Ariful Islam').initials, 'AI');
      expect(const UserProfile(id: 'b', name: 'Mim').initials, 'M');
      expect(const UserProfile(id: 'c', name: '  ').initials, '?');
    });

    test('json round trip keeps fields', () {
      final user = UserProfile(
        id: 'nusrat',
        name: 'Nusrat Jahan',
        about: 'Tea lover',
        phone: '+880 1812-987654',
        isOnline: true,
        lastSeen: DateTime(2026, 12, 20, 9, 30),
      );
      final restored = UserProfile.fromJson(user.toJson());
      expect(restored.name, user.name);
      expect(restored.phone, user.phone);
      expect(restored.isOnline, isTrue);
      expect(restored.lastSeen, user.lastSeen);
    });
  });

  group('Message', () {
    test('isMine only for the signed-in user', () {
      final mine = Message(
        id: '1',
        conversationId: 'c',
        senderId: 'me',
        text: 'hi',
        sentAt: DateTime(2026),
      );
      final theirs = Message(
        id: '2',
        conversationId: 'c',
        senderId: 'ariful',
        text: 'hello',
        sentAt: DateTime(2026),
      );
      expect(mine.isMine, isTrue);
      expect(theirs.isMine, isFalse);
    });

    test('reaction can be set and cleared via copyWith', () {
      final m = Message(
        id: '1',
        conversationId: 'c',
        senderId: 'me',
        text: 'hi',
        sentAt: DateTime(2026),
      );
      final reacted = m.copyWith(reaction: '❤️');
      expect(reacted.reaction, '❤️');
      expect(reacted.copyWith(clearReaction: true).reaction, isNull);
    });

    test('json round trip keeps status and reply quote', () {
      final m = Message(
        id: '1',
        conversationId: 'c',
        senderId: 'me',
        text: 'ঠিক আছে',
        sentAt: DateTime(2026, 12, 20, 10),
        status: MessageStatus.read,
        replyToText: 'আসবে তো?',
        isStarred: true,
      );
      final restored = Message.fromJson(m.toJson());
      expect(restored.status, MessageStatus.read);
      expect(restored.replyToText, 'আসবে তো?');
      expect(restored.isStarred, isTrue);
    });
  });

  group('Conversation preview', () {
    Conversation build({String draft = ''}) => Conversation(
          id: 'ariful',
          contact: const UserProfile(id: 'ariful', name: 'Ariful Islam'),
          messages: [
            Message(
              id: '1',
              conversationId: 'ariful',
              senderId: 'me',
              text: 'আসছি',
              sentAt: DateTime(2026, 12, 20),
            ),
          ],
          draft: draft,
        );

    test('prefixes own last message with You:', () {
      expect(build().preview(isTyping: false), 'You: আসছি');
    });

    test('typing wins over everything', () {
      expect(build(draft: 'x').preview(isTyping: true), 'typing…');
    });

    test('draft is shown when not typing', () {
      expect(build(draft: 'hello').preview(isTyping: false), 'Draft: hello');
    });

    test('json round trip keeps flags and messages', () {
      final conv = build()..isPinned = true;
      final restored = Conversation.fromJson(conv.toJson());
      expect(restored.isPinned, isTrue);
      expect(restored.messages.single.text, 'আসছি');
      expect(restored.contact.name, 'Ariful Islam');
    });
  });
}
