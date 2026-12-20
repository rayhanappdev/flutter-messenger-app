import 'package:material_ui/material_ui.dart';

/// Message composer: emoji shortcuts, text field and an animated
/// mic → send button swap, with an optional reply-quote banner.
class ChatInputBar extends StatefulWidget {
  const ChatInputBar({
    super.key,
    required this.onSend,
    this.replyToText,
    this.onCancelReply,
    this.initialText = '',
    this.onChanged,
  });

  final void Function(String text) onSend;
  final String? replyToText;
  final VoidCallback? onCancelReply;
  final String initialText;
  final void Function(String text)? onChanged;

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialText);
  bool _showEmoji = false;

  static const _emojis = [
    '😄', '😂', '❤️', '👍', '🙏', '🔥', '🎉', '😍',
    '🤔', '😅', '👏', '💯', '☕', '⚽', '🌧️', '🇧🇩',
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    widget.onSend(text);
    _controller.clear();
    widget.onChanged?.call('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final hasText = _controller.text.trim().isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(
          top: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.6)),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (widget.replyToText != null)
              Container(
                margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.reply_rounded,
                        size: 17, color: scheme.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.replyToText!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 13, fontStyle: FontStyle.italic),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      visualDensity: VisualDensity.compact,
                      onPressed: widget.onCancelReply,
                    ),
                  ],
                ),
              ),
            if (_showEmoji)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 2),
                child: Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    for (final e in _emojis)
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () {
                          _controller.text += e;
                          _controller.selection = TextSelection.collapsed(
                              offset: _controller.text.length);
                          setState(() {});
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Text(e, style: const TextStyle(fontSize: 24)),
                        ),
                      ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  IconButton(
                    icon: Icon(
                      _showEmoji
                          ? Icons.keyboard_rounded
                          : Icons.emoji_emotions_outlined,
                      color: scheme.onSurfaceVariant,
                    ),
                    onPressed: () =>
                        setState(() => _showEmoji = !_showEmoji),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 5,
                      textInputAction: TextInputAction.newline,
                      decoration: const InputDecoration(
                        hintText: 'Message…',
                      ),
                      onChanged: (v) {
                        widget.onChanged?.call(v);
                        setState(() {});
                      },
                    ),
                  ),
                  const SizedBox(width: 6),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    transitionBuilder: (child, anim) =>
                        ScaleTransition(scale: anim, child: child),
                    child: FloatingActionButton.small(
                      key: ValueKey(hasText),
                      elevation: 0,
                      backgroundColor: scheme.primary,
                      foregroundColor: scheme.onPrimary,
                      onPressed: hasText
                          ? _send
                          : () => ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'Voice messages need microphone permission — coming with the Firebase build.'),
                                ),
                              ),
                      child: Icon(hasText
                          ? Icons.send_rounded
                          : Icons.mic_rounded),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
