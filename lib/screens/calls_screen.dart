import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/call_record.dart';
import '../providers/chat_provider.dart';
import '../utils/time_format.dart';
import '../widgets/avatar.dart';
import '../widgets/empty_state.dart';

/// Calls tab: recent voice/video call history.
class CallsScreen extends StatelessWidget {
  const CallsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatProvider>();
    final scheme = Theme.of(context).colorScheme;
    final contactsById = {for (final c in chat.contacts) c.id: c};

    if (chat.calls.isEmpty) {
      return const EmptyState(
        icon: Icons.call_outlined,
        title: 'No calls yet',
        subtitle: 'Your voice and video call history will appear here.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 24),
      itemCount: chat.calls.length,
      itemBuilder: (context, i) {
        final call = chat.calls[i];
        final contact = contactsById[call.contactId];
        final (directionIcon, directionColor) = switch (call.direction) {
          CallDirection.incoming => (Icons.call_received_rounded, scheme.primary),
          CallDirection.outgoing => (Icons.call_made_rounded, scheme.primary),
          CallDirection.missed => (Icons.call_missed_rounded, scheme.error),
        };

        return ListTile(
          leading: contact != null
              ? Avatar(contact: contact)
              : const CircleAvatar(child: Icon(Icons.person_rounded)),
          title: Text(
            call.contactName,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: call.isMissed ? scheme.error : null,
            ),
          ),
          subtitle: Row(
            children: [
              Icon(directionIcon, size: 15, color: directionColor),
              const SizedBox(width: 5),
              Text(
                '${TimeFormat.chatList(call.startedAt)} • ${call.durationLabel}',
                style: TextStyle(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
          trailing: IconButton(
            icon: Icon(
              call.type == CallType.video
                  ? Icons.videocam_rounded
                  : Icons.call_rounded,
              color: scheme.primary,
            ),
            tooltip: call.type == CallType.video ? 'Video call' : 'Voice call',
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                    'Calling needs WebRTC/Agora keys — see docs/FIREBASE_SETUP.md'),
              ),
            ),
          ),
        );
      },
    );
  }
}
