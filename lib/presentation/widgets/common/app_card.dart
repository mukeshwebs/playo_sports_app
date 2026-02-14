import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';

/// Base card widget with consistent styling
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;
  final double? elevation;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius,
    this.backgroundColor,
    this.borderColor,
    this.elevation,
    this.onTap,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      padding: padding ?? const EdgeInsets.all(16),
      margin: margin,
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.cardBackground,
        borderRadius: BorderRadius.circular(
          borderRadius ?? AppDimensions.cardBorderRadius,
        ),
        border: borderColor != null
            ? Border.all(color: borderColor!)
            : null,
        boxShadow: elevation != null && elevation! > 0
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: elevation! * 2,
                  offset: Offset(0, elevation!),
                ),
              ]
            : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: AppDimensions.shadowBlurRadius,
                  offset: const Offset(0, AppDimensions.shadowOffsetY),
                ),
              ],
      ),
      child: child,
    );

    if (onTap != null || onLongPress != null) {
      return GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
        child: card,
      );
    }

    return card;
  }
}

/// Image card with image on top and content below
class ImageCard extends StatelessWidget {
  final String? imageUrl;
  final Widget? placeholder;
  final double imageHeight;
  final Widget child;
  final VoidCallback? onTap;
  final Widget? badge;
  final List<Widget>? imageOverlay;
  final EdgeInsetsGeometry? contentPadding;
  final double borderRadius;

  const ImageCard({
    super.key,
    this.imageUrl,
    this.placeholder,
    this.imageHeight = 120,
    required this.child,
    this.onTap,
    this.badge,
    this.imageOverlay,
    this.contentPadding,
    this.borderRadius = AppDimensions.cardBorderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(borderRadius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: AppDimensions.shadowBlurRadius,
              offset: const Offset(0, AppDimensions.shadowOffsetY),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image section
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(borderRadius),
                  ),
                  child: Container(
                    height: imageHeight,
                    width: double.infinity,
                    color: AppColors.background,
                    child: imageUrl != null
                        ? Image.network(
                            imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                placeholder ?? _defaultPlaceholder(),
                          )
                        : placeholder ?? _defaultPlaceholder(),
                  ),
                ),
                if (badge != null)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: badge!,
                  ),
                if (imageOverlay != null)
                  ...imageOverlay!.map((widget) => widget),
              ],
            ),
            // Content section
            Padding(
              padding: contentPadding ?? const EdgeInsets.all(12),
              child: child,
            ),
          ],
        ),
      ),
    );
  }

  Widget _defaultPlaceholder() {
    return Icon(
      Icons.image_outlined,
      size: 40,
      color: Colors.grey[400],
    );
  }
}

/// Status badge widget
class StatusBadge extends StatelessWidget {
  final String text;
  final Color backgroundColor;
  final Color textColor;
  final IconData? icon;
  final double fontSize;
  final EdgeInsetsGeometry? padding;

  const StatusBadge({
    super.key,
    required this.text,
    required this.backgroundColor,
    this.textColor = Colors.white,
    this.icon,
    this.fontSize = 12,
    this.padding,
  });

  /// Success badge
  factory StatusBadge.success(String text) {
    return StatusBadge(
      text: text,
      backgroundColor: AppColors.success,
      icon: Icons.check_circle,
    );
  }

  /// Error badge
  factory StatusBadge.error(String text) {
    return StatusBadge(
      text: text,
      backgroundColor: AppColors.error,
      icon: Icons.error,
    );
  }

  /// Warning badge
  factory StatusBadge.warning(String text) {
    return StatusBadge(
      text: text,
      backgroundColor: AppColors.warning,
      textColor: Colors.black87,
      icon: Icons.warning,
    );
  }

  /// Info badge
  factory StatusBadge.info(String text) {
    return StatusBadge(
      text: text,
      backgroundColor: AppColors.info,
    );
  }

  /// Verified badge
  factory StatusBadge.verified() {
    return const StatusBadge(
      text: 'Verified',
      backgroundColor: AppColors.primary,
      icon: Icons.verified,
      fontSize: 10,
    );
  }

  /// Open/Available badge
  factory StatusBadge.open(String text) {
    return StatusBadge(
      text: text,
      backgroundColor: AppColors.success,
    );
  }

  /// Full/Closed badge
  factory StatusBadge.full(String text) {
    return StatusBadge(
      text: text,
      backgroundColor: AppColors.error,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ??
          const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, color: textColor, size: fontSize + 2),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(
              color: textColor,
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Info row widget for displaying label-value pairs
class InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData? icon;
  final TextStyle? labelStyle;
  final TextStyle? valueStyle;
  final CrossAxisAlignment alignment;

  const InfoRow({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.labelStyle,
    this.valueStyle,
    this.alignment = CrossAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: alignment,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 8),
        ],
        if (label.isNotEmpty) ...[
          Text(
            label,
            style: labelStyle ??
                const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
          ),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Text(
            value,
            style: valueStyle ??
                const TextStyle(
                  fontSize: 14,
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
          ),
        ),
      ],
    );
  }
}
