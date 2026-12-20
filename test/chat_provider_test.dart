import 'package:flutter_messenger_app/models/call_record.dart';
import 'package:flutter_messenger_app/models/conversation.dart';
import 'package:flutter_messenger_app/models/story.dart';
import 'package:flutter_messenger_app/models/user_profile.dart';
import 'package:flutter_messenger_app/providers/chat_provider.dart';
import 'package:flutter_messenger_app/services/chat_repository.dart';
import 'package:flutter_messenger_app/services/seed_data.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeRepository implements ChatRepository {
  int saves = 0;

  @override
  Future<List<Conversation>> loadConversations() async =>
      SeedData.conversations();

  @override
  Future<List<UserProfile>> loadContacts() async => SeedData.contacts();

  @override
  Future<List<Story>> loadStories() async => SeedData.stories();

  @override
  Future<List<CallRecord>> loadCalls() async => SeedData.calls();

  @override
  Future<void> saveConversations(List<Conversation> conversations) async {
    saves++;
  }
}

void main() {
  late _FakeRepository repo;
  late ChatProvider provider;

  setUp(() async {
    repo = _FakeRepository();
    provider = ChatProvider(repo);
    await provider.load();
  });

  tearDown(() => provider.dispose());

  test('loads seed conversations, pinned first', () {
    expect(provider.loading, isFalse);
    expect(provider.visibleConversations, isNotEmpty);
    expect(provider.visibleConversations.first.isPinned, isTrue);
  });

  test('total unread ignores muted chats', () {
    final expected = provider.visibleConversations
        .where((c) => !c.isMuted)
        .fold<int>(0, (sum, c) => sum + c.unreadCount);
    expect(provider.totalUnread, expected);
    expect(provider.totalUnread, greaterThan(0));
  });

  test('sendMessage appends and persists without simulated reply', () {
    final conv = provider.visibleConversations.first;
    final before = conv.messages.length;
    provider.sendMessage(conv.id, '  টেস্ট মেসেজ  ', simulateReply: false);
    expect(conv.messages.length, before + 1);
    expect(conv.messages.last.text, 'টেস্ট মেসেজ');
    expect(conv.messages.last.isMine, isTrue);
    expect(repo.saves, greaterThan(0));
  });

  test('empty messages are ignored', () {
    final conv = provider.visibleConversations.first;
    final before = conv.messages.length;
    provider.sendMessage(conv.id, '   ', simulateReply: false);
    expect(conv.messages.length, before);
  });

  test('markRead clears unread', () {
    final conv =
        provider.visibleConversations.firstWhere((c) => c.hasUnread);
    provider.markRead(conv.id);
    expect(conv.unreadCount, 0);
  });

  test('search matches contact name and message text', () {
    expect(provider.search('Ariful'), isNotEmpty);
    expect(provider.search('আড্ডা'), isNotEmpty);
    expect(provider.search('zzz-no-match'), isEmpty);
  });

  test('archive hides from visible list', () {
    final conv = provider.visibleConversations.last;
    provider.toggleArchive(conv.id);
    expect(provider.visibleConversations.contains(conv), isFalse);
    expect(provider.archivedConversations.contains(conv), isTrue);
  });

  test('reaction toggles on and off', () {
    final conv = provider.visibleConversations.first;
    final message = conv.messages.first;
    provider.toggleReaction(conv.id, message.id, '😂');
    expect(conv.messages.first.reaction, '😂');
    provider.toggleReaction(conv.id, message.id, '😂');
    expect(conv.messages.first.reaction, isNull);
  });
}
