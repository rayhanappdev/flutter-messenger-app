import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'providers/chat_provider.dart';
import 'providers/settings_provider.dart';
import 'services/local_chat_repository.dart';

/// Kotha BD — Flutter messenger app by Md Rabbi Rayhan.
///
/// Ships in demo mode (on-device data + simulated replies) so it runs
/// with zero setup. To go live, implement `ChatRepository` with
/// Firebase and swap `LocalChatRepository` below — see
/// `docs/FIREBASE_SETUP.md`.
void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()..load()),
        ChangeNotifierProvider(
          create: (_) => ChatProvider(LocalChatRepository())..load(),
        ),
      ],
      child: const KothaBdApp(),
    ),
  );
}
