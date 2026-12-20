import '../models/call_record.dart';
import '../models/conversation.dart';
import '../models/story.dart';
import '../models/user_profile.dart';

/// Everything the UI needs from a chat backend.
///
/// The app ships with [LocalChatRepository] (on-device demo data with
/// simulated replies) so it runs with zero setup. To go live with
/// Firebase, implement this same interface with Cloud Firestore +
/// Firebase Auth and swap one line in `main.dart` — see
/// `docs/FIREBASE_SETUP.md` for the exact steps and security rules.
abstract interface class ChatRepository {
  Future<List<Conversation>> loadConversations();
  Future<List<UserProfile>> loadContacts();
  Future<List<Story>> loadStories();
  Future<List<CallRecord>> loadCalls();

  /// Persist the current state (no-op for a streaming backend).
  Future<void> saveConversations(List<Conversation> conversations);
}
