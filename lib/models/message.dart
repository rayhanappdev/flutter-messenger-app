/// Delivery state of an outgoing message (the ticks in the bubble).
enum MessageStatus { sending, sent, delivered, read }

/// One chat message.
class Message {
  const Message({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.text,
    required this.sentAt,
    this.status = MessageStatus.sent,
    this.reaction,
    this.replyToText,
    this.isStarred = false,
  });

  final String id;
  final String conversationId;

  /// `'me'` for the signed-in user, otherwise the contact's id.
  final String senderId;
  final String text;
  final DateTime sentAt;
  final MessageStatus status;

  /// Emoji reaction, e.g. '❤️'. Null when nobody reacted.
  final String? reaction;

  /// Quoted text when this message replies to an earlier one.
  final String? replyToText;
  final bool isStarred;

  bool get isMine => senderId == 'me';

  Message copyWith({
    MessageStatus? status,
    String? reaction,
    bool clearReaction = false,
    bool? isStarred,
  }) {
    return Message(
      id: id,
      conversationId: conversationId,
      senderId: senderId,
      text: text,
      sentAt: sentAt,
      status: status ?? this.status,
      reaction: clearReaction ? null : (reaction ?? this.reaction),
      replyToText: replyToText,
      isStarred: isStarred ?? this.isStarred,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'conversationId': conversationId,
        'senderId': senderId,
        'text': text,
        'sentAt': sentAt.toIso8601String(),
        'status': status.name,
        'reaction': reaction,
        'replyToText': replyToText,
        'isStarred': isStarred,
      };

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        id: json['id'] as String,
        conversationId: json['conversationId'] as String,
        senderId: json['senderId'] as String,
        text: json['text'] as String,
        sentAt: DateTime.parse(json['sentAt'] as String),
        status: MessageStatus.values.firstWhere(
          (s) => s.name == json['status'],
          orElse: () => MessageStatus.sent,
        ),
        reaction: json['reaction'] as String?,
        replyToText: json['replyToText'] as String?,
        isStarred: json['isStarred'] as bool? ?? false,
      );
}
