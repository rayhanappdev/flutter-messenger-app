import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/chat_provider.dart';
import '../utils/time_format.dart';
import '../widgets/avatar.dart';
import '../widgets/empty_state.dart';
import 'conversation_screen.dart';

/// Pick a contact (or group) to start a conversation with.
class NewChatScreen extends StatefulWidget {
  const NewChatScreen({super.key});

  @override
  State<NewChatScreen> createState() => _NewChatScreenState();
}

class _NewChatScreenState extends State<NewChatScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final chat = context.watch<ChatProvider>();
    final contacts = chat.contacts
        .where((c) => c.name.toLowerCase().contains(_query.toLowerCase()))
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    return Scaffold(
      appBar: AppBar(title: const Text('New chat')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: TextField(
              autofocus: false,
              decoration: const InputDecoration(
                hintText: 'Search contacts…',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: contacts.isEmpty
                ? const EmptyState(
                    icon: Icons.person_search_rounded,
                    title: 'No contacts found',
                    subtitle: 'Try a different name.',
                  )
                : ListView.builder(
                    itemCount: contacts.length,
                    itemBuilder: (context, i) {
                      final contact = contacts[i];
                      return ListTile(
                        leading: Avatar(contact: contact),
                        title: Text(contact.name,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(
                          contact.isGroup
                              ? '${contact.memberCount} members'
                              : TimeFormat.presence(
                                  isOnline: contact.isOnline,
                                  lastSeen: contact.lastSeen,
                                ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: contact.isGroup
                            ? const Icon(Icons.groups_rounded)
                            : null,
                        onTap: () {
                          final id = chat.openConversation(contact);
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (_) =>
                                  ConversationScreen(conversationId: id),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
