import 'package:material_ui/material_ui.dart';

import '../models/user_profile.dart';
import '../theme/chat_colors.dart';

/// Gradient initial avatar with an optional online dot.
class Avatar extends StatelessWidget {
  const Avatar({
    super.key,
    required this.contact,
    this.radius = 26,
    this.showOnline = true,
  });

  final UserProfile contact;
  final double radius;
  final bool showOnline;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: radius * 2,
          height: radius * 2,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: ChatColors.gradientForId(contact.id),
          ),
          alignment: Alignment.center,
          child: contact.isGroup
              ? Icon(Icons.groups_rounded,
                  color: Colors.white, size: radius * 0.95)
              : Text(
                  contact.initials,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: radius * 0.72,
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
        if (showOnline && contact.isOnline && !contact.isGroup)
          Positioned(
            right: 0,
            bottom: 1,
            child: Container(
              width: radius * 0.52,
              height: radius * 0.52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF22C55E),
                border: Border.all(color: scheme.surface, width: 2.5),
              ),
            ),
          ),
      ],
    );
  }
}
