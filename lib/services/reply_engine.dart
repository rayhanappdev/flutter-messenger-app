import 'dart:math';

/// Simulated friend replies for the offline demo.
///
/// Picks a context-aware Bengali/English reply based on keywords in the
/// user's message, so demo conversations feel surprisingly alive. When
/// Firebase is wired up, real messages replace this entirely.
class ReplyEngine {
  ReplyEngine({Random? random}) : _random = random ?? Random();

  final Random _random;

  static const _greetings = [
    'ওয়ালাইকুম আসসালাম! কেমন আছো? 😊',
    'হ্যালো! বলো, কী খবর?',
    'আরে! অনেকদিন পর। কেমন চলছে?',
  ];
  static const _thanks = [
    'কোনো ব্যাপার না! 😊',
    'স্বাগতম! আর কিছু লাগলে বলো',
    'আরে ধন্যবাদ দিতে হবে না, বন্ধু বলে কথা!',
  ];
  static const _questions = [
    'ভালো প্রশ্ন! একটু ভেবে বলছি 🤔',
    'হুম, আমার মনে হয় হ্যাঁ। তুমি কী বলো?',
    'এটা নিয়ে কালকে আড্ডায় আলোচনা করি?',
  ];
  static const _plans = [
    'ঠিক আছে, আমি আসছি ইনশাআল্লাহ 👍',
    'সময়টা ঠিক করে জানিয়ে দিও',
    'দারুণ প্ল্যান! আমি রাজি 🎉',
  ];
  static const _generic = [
    'হুম, বুঝলাম 👍',
    'আচ্ছা ঠিক আছে',
    'সত্যি? তারপর কী হলো? 😄',
    'হাহা, দারুণ তো!',
    'ঠিক বলেছো একদম',
    'আচ্ছা, পরে বিস্তারিত শুনবো। এখন একটু ব্যস্ত আছি',
    '👍👍',
    'বাহ, শুনে ভালো লাগলো!',
  ];

  String replyTo(String userText) {
    final t = userText.toLowerCase();
    bool has(List<String> words) => words.any(t.contains);

    final pool = switch (true) {
      _ when has(['আসসালামু', 'hello', 'hi', 'হ্যালো', 'hey']) => _greetings,
      _ when has(['ধন্যবাদ', 'thank', 'thanks']) => _thanks,
      _ when has(['কালকে', 'আড্ডা', 'আসবে', 'আসছো', 'plan', 'meet']) => _plans,
      _ when t.contains('?') || has(['কী', 'কেন', 'কখন', 'কোথায়']) =>
        _questions,
      _ => _generic,
    };
    return pool[_random.nextInt(pool.length)];
  }

  /// How long the "typing…" indicator shows before the reply lands.
  Duration typingDelay(String reply) =>
      Duration(milliseconds: 900 + reply.length * 28);
}
