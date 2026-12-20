import 'package:material_ui/material_ui.dart';

import '../models/message.dart';
import '../utils/time_format.dart';

/// A single chat bubble with reply quote, reaction chip and tick marks.
class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.message,
    this.showTail = true,
    this.onLongPress,
  });

  final Message message;

  /// False when the next message is from the same sender (grouped look).
  final bool showTail;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final mine = message.isMine;
    final bg = mine
        ? scheme.primary
        : scheme.surfaceContainerHighest.withValues(alpha: 0.85);
    final fg = mine ? scheme.onPrimary : scheme.onSurface;

    final radius = Radius.circular(18);
    final tail = Radius.circular(showTail ? 4 : 18);

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: onLongPress,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.sizeOf(context).width * 0.76,
          ),
          margin: EdgeInsets.only(
            left: mine ? 48 : 12,
            right: mine ? 12 : 48,
            top: 2,
            bottom: message.reaction != null ? 14 : 2,
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.only(
                    topLeft: radius,
                    topRight: radius,
                    bottomLeft: mine ? radius : tail,
                    bottomRight: mine ? tail : radius,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (message.replyToText != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 9, vertical: 6),
                        decoration: BoxDecoration(
                          color: fg.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          message.replyToText!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: fg.withValues(alpha: 0.85),
                            fontSize: 12.5,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],
                    Text(
                      message.text,
                      style: TextStyle(color: fg, fontSize: 15.5, height: 1.3),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (message.isStarred) ...[
                          Icon(Icons.star_rounded,
                              size: 13, color: fg.withValues(alpha: 0.8)),
                          const SizedBox(width: 3),
                        ],
                        Text(
                          TimeFormat.bubble(message.sentAt),
                          style: TextStyle(
                            color: fg.withValues(alpha: 0.72),
                            fontSize: 11,
                          ),
                        ),
                        if (mine) ...[
                          const SizedBox(width: 4),
                          _Ticks(status: message.status, color: fg),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              if (message.reaction != null)
                Positioned(
                  bottom: -12,
                  right: mine ? 8 : null,
                  left: mine ? null : 8,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: scheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.12),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Text(message.reaction!,
                        style: const TextStyle(fontSize: 13)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Ticks extends StatelessWidget {
  const _Ticks({required this.status, required this.color});

  final MessageStatus status;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final (icon, tint) = switch (status) {
      MessageStatus.sending => (Icons.schedule_rounded, color),
      MessageStatus.sent => (Icons.done_rounded, color),
      MessageStatus.delivered => (Icons.done_all_rounded, color),
      MessageStatus.read => (Icons.done_all_rounded, const Color(0xFF7DD3FC)),
    };
    return Icon(icon, size: 15, color: tint.withValues(alpha: 0.95));
  }
}
