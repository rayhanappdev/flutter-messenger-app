import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/user_profile.dart';
import '../providers/settings_provider.dart';
import '../widgets/avatar.dart';

/// Profile tab: edit name/about, theme mode and chat preferences.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        const SizedBox(height: 18),
        ListTile(
          leading: Avatar(
            contact: UserProfile(id: 'me', name: settings.myName),
            radius: 30,
            showOnline: false,
          ),
          title: Text(
            settings.myName,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          subtitle: Text(settings.myAbout),
          trailing: const Icon(Icons.edit_rounded),
          onTap: () => _editProfile(context),
        ),
        const Divider(height: 32),
        _SectionTitle('Appearance'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SegmentedButton<ThemeMode>(
            segments: const [
              ButtonSegment(
                value: ThemeMode.system,
                icon: Icon(Icons.brightness_auto_rounded),
                label: Text('System'),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                icon: Icon(Icons.light_mode_rounded),
                label: Text('Light'),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                icon: Icon(Icons.dark_mode_rounded),
                label: Text('Dark'),
              ),
            ],
            selected: {settings.themeMode},
            onSelectionChanged: (s) => settings.setThemeMode(s.first),
          ),
        ),
        const SizedBox(height: 10),
        _SectionTitle('Chats'),
        SwitchListTile(
          secondary: const Icon(Icons.keyboard_return_rounded),
          title: const Text('Enter to send'),
          subtitle: const Text('Pressing enter sends the message'),
          value: settings.enterToSend,
          onChanged: settings.setEnterToSend,
        ),
        SwitchListTile(
          secondary: const Icon(Icons.done_all_rounded),
          title: const Text('Read receipts'),
          subtitle: const Text('Show blue ticks when messages are read'),
          value: settings.readReceipts,
          onChanged: settings.setReadReceipts,
        ),
        SwitchListTile(
          secondary: const Icon(Icons.notifications_outlined),
          title: const Text('Notifications'),
          subtitle: const Text('Get notified about new messages'),
          value: settings.notifications,
          onChanged: settings.setNotifications,
        ),
        const Divider(height: 32),
        _SectionTitle('About'),
        ListTile(
          leading: Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: scheme.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.chat_rounded, color: scheme.onPrimary),
          ),
          title: const Text('Kotha BD'),
          subtitle: const Text(
            'Version 1.0.0 • Built with Flutter by Md Rabbi Rayhan\n'
            'Demo mode: chats are stored on this device. '
            'See docs/FIREBASE_SETUP.md to go live.',
          ),
          isThreeLine: true,
        ),
      ],
    );
  }

  Future<void> _editProfile(BuildContext context) async {
    final settings = context.read<SettingsProvider>();
    final nameController = TextEditingController(text: settings.myName);
    final aboutController = TextEditingController(text: settings.myAbout);
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit profile'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: aboutController,
              decoration: const InputDecoration(labelText: 'About'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (saved == true &&
        nameController.text.trim().isNotEmpty &&
        context.mounted) {
      settings.updateProfile(
        name: nameController.text.trim(),
        about: aboutController.text.trim(),
      );
    }
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
