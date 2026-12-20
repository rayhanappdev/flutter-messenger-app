import 'package:material_ui/material_ui.dart';

import '../models/story.dart';
import '../models/user_profile.dart';
import '../theme/chat_colors.dart';
import 'avatar.dart';

/// Horizontal stories strip at the top of the chats tab.
class StoryRow extends StatelessWidget {
  const StoryRow({
    super.key,
    required this.stories,
    required this.contactsById,
    required this.onStoryTap,
    required this.onAddStory,
  });

  final List<Story> stories;
  final Map<String, UserProfile> contactsById;
  final void Function(Story story) onStoryTap;
  final VoidCallback onAddStory;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 96,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          _StoryItem(
            label: 'Your story',
            onTap: onAddStory,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 29,
                  backgroundColor: scheme.primaryContainer,
                  child: Icon(Icons.person_rounded,
                      color: scheme.onPrimaryContainer, size: 30),
                ),
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: scheme.primary,
                      border: Border.all(color: scheme.surface, width: 2),
                    ),
                    child: Icon(Icons.add_rounded,
                        size: 16, color: scheme.onPrimary),
                  ),
                ),
              ],
            ),
          ),
          for (final story in stories)
            if (contactsById[story.authorId] != null)
              _StoryItem(
                label: story.authorName.split(' ').first,
                onTap: () => onStoryTap(story),
                child: Container(
                  padding: const EdgeInsets.all(2.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: story.isSeen ? null : ChatColors.storyRing,
                    color: story.isSeen
                        ? scheme.surfaceContainerHighest
                        : null,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: scheme.surface,
                    ),
                    child: Avatar(
                      contact: contactsById[story.authorId]!,
                      radius: 26,
                      showOnline: false,
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _StoryItem extends StatelessWidget {
  const _StoryItem({
    required this.label,
    required this.child,
    required this.onTap,
  });

  final String label;
  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 72,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            child,
            const SizedBox(height: 5),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5),
            ),
          ],
        ),
      ),
    );
  }
}
