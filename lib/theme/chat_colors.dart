import 'package:material_ui/material_ui.dart';

/// Deterministic avatar colours and story gradients.
///
/// Every contact gets a stable colour derived from their id, so avatars
/// look colourful without needing profile photos or network images.
abstract final class ChatColors {
  static const List<List<Color>> avatarGradients = [
    [Color(0xFF006A4E), Color(0xFF00A878)],
    [Color(0xFFF42A41), Color(0xFFFF7A59)],
    [Color(0xFF5B5BD6), Color(0xFF9B5DE5)],
    [Color(0xFF0E7C86), Color(0xFF2EC4B6)],
    [Color(0xFFB5651D), Color(0xFFF2A541)],
    [Color(0xFF1565C0), Color(0xFF42A5F5)],
    [Color(0xFFAD1457), Color(0xFFF06292)],
    [Color(0xFF2E7D32), Color(0xFF81C784)],
    [Color(0xFF4527A0), Color(0xFF7E57C2)],
    [Color(0xFF00838F), Color(0xFF4DD0E1)],
  ];

  static List<Color> forId(String id) {
    var hash = 0;
    for (final unit in id.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return avatarGradients[hash % avatarGradients.length];
  }

  static LinearGradient gradientForId(String id) => LinearGradient(
        colors: forId(id),
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  /// Ring shown around an unseen story.
  static const LinearGradient storyRing = LinearGradient(
    colors: [Color(0xFF006A4E), Color(0xFF00C896), Color(0xFFF42A41)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
