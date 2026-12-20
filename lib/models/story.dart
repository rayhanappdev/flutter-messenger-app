/// A 24-hour status/story update.
class Story {
  const Story({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.text,
    required this.postedAt,
    this.isSeen = false,
  });

  final String id;
  final String authorId;
  final String authorName;
  final String text;
  final DateTime postedAt;
  final bool isSeen;

  bool get isExpired =>
      DateTime.now().difference(postedAt) > const Duration(hours: 24);

  Story copyWith({bool? isSeen}) => Story(
        id: id,
        authorId: authorId,
        authorName: authorName,
        text: text,
        postedAt: postedAt,
        isSeen: isSeen ?? this.isSeen,
      );
}
