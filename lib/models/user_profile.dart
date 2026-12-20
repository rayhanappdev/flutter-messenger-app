/// A person (or group) you can chat with.
class UserProfile {
  const UserProfile({
    required this.id,
    required this.name,
    this.about = 'Hey there! I am using Kotha BD.',
    this.phone = '',
    this.isOnline = false,
    this.lastSeen,
    this.isGroup = false,
    this.memberCount = 0,
  });

  final String id;
  final String name;
  final String about;
  final String phone;
  final bool isOnline;
  final DateTime? lastSeen;
  final bool isGroup;
  final int memberCount;

  /// Up to two initials for the avatar, e.g. "Ariful Islam" -> "AI".
  String get initials {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  UserProfile copyWith({bool? isOnline, DateTime? lastSeen, String? about}) {
    return UserProfile(
      id: id,
      name: name,
      about: about ?? this.about,
      phone: phone,
      isOnline: isOnline ?? this.isOnline,
      lastSeen: lastSeen ?? this.lastSeen,
      isGroup: isGroup,
      memberCount: memberCount,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'about': about,
        'phone': phone,
        'isOnline': isOnline,
        'lastSeen': lastSeen?.toIso8601String(),
        'isGroup': isGroup,
        'memberCount': memberCount,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        id: json['id'] as String,
        name: json['name'] as String,
        about: json['about'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        isOnline: json['isOnline'] as bool? ?? false,
        lastSeen: json['lastSeen'] == null
            ? null
            : DateTime.parse(json['lastSeen'] as String),
        isGroup: json['isGroup'] as bool? ?? false,
        memberCount: json['memberCount'] as int? ?? 0,
      );
}
