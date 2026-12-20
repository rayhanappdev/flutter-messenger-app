import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/chat_provider.dart';
import '../utils/time_format.dart';
import '../widgets/avatar.dart';

/// Profile page for a contact/group: about, phone, media counts and
/// chat actions (mute, pin, archive).
class ContactInfoScreen extends StatelessWidget {
  const ContactInfoScreen({super.key, required this.conversationId});

  final String conversationId;

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatProvider>();
    final conv = chat.conversationById(conversationId);
    final scheme = Theme.of(context).colorScheme;
    if (conv == null) {
      return const Scaffold(body: Center(child: Text('Not found')));
    }
    final contact = conv.contact;
    final starred = conv.messages.where((m) => m.isStarred).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Contact info')),
      body: ListView(
        children: [
          const SizedBox(height: 24),
          Center(child: Avatar(contact: contact, radius: 52)),
          const SizedBox(height: 14),
          Center(
            child: Text(
              contact.name,
              style:
                  const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              contact.isGroup
                  ? '${contact.memberCount} members'
                  : TimeFormat.presence(
                      isOnline: contact.isOnline,
                      lastSeen: contact.lastSeen,
                    ),
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ActionButton(
                icon: Icons.call_rounded,
                label: 'Audio',
                onTap: () => _notice(context),
              ),
              const SizedBox(width: 14),
              _ActionButton(
                icon: Icons.videocam_rounded,
                label: 'Video',
                onTap: () => _notice(context),
              ),
              const SizedBox(width: 14),
              _ActionButton(
                icon: Icons.search_rounded,
                label: 'Search',
                onTap: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ListTile(
            leading: const Icon(Icons.info_outline_rounded),
            title: const Text('About'),
            subtitle: Text(contact.about),
          ),
          if (contact.phone.isNotEmpty)
            ListTile(
              leading: const Icon(Icons.phone_outlined),
              title: const Text('Phone'),
              subtitle: Text(contact.phone),
            ),
          ListTile(
            leading: const Icon(Icons.star_border_rounded),
            title: const Text('Starred messages'),
            trailing: Text('$starred'),
          ),
          ListTile(
            leading: const Icon(Icons.chat_bubble_outline_rounded),
            title: const Text('Messages in this chat'),
            trailing: Text('${conv.messages.length}'),
          ),
          const Divider(),
          SwitchListTile(
            secondary: const Icon(Icons.volume_off_rounded),
            title: const Text('Mute notifications'),
            value: conv.isMuted,
            onChanged: (_) => chat.toggleMute(conv.id),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.push_pin_rounded),
            title: const Text('Pin chat'),
            value: conv.isPinned,
            onChanged: (_) => chat.togglePin(conv.id),
          ),
          ListTile(
            leading: Icon(conv.isArchived
                ? Icons.unarchive_outlined
                : Icons.archive_outlined),
            title: Text(conv.isArchived ? 'Unarchive chat' : 'Archive chat'),
            onTap: () {
              chat.toggleArchive(conv.id);
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }

  void _notice(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
            'Calling needs WebRTC/Agora keys — see docs/FIREBASE_SETUP.md'),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 92,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: scheme.primary),
            const SizedBox(height: 5),
            Text(label,
                style: const TextStyle(
                    fontSize: 12.5, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
