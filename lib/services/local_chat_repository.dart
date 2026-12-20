import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/call_record.dart';
import '../models/conversation.dart';
import '../models/story.dart';
import '../models/user_profile.dart';
import 'chat_repository.dart';
import 'seed_data.dart';

/// On-device repository: seed data on first launch, then JSON
/// persistence in the app documents folder so chats, reactions, pins
/// and drafts survive restarts — no account or server needed.
class LocalChatRepository implements ChatRepository {
  static const _fileName = 'kotha_bd_chats.json';

  Future<File> _file() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/$_fileName');
  }

  @override
  Future<List<Conversation>> loadConversations() async {
    try {
      final file = await _file();
      if (await file.exists()) {
        final raw = await file.readAsString();
        final list = jsonDecode(raw) as List<dynamic>;
        if (list.isNotEmpty) {
          return list
              .map((e) => Conversation.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (_) {
      // Corrupted/old save file — fall through to fresh seed data.
    }
    return SeedData.conversations();
  }

  @override
  Future<void> saveConversations(List<Conversation> conversations) async {
    try {
      final file = await _file();
      await file.writeAsString(
        jsonEncode(conversations.map((c) => c.toJson()).toList()),
      );
    } catch (_) {
      // Persistence is best-effort in demo mode; never crash the UI.
    }
  }

  @override
  Future<List<UserProfile>> loadContacts() async => SeedData.contacts();

  @override
  Future<List<Story>> loadStories() async =>
      SeedData.stories().where((s) => !s.isExpired).toList();

  @override
  Future<List<CallRecord>> loadCalls() async => SeedData.calls();
}
