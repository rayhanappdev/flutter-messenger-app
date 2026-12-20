import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/chat_provider.dart';
import '../theme/chat_colors.dart';
import '../utils/time_format.dart';
import '../widgets/avatar.dart';
import '../widgets/empty_state.dart';

/// Status tab: recent updates grouped into unseen / seen.
class StatusScreen extends StatelessWidget {
  const StatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatProvider>();
    final scheme = Theme.of(context).colorScheme;
    final contactsById = {for (final c in chat.contacts) c.id: c};
    final unseen = chat.stories.where((s) => !s.isSeen).toList();
    final seen = chat.stories.where((s) => s.isSeen).toList();

    if (chat.stories.isEmpty) {
      return const EmptyState(
        icon: Icons.donut_large_rounded,
        title: 'No status updates',
        subtitle: 'Stories from your friends will show up here for 24 hours.',
      );
    }

    Widget section(String title, List<dynamic> items) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 6),
            child: Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          for (final story in items)
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(2.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: story.isSeen ? null : ChatColors.storyRing,
                  color:
                      story.isSeen ? scheme.surfaceContainerHighest : null,
                ),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: scheme.surface,
                  ),
                  child: contactsById[story.authorId] != null
                      ? Avatar(
                          contact: contactsById[story.authorId]!,
                          radius: 24,
                          showOnline: false,
                        )
                      : const CircleAvatar(
                          radius: 24,
                          child: Icon(Icons.person_rounded),
                        ),
                ),
              ),
              title: Text(story.authorName,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('${story.text} • ${TimeFormat.ago(story.postedAt)}'),
              onTap: () {
                chat.markStorySeen(story.id);
                showDialog<void>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: Text(story.authorName),
                    content: Text(story.text,
                        style: const TextStyle(fontSize: 20)),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        if (unseen.isNotEmpty) section('RECENT UPDATES', unseen),
        if (seen.isNotEmpty) section('VIEWED UPDATES', seen),
      ],
    );
  }
}
