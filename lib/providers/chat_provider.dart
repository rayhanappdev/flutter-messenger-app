import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/call_record.dart';
import '../models/conversation.dart';
import '../models/message.dart';
import '../models/story.dart';
import '../models/user_profile.dart';
import '../services/chat_repository.dart';
import '../services/reply_engine.dart';

/// Central chat state: conversations, stories, calls, typing indicators
/// and the simulated-reply flow for demo mode.
class ChatProvider extends ChangeNotifier {
  ChatProvider(this._repository, {ReplyEngine? replyEngine})
      : _replyEngine = replyEngine ?? ReplyEngine();

  final ChatRepository _repository;
  final ReplyEngine _replyEngine;

  bool _loading = true;
  List<Conversation> _conversations = [];
  List<UserProfile> _contacts = [];
  List<Story> _stories = [];
  List<CallRecord> _calls = [];
  final Set<String> _typingIn = {};
  final Map<String, Timer> _replyTimers = {};
  int _idCounter = 0;

  bool get loading => _loading;
  List<UserProfile> get contacts => _contacts;
  List<Story> get stories => _stories;
  List<CallRecord> get calls => _calls;

  /// Pinned first, then most recent activity; archived hidden.
  List<Conversation> get visibleConversations {
    final list = _conversations.where((c) => !c.isArchived).toList();
    list.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      final at = a.lastActivity ?? DateTime(2000);
      final bt = b.lastActivity ?? DateTime(2000);
      return bt.compareTo(at);
    });
    return list;
  }

  List<Conversation> get archivedConversations =>
      _conversations.where((c) => c.isArchived).toList();

  int get totalUnread =>
      _conversations.fold(0, (sum, c) => sum + (c.isMuted ? 0 : c.unreadCount));

  bool isTyping(String conversationId) => _typingIn.contains(conversationId);

  Conversation? conversationById(String id) {
    for (final c in _conversations) {
      if (c.id == id) return c;
    }
    return null;
  }

  Future<void> load() async {
    _conversations = await _repository.loadConversations();
    _contacts = await _repository.loadContacts();
    _stories = await _repository.loadStories();
    _calls = await _repository.loadCalls();
    _loading = false;
    notifyListeners();
  }

  String _nextId() =>
      '${DateTime.now().microsecondsSinceEpoch}-${_idCounter++}';

  void _persist() => _repository.saveConversations(_conversations);

  /// Open (or create) the conversation for a contact and return its id.
  String openConversation(UserProfile contact) {
    final existing = conversationById(contact.id);
    if (existing != null) return existing.id;
    _conversations.add(Conversation(
      id: contact.id,
      contact: contact,
      messages: [],
    ));
    notifyListeners();
    _persist();
    return contact.id;
  }

  void markRead(String conversationId) {
    final conv = conversationById(conversationId);
    if (conv == null || conv.unreadCount == 0) return;
    conv.unreadCount = 0;
    notifyListeners();
    _persist();
  }

  void setDraft(String conversationId, String draft) {
    final conv = conversationById(conversationId);
    if (conv == null) return;
    conv.draft = draft;
    notifyListeners();
  }

  /// Send a message, walk it through sent → delivered → read ticks,
  /// then (demo mode) show typing and deliver a simulated reply.
  void sendMessage(
    String conversationId,
    String text, {
    String? replyToText,
    bool simulateReply = true,
  }) {
    final conv = conversationById(conversationId);
    final trimmed = text.trim();
    if (conv == null || trimmed.isEmpty) return;

    final message = Message(
      id: _nextId(),
      conversationId: conversationId,
      senderId: 'me',
      text: trimmed,
      sentAt: DateTime.now(),
      status: MessageStatus.sending,
      replyToText: replyToText,
    );
    conv.messages.add(message);
    conv.draft = '';
    notifyListeners();
    _persist();

    _advanceStatus(conv, message.id, MessageStatus.sent,
        const Duration(milliseconds: 350));
    _advanceStatus(conv, message.id, MessageStatus.delivered,
        const Duration(milliseconds: 900));
    _advanceStatus(conv, message.id, MessageStatus.read,
        const Duration(milliseconds: 1600));

    if (simulateReply && !conv.contact.isGroup) {
      _scheduleReply(conv, trimmed);
    } else if (simulateReply && conv.contact.isGroup) {
      _scheduleReply(conv, trimmed, group: true);
    }
  }

  void _advanceStatus(
      Conversation conv, String messageId, MessageStatus status, Duration d) {
    Timer(d, () {
      final i = conv.messages.indexWhere((m) => m.id == messageId);
      if (i < 0) return;
      if (conv.messages[i].status.index < status.index) {
        conv.messages[i] = conv.messages[i].copyWith(status: status);
        notifyListeners();
      }
    });
  }

  void _scheduleReply(Conversation conv, String userText,
      {bool group = false}) {
    _replyTimers[conv.id]?.cancel();
    _replyTimers[conv.id] = Timer(const Duration(milliseconds: 1100), () {
      _typingIn.add(conv.id);
      notifyListeners();
      final reply = _replyEngine.replyTo(userText);
      Timer(_replyEngine.typingDelay(reply), () {
        _typingIn.remove(conv.id);
        conv.messages.add(Message(
          id: _nextId(),
          conversationId: conv.id,
          senderId: group ? 'ariful' : conv.contact.id,
          text: reply,
          sentAt: DateTime.now(),
          status: MessageStatus.read,
        ));
        notifyListeners();
        _persist();
      });
    });
  }

  void toggleReaction(String conversationId, String messageId, String emoji) {
    final conv = conversationById(conversationId);
    if (conv == null) return;
    final i = conv.messages.indexWhere((m) => m.id == messageId);
    if (i < 0) return;
    final current = conv.messages[i];
    conv.messages[i] = current.reaction == emoji
        ? current.copyWith(clearReaction: true)
        : current.copyWith(reaction: emoji);
    notifyListeners();
    _persist();
  }

  void toggleStar(String conversationId, String messageId) {
    final conv = conversationById(conversationId);
    if (conv == null) return;
    final i = conv.messages.indexWhere((m) => m.id == messageId);
    if (i < 0) return;
    conv.messages[i] =
        conv.messages[i].copyWith(isStarred: !conv.messages[i].isStarred);
    notifyListeners();
    _persist();
  }

  void deleteMessage(String conversationId, String messageId) {
    final conv = conversationById(conversationId);
    if (conv == null) return;
    conv.messages.removeWhere((m) => m.id == messageId);
    notifyListeners();
    _persist();
  }

  void togglePin(String conversationId) =>
      _mutate(conversationId, (c) => c.isPinned = !c.isPinned);
  void toggleMute(String conversationId) =>
      _mutate(conversationId, (c) => c.isMuted = !c.isMuted);
  void toggleArchive(String conversationId) =>
      _mutate(conversationId, (c) => c.isArchived = !c.isArchived);

  void _mutate(String id, void Function(Conversation) change) {
    final conv = conversationById(id);
    if (conv == null) return;
    change(conv);
    notifyListeners();
    _persist();
  }

  void markStorySeen(String storyId) {
    _stories = [
      for (final s in _stories) s.id == storyId ? s.copyWith(isSeen: true) : s,
    ];
    notifyListeners();
  }

  void addStory(String text) {
    _stories = [
      Story(
        id: _nextId(),
        authorId: 'me',
        authorName: 'You',
        text: text,
        postedAt: DateTime.now(),
        isSeen: true,
      ),
      ..._stories,
    ];
    notifyListeners();
  }

  /// Search conversations by contact name or message text.
  List<Conversation> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return visibleConversations;
    return visibleConversations.where((c) {
      if (c.contact.name.toLowerCase().contains(q)) return true;
      return c.messages.any((m) => m.text.toLowerCase().contains(q));
    }).toList();
  }

  @override
  void dispose() {
    for (final t in _replyTimers.values) {
      t.cancel();
    }
    super.dispose();
  }
}
