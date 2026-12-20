import 'message.dart';
import 'user_profile.dart';

/// A chat thread with one contact (or group) and its messages.
class Conversation {
  Conversation({
    required this.id,
    required this.contact,
    required this.messages,
    this.unreadCount = 0,
    this.isPinned = false,
    this.isMuted = false,
    this.isArchived = false,
    this.draft = '',
  });

  final String id;
  final UserProfile contact;
  final List<Message> messages;
  int unreadCount;
  bool isPinned;
  bool isMuted;
  bool isArchived;
  String draft;

  Message? get lastMessage => messages.isEmpty ? null : messages.last;
  DateTime? get lastActivity => lastMessage?.sentAt;
  bool get hasUnread => unreadCount > 0;

  /// Preview line for the chat list, e.g. "You: ঠিক আছে" / "Typing…".
  String preview({required bool isTyping}) {
    if (isTyping) return 'typing…';
    if (draft.isNotEmpty) return 'Draft: $draft';
    final last = lastMessage;
    if (last == null) return 'Say hello 👋';
    return last.isMine ? 'You: ${last.text}' : last.text;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'contact': contact.toJson(),
        'messages': messages.map((m) => m.toJson()).toList(),
        'unreadCount': unreadCount,
        'isPinned': isPinned,
        'isMuted': isMuted,
        'isArchived': isArchived,
        'draft': draft,
      };

  factory Conversation.fromJson(Map<String, dynamic> json) => Conversation(
        id: json['id'] as String,
        contact:
            UserProfile.fromJson(json['contact'] as Map<String, dynamic>),
        messages: (json['messages'] as List<dynamic>)
            .map((m) => Message.fromJson(m as Map<String, dynamic>))
            .toList(),
        unreadCount: json['unreadCount'] as int? ?? 0,
        isPinned: json['isPinned'] as bool? ?? false,
        isMuted: json['isMuted'] as bool? ?? false,
        isArchived: json['isArchived'] as bool? ?? false,
        draft: json['draft'] as String? ?? '',
      );
}
