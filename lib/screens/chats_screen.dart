import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/conversation.dart';
import '../models/story.dart';
import '../providers/chat_provider.dart';
import '../utils/time_format.dart';
import '../widgets/conversation_tile.dart';
import '../widgets/empty_state.dart';
import '../widgets/story_row.dart';
import 'conversation_screen.dart';
import 'new_chat_screen.dart';

enum _ChatFilter { all, unread, groups }

/// Chats tab: stories strip, search, filter chips and the chat list.
class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  String _query = '';
  _ChatFilter _filter = _ChatFilter.all;

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatProvider>();
    final scheme = Theme.of(context).colorScheme;

    if (chat.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    var conversations = chat.search(_query);
    conversations = switch (_filter) {
      _ChatFilter.all => conversations,
      _ChatFilter.unread => conversations.where((c) => c.hasUnread).toList(),
      _ChatFilter.groups =>
        conversations.where((c) => c.contact.isGroup).toList(),
    };

    final contactsById = {for (final c in chat.contacts) c.id: c};

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: StoryRow(
              stories: chat.stories,
              contactsById: contactsById,
              onStoryTap: (story) => _showStory(context, story),
              onAddStory: () => _addStory(context),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Search chats or messages…',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Row(
                children: [
                  for (final (filter, label) in [
                    (_ChatFilter.all, 'All'),
                    (_ChatFilter.unread, 'Unread'),
                    (_ChatFilter.groups, 'Groups'),
                  ]) ...[
                    ChoiceChip(
                      label: Text(label),
                      selected: _filter == filter,
                      onSelected: (_) => setState(() => _filter = filter),
                    ),
                    const SizedBox(width: 8),
                  ],
                  const Spacer(),
                  if (chat.archivedConversations.isNotEmpty)
                    TextButton.icon(
                      icon: const Icon(Icons.archive_outlined, size: 18),
                      label: Text('Archived (${chat.archivedConversations.length})'),
                      onPressed: () => _showArchived(context),
                    ),
                ],
              ),
            ),
          ),
          if (conversations.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: Icons.chat_bubble_outline_rounded,
                title: _query.isEmpty ? 'No chats here yet' : 'Nothing found',
                subtitle: _query.isEmpty
                    ? 'Tap the compose button to start your first conversation.'
                    : 'No chat or message matches "$_query".',
              ),
            )
          else
            SliverList.builder(
              itemCount: conversations.length,
              itemBuilder: (context, i) {
                final conv = conversations[i];
                return ConversationTile(
                  conversation: conv,
                  isTyping: chat.isTyping(conv.id),
                  onTap: () => _open(context, conv),
                  onLongPress: () => _showChatActions(context, conv),
                );
              },
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 84)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        icon: const Icon(Icons.edit_rounded),
        label: const Text('New chat'),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const NewChatScreen()),
        ),
      ),
    );
  }

  void _open(BuildContext context, Conversation conv) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ConversationScreen(conversationId: conv.id),
      ),
    );
  }

  void _showChatActions(BuildContext context, Conversation conv) {
    final chat = context.read<ChatProvider>();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(conv.isPinned
                  ? Icons.push_pin_outlined
                  : Icons.push_pin_rounded),
              title: Text(conv.isPinned ? 'Unpin chat' : 'Pin chat'),
              onTap: () {
                chat.togglePin(conv.id);
                Navigator.pop(sheetContext);
              },
            ),
            ListTile(
              leading: Icon(conv.isMuted
                  ? Icons.notifications_active_outlined
                  : Icons.volume_off_rounded),
              title: Text(conv.isMuted ? 'Unmute notifications' : 'Mute notifications'),
              onTap: () {
                chat.toggleMute(conv.id);
                Navigator.pop(sheetContext);
              },
            ),
            ListTile(
              leading: const Icon(Icons.mark_chat_read_outlined),
              title: const Text('Mark as read'),
              onTap: () {
                chat.markRead(conv.id);
                Navigator.pop(sheetContext);
              },
            ),
            ListTile(
              leading: Icon(conv.isArchived
                  ? Icons.unarchive_outlined
                  : Icons.archive_outlined),
              title: Text(conv.isArchived ? 'Unarchive chat' : 'Archive chat'),
              onTap: () {
                chat.toggleArchive(conv.id);
                Navigator.pop(sheetContext);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showArchived(BuildContext context) {
    final chat = context.read<ChatProvider>();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Archived chats',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            ),
            for (final conv in chat.archivedConversations)
              ConversationTile(
                conversation: conv,
                isTyping: false,
                onTap: () {
                  Navigator.pop(sheetContext);
                  _open(context, conv);
                },
                onLongPress: () => _showChatActions(context, conv),
              ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _showStory(BuildContext context, Story story) {
    context.read<ChatProvider>().markStorySeen(story.id);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(story.authorName),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(story.text, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 10),
            Text(TimeFormat.ago(story.postedAt),
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _addStory(BuildContext context) async {
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add to your story'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'What is happening?'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Post'),
          ),
        ],
      ),
    );
    if (text != null && text.trim().isNotEmpty && context.mounted) {
      context.read<ChatProvider>().addStory(text.trim());
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Story posted for 24 hours')),
      );
    }
  }
}
