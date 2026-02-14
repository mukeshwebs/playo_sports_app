import 'package:flutter/material.dart';
import 'package:random_avatar/random_avatar.dart';
import '../utils/constants.dart';

/// A reusable avatar widget that displays user profile images
/// Uses random_avatar for consistent generated avatars based on user ID
class UserAvatar extends StatelessWidget {
  final String? imageUrl;
  final String name;
  final String? uniqueId;
  final double radius;
  final bool showEditButton;
  final VoidCallback? onEdit;
  final bool showOnlineIndicator;
  final bool isOnline;

  const UserAvatar({
    super.key,
    this.imageUrl,
    required this.name,
    this.uniqueId,
    this.radius = 24,
    this.showEditButton = false,
    this.onEdit,
    this.showOnlineIndicator = false,
    this.isOnline = false,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        _buildAvatar(),
        if (showEditButton)
          Positioned(
            right: 0,
            bottom: 0,
            child: GestureDetector(
              onTap: onEdit,
              child: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Icon(
                  Icons.camera_alt,
                  size: radius * 0.35,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        if (showOnlineIndicator)
          Positioned(
            right: radius * 0.05,
            bottom: radius * 0.05,
            child: Container(
              width: radius * 0.4,
              height: radius * 0.4,
              decoration: BoxDecoration(
                color: isOnline ? Colors.green : Colors.grey,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildAvatar() {
    // If we have a valid image URL that's not from randomuser.me, use it
    if (imageUrl != null && 
        imageUrl!.isNotEmpty && 
        !imageUrl!.contains('randomuser.me')) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: _getColorFromName(name),
        backgroundImage: NetworkImage(imageUrl!),
        onBackgroundImageError: (_, __) {},
        child: null,
      );
    }

    // Use random_avatar with a seed based on uniqueId or name
    final seed = uniqueId ?? name;
    return SizedBox(
      width: radius * 2,
      height: radius * 2,
      child: ClipOval(
        child: RandomAvatar(
          seed,
          trBackground: false,
          height: radius * 2,
          width: radius * 2,
        ),
      ),
    );
  }

  Color _getColorFromName(String name) {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.teal,
      Colors.pink,
      Colors.indigo,
      Colors.cyan,
    ];
    final index = name.isNotEmpty ? name.codeUnitAt(0) % colors.length : 0;
    return colors[index].withValues(alpha: 0.2);
  }
}

/// Simple initials avatar fallback
class InitialsAvatar extends StatelessWidget {
  final String name;
  final double radius;
  final Color? backgroundColor;
  final Color? textColor;

  const InitialsAvatar({
    super.key,
    required this.name,
    this.radius = 24,
    this.backgroundColor,
    this.textColor,
  });

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  Color _getColorFromName() {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.teal,
      Colors.pink,
      Colors.indigo,
      Colors.cyan,
      Colors.amber,
      Colors.deepPurple,
    ];
    final index = name.isNotEmpty ? name.codeUnitAt(0) % colors.length : 0;
    return colors[index];
  }

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: backgroundColor ?? _getColorFromName(),
      child: Text(
        initials,
        style: TextStyle(
          color: textColor ?? Colors.white,
          fontSize: radius * 0.7,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// Avatar with sport indicator
class SportAvatar extends StatelessWidget {
  final String name;
  final String? imageUrl;
  final String? uniqueId;
  final IconData sportIcon;
  final double radius;

  const SportAvatar({
    super.key,
    required this.name,
    this.imageUrl,
    this.uniqueId,
    required this.sportIcon,
    this.radius = 24,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        UserAvatar(
          name: name,
          imageUrl: imageUrl,
          uniqueId: uniqueId,
          radius: radius,
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Icon(
              sportIcon,
              size: radius * 0.4,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}
