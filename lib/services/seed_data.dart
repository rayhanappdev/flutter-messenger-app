import '../models/call_record.dart';
import '../models/conversation.dart';
import '../models/message.dart';
import '../models/story.dart';
import '../models/user_profile.dart';

/// Demo content so the app feels alive on first launch.
///
/// Contacts are fictional Bangladeshi friends; message times are relative
/// to "now" so the chat list always looks fresh. Replace this with real
/// data by implementing `ChatRepository` against Firebase.
abstract final class SeedData {
  static DateTime _ago(Duration d) => DateTime.now().subtract(d);

  static List<UserProfile> contacts() => [
        UserProfile(
          id: 'ariful',
          name: 'Ariful Islam',
          about: 'CSE student | Flutter developer',
          phone: '+880 1712-345678',
          isOnline: true,
        ),
        UserProfile(
          id: 'nusrat',
          name: 'Nusrat Jahan',
          about: 'চা ছাড়া সকাল হয় না ☕',
          phone: '+880 1812-987654',
          isOnline: true,
        ),
        UserProfile(
          id: 'tanvir',
          name: 'Tanvir Hasan',
          about: 'Football is life ⚽',
          phone: '+880 1912-112233',
          lastSeen: _ago(const Duration(minutes: 24)),
        ),
        UserProfile(
          id: 'mim',
          name: 'Mim Akter',
          about: 'Book lover 📚',
          phone: '+880 1612-445566',
          lastSeen: _ago(const Duration(hours: 2)),
        ),
        UserProfile(
          id: 'sakib',
          name: 'Sakib Rahman',
          about: 'Busy building things',
          phone: '+880 1512-778899',
          isOnline: true,
        ),
        UserProfile(
          id: 'farhana',
          name: 'Farhana Rahman',
          about: 'Dhaka | Designer',
          phone: '+880 1312-101010',
          lastSeen: _ago(const Duration(days: 1, hours: 3)),
        ),
        UserProfile(
          id: 'addagroup',
          name: 'আড্ডা গ্রুপ 🎉',
          about: 'Weekend adda plans',
          isGroup: true,
          memberCount: 8,
          isOnline: true,
        ),
        UserProfile(
          id: 'csegroup',
          name: 'CSE Batch Group',
          about: 'Class updates & notes',
          isGroup: true,
          memberCount: 42,
          lastSeen: _ago(const Duration(hours: 5)),
        ),
      ];

  static Message _m(
    String conv,
    String sender,
    String text,
    Duration ago, {
    String? reaction,
    bool starred = false,
  }) {
    return Message(
      id: '$conv-${ago.inMinutes}-$sender',
      conversationId: conv,
      senderId: sender,
      text: text,
      sentAt: _ago(ago),
      status: MessageStatus.read,
      reaction: reaction,
      isStarred: starred,
    );
  }

  static List<Conversation> conversations() {
    final byId = {for (final c in contacts()) c.id: c};
    Conversation conv(
      String id,
      List<Message> messages, {
      int unread = 0,
      bool pinned = false,
      bool muted = false,
    }) =>
        Conversation(
          id: id,
          contact: byId[id]!,
          messages: messages,
          unreadCount: unread,
          isPinned: pinned,
          isMuted: muted,
        );

    return [
      conv('ariful', [
        _m('ariful', 'ariful', 'আসসালামু আলাইকুম! কেমন আছো?',
            const Duration(hours: 3, minutes: 20)),
        _m('ariful', 'me', 'ওয়ালাইকুম আসসালাম! আলহামদুলিল্লাহ ভালো। তুমি?',
            const Duration(hours: 3, minutes: 18)),
        _m('ariful', 'ariful',
            'আমিও ভালো। Flutter-এর নতুন প্রজেক্টটা শুরু করেছো?',
            const Duration(hours: 3, minutes: 15)),
        _m('ariful', 'me', 'হ্যাঁ! Messenger app বানাচ্ছি, প্রায় শেষের দিকে 😄',
            const Duration(minutes: 42),
            reaction: '🔥', starred: true),
        _m('ariful', 'ariful', 'বাহ! স্ক্রিনশট পাঠাও তো দেখি',
            const Duration(minutes: 40)),
        _m('ariful', 'ariful', 'আর কালকে আড্ডায় আসছো তো?',
            const Duration(minutes: 6)),
      ], unread: 2, pinned: true),
      conv('nusrat', [
        _m('nusrat', 'nusrat', 'আজকের ক্লাসের নোটগুলো পেয়েছো?',
            const Duration(hours: 5)),
        _m('nusrat', 'me', 'হ্যাঁ, গ্রুপে দিয়েছি। দেখে নিও',
            const Duration(hours: 4, minutes: 50)),
        _m('nusrat', 'nusrat', 'ধন্যবাদ! তুমি সেরা 🙌',
            const Duration(minutes: 55)),
      ], unread: 1),
      conv('addagroup', [
        _m('addagroup', 'tanvir', 'শুক্রবার বিকেলে ধানমন্ডি লেকে আড্ডা?',
            const Duration(hours: 2, minutes: 30)),
        _m('addagroup', 'mim', 'আমি আছি! 🙋‍♀️',
            const Duration(hours: 2, minutes: 22)),
        _m('addagroup', 'me', 'আমিও আসছি ইনশাআল্লাহ',
            const Duration(hours: 2, minutes: 10)),
        _m('addagroup', 'sakib', 'চায়ের বিল আমার পক্ষ থেকে ☕',
            const Duration(hours: 1, minutes: 45),
            reaction: '❤️'),
      ]),
      conv('tanvir', [
        _m('tanvir', 'tanvir', 'আজকের ম্যাচটা দেখেছো? কী খেলা!',
            const Duration(days: 1, hours: 2)),
        _m('tanvir', 'me', 'শেষ ওভারটা তো হার্ট অ্যাটাকের মতো ছিল 😅',
            const Duration(days: 1, hours: 1, minutes: 50)),
      ]),
      conv('mim', [
        _m('mim', 'mim', 'নতুন বইটা পড়া শেষ, তোমাকে দেবো নাকি?',
            const Duration(days: 1, hours: 6)),
        _m('mim', 'me', 'অবশ্যই! কালকে নিয়ে এসো',
            const Duration(days: 1, hours: 5, minutes: 40)),
      ]),
      conv('sakib', [
        _m('sakib', 'sakib', 'Repo link ta pathao, review kore dibo',
            const Duration(days: 2, hours: 3)),
        _m('sakib', 'me', 'Pathiye diyechi, dekhe nio 👍',
            const Duration(days: 2, hours: 2, minutes: 55)),
      ], muted: true),
      conv('csegroup', [
        _m('csegroup', 'farhana', 'কালকের ল্যাব ক্লাস ১০টায়, সবাই সময়মতো এসো',
            const Duration(hours: 8)),
      ], unread: 5, muted: true),
      conv('farhana', [
        _m('farhana', 'farhana', 'নতুন ডিজাইনটা কেমন লাগলো?',
            const Duration(days: 3, hours: 4)),
        _m('farhana', 'me', 'খুবই সুন্দর হয়েছে! কালার কম্বিনেশনটা দারুণ',
            const Duration(days: 3, hours: 3, minutes: 30)),
      ]),
    ];
  }

  static List<Story> stories() => [
        Story(
          id: 's1',
          authorId: 'nusrat',
          authorName: 'Nusrat Jahan',
          text: 'সকালের চা ☕',
          postedAt: _ago(const Duration(minutes: 35)),
        ),
        Story(
          id: 's2',
          authorId: 'ariful',
          authorName: 'Ariful Islam',
          text: 'Coding night 💻',
          postedAt: _ago(const Duration(hours: 2)),
        ),
        Story(
          id: 's3',
          authorId: 'tanvir',
          authorName: 'Tanvir Hasan',
          text: 'Match day! ⚽',
          postedAt: _ago(const Duration(hours: 5)),
          isSeen: true,
        ),
        Story(
          id: 's4',
          authorId: 'mim',
          authorName: 'Mim Akter',
          text: 'New book day 📚',
          postedAt: _ago(const Duration(hours: 9)),
        ),
        Story(
          id: 's5',
          authorId: 'sakib',
          authorName: 'Sakib Rahman',
          text: 'Dhaka evenings 🌇',
          postedAt: _ago(const Duration(hours: 14)),
          isSeen: true,
        ),
      ];

  static List<CallRecord> calls() => [
        CallRecord(
          id: 'c1',
          contactId: 'ariful',
          contactName: 'Ariful Islam',
          type: CallType.video,
          direction: CallDirection.incoming,
          startedAt: _ago(const Duration(hours: 1, minutes: 20)),
          duration: const Duration(minutes: 12, seconds: 34),
        ),
        CallRecord(
          id: 'c2',
          contactId: 'nusrat',
          contactName: 'Nusrat Jahan',
          type: CallType.voice,
          direction: CallDirection.outgoing,
          startedAt: _ago(const Duration(hours: 4)),
          duration: const Duration(minutes: 3, seconds: 5),
        ),
        CallRecord(
          id: 'c3',
          contactId: 'tanvir',
          contactName: 'Tanvir Hasan',
          type: CallType.voice,
          direction: CallDirection.missed,
          startedAt: _ago(const Duration(days: 1, hours: 2)),
        ),
        CallRecord(
          id: 'c4',
          contactId: 'mim',
          contactName: 'Mim Akter',
          type: CallType.video,
          direction: CallDirection.outgoing,
          startedAt: _ago(const Duration(days: 1, hours: 7)),
          duration: const Duration(minutes: 25, seconds: 10),
        ),
        CallRecord(
          id: 'c5',
          contactId: 'sakib',
          contactName: 'Sakib Rahman',
          type: CallType.voice,
          direction: CallDirection.incoming,
          startedAt: _ago(const Duration(days: 2, hours: 5)),
          duration: const Duration(minutes: 8, seconds: 47),
        ),
      ];
}
