import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/message.dart';
import '../providers/chat_provider.dart';
import '../utils/time_format.dart';
import '../widgets/avatar.dart';
import '../widgets/chat_input_bar.dart';
import '../widgets/message_bubble.dart';
import '../widgets/typing_indicator.dart';
import 'contact_info_screen.dart';

/// One conversation: presence header, grouped bubbles with day
/// dividers, typing indicator, reactions/reply/star on long-press.
class ConversationScreen extends StatefulWidget {
  const ConversationScreen({super.key, required this.conversationId});

  final String conversationId;

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final _scrollController = ScrollController();
  String? _replyToText;
  int _lastMessageCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatProvider>().markRead(widget.conversationId);
      _scrollToBottom(jump: true);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom({bool jump = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      final target = _scrollController.position.maxScrollExtent;
      if (jump) {
        _scrollController.jumpTo(target);
      } else {
        _scrollController.animateTo(
          target,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatProvider>();
    final conv = chat.conversationById(widget.conversationId);
    final scheme = Theme.of(context).colorScheme;

    if (conv == null) {
      return const Scaffold(
        body: Center(child: Text('Conversation not found')),
      );
    }

    final typing = chat.isTyping(conv.id);
    if (conv.messages.length != _lastMessageCount || typing) {
      _lastMessageCount = conv.messages.length;
      _scrollToBottom();
    }

    final presence = typing
        ? 'typing…'
        : conv.contact.isGroup
            ? '${conv.contact.memberCount} members'
            : TimeFormat.presence(
                isOnline: conv.contact.isOnline,
                lastSeen: conv.contact.lastSeen,
              );

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: InkWell(
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ContactInfoScreen(conversationId: conv.id),
            ),
          ),
          child: Row(
            children: [
              Avatar(contact: conv.contact, radius: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      conv.contact.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 16.5, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      presence,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: typing || conv.contact.isOnline
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.call_rounded),
            tooltip: 'Voice call',
            onPressed: () => _callNotice(context, video: false),
          ),
          IconButton(
            icon: const Icon(Icons.videocam_rounded),
            tooltip: 'Video call',
            onPressed: () => _callNotice(context, video: true),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'info':
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          ContactInfoScreen(conversationId: conv.id),
                    ),
                  );
                case 'mute':
                  chat.toggleMute(conv.id);
                case 'pin':
                  chat.togglePin(conv.id);
                case 'archive':
                  chat.toggleArchive(conv.id);
                  Navigator.of(context).pop();
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'info', child: Text('Contact info')),
              PopupMenuItem(
                value: 'mute',
                child: Text(conv.isMuted ? 'Unmute' : 'Mute notifications'),
              ),
              PopupMenuItem(
                value: 'pin',
                child: Text(conv.isPinned ? 'Unpin chat' : 'Pin chat'),
              ),
              const PopupMenuItem(
                  value: 'archive', child: Text('Archive chat')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: conv.messages.isEmpty && !typing
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        'No messages yet.\nSay আসসালামু আলাইকুম to ${conv.contact.name} 👋',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: scheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    itemCount: conv.messages.length + (typing ? 1 : 0),
                    itemBuilder: (context, i) {
                      if (typing && i == conv.messages.length) {
                        return const Padding(
                          padding: EdgeInsets.only(left: 12, top: 4),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: TypingIndicator(),
                          ),
                        );
                      }
                      final message = conv.messages[i];
                      final previous =
                          i > 0 ? conv.messages[i - 1] : null;
                      final next = i + 1 < conv.messages.length
                          ? conv.messages[i + 1]
                          : null;
                      final showDivider = previous == null ||
                          !TimeFormat.sameDay(
                              previous.sentAt, message.sentAt);
                      final showTail = next == null ||
                          next.senderId != message.senderId ||
                          !TimeFormat.sameDay(next.sentAt, message.sentAt);

                      return Column(
                        children: [
                          if (showDivider) _DayDivider(date: message.sentAt),
                          MessageBubble(
                            message: message,
                            showTail: showTail,
                            onLongPress: () =>
                                _showMessageActions(context, message),
                          ),
                        ],
                      );
                    },
                  ),
          ),
          ChatInputBar(
            initialText: conv.draft,
            replyToText: _replyToText,
            onCancelReply: () => setState(() => _replyToText = null),
            onChanged: (v) => chat.setDraft(conv.id, v),
            onSend: (text) {
              chat.sendMessage(conv.id, text, replyToText: _replyToText);
              setState(() => _replyToText = null);
              _scrollToBottom();
            },
          ),
        ],
      ),
    );
  }

  void _callNotice(BuildContext context, {required bool video}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(video
            ? 'Video calling needs WebRTC/Agora keys — see docs/FIREBASE_SETUP.md'
            : 'Voice calling needs WebRTC/Agora keys — see docs/FIREBASE_SETUP.md'),
      ),
    );
  }

  void _showMessageActions(BuildContext context, Message message) {
    final chat = context.read<ChatProvider>();
    const reactions = ['❤️', '😂', '👍', '🔥', '😮', '🙏'];
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final emoji in reactions)
                    InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: () {
                        chat.toggleReaction(
                            widget.conversationId, message.id, emoji);
                        Navigator.pop(sheetContext);
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(emoji,
                            style: const TextStyle(fontSize: 28)),
                      ),
                    ),
                ],
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.reply_rounded),
              title: const Text('Reply'),
              onTap: () {
                setState(() => _replyToText = message.text);
                Navigator.pop(sheetContext);
              },
            ),
            ListTile(
              leading: Icon(message.isStarred
                  ? Icons.star_rounded
                  : Icons.star_border_rounded),
              title: Text(message.isStarred ? 'Unstar message' : 'Star message'),
              onTap: () {
                chat.toggleStar(widget.conversationId, message.id);
                Navigator.pop(sheetContext);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded),
              title: const Text('Delete for me'),
              onTap: () {
                chat.deleteMessage(widget.conversationId, message.id);
                Navigator.pop(sheetContext);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DayDivider extends StatelessWidget {
  const _DayDivider({required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest.withValues(alpha: 0.8),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            TimeFormat.dayDivider(date),
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: scheme.onSurfaceVariant,
            ),
          ),
        ),
      ),
    );
  }
}
