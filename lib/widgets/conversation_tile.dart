import 'package:material_ui/material_ui.dart';

import '../models/conversation.dart';
import '../utils/time_format.dart';
import 'avatar.dart';

/// One row in the chat list: avatar, name, preview, time, unread badge.
class ConversationTile extends StatelessWidget {
  const ConversationTile({
    super.key,
    required this.conversation,
    required this.isTyping,
    required this.onTap,
    this.onLongPress,
  });

  final Conversation conversation;
  final bool isTyping;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final conv = conversation;
    final unread = conv.hasUnread && !isTyping;
    final preview = conv.preview(isTyping: isTyping);
    final last = conv.lastActivity;

    return ListTile(
      onTap: onTap,
      onLongPress: onLongPress,
      leading: Avatar(contact: conv.contact),
      title: Row(
        children: [
          Flexible(
            child: Text(
              conv.contact.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16,
                fontWeight: unread ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
          if (conv.isMuted) ...[
            const SizedBox(width: 5),
            Icon(Icons.volume_off_rounded,
                size: 15, color: scheme.onSurfaceVariant),
          ],
          if (conv.isPinned) ...[
            const SizedBox(width: 5),
            Icon(Icons.push_pin_rounded, size: 14, color: scheme.primary),
          ],
        ],
      ),
      subtitle: Text(
        preview,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 13.5,
          color: isTyping
              ? scheme.primary
              : unread
                  ? scheme.onSurface
                  : scheme.onSurfaceVariant,
          fontWeight: unread || isTyping ? FontWeight.w700 : FontWeight.w400,
          fontStyle: isTyping ? FontStyle.italic : FontStyle.normal,
        ),
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (last != null)
            Text(
              TimeFormat.chatList(last),
              style: TextStyle(
                fontSize: 11.5,
                color: unread ? scheme.primary : scheme.onSurfaceVariant,
                fontWeight: unread ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          const SizedBox(height: 5),
          if (unread)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: conv.isMuted
                    ? scheme.surfaceContainerHighest
                    : scheme.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${conv.unreadCount}',
                style: TextStyle(
                  color: conv.isMuted
                      ? scheme.onSurfaceVariant
                      : scheme.onPrimary,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            )
          else
            const SizedBox(height: 18),
        ],
      ),
    );
  }
}
