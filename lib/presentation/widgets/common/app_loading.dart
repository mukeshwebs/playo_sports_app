import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

/// Loading indicators
class AppLoading extends StatelessWidget {
  final double size;
  final Color? color;
  final double strokeWidth;

  const AppLoading({
    super.key,
    this.size = 40,
    this.color,
    this.strokeWidth = 3,
  });

  /// Full screen loading
  factory AppLoading.fullScreen({String? message}) {
    return _FullScreenLoading(message: message);
  }

  /// Overlay loading
  static Widget overlay({required Widget child, required bool isLoading}) {
    return _LoadingOverlay(isLoading: isLoading, child: child);
  }

  /// Small inline loading
  factory AppLoading.small({Color? color}) {
    return AppLoading(size: 20, strokeWidth: 2, color: color);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CircularProgressIndicator(
        strokeWidth: strokeWidth,
        valueColor: AlwaysStoppedAnimation<Color>(color ?? AppColors.primary),
      ),
    );
  }
}

class _FullScreenLoading extends AppLoading {
  final String? message;

  const _FullScreenLoading({this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const AppLoading(),
            if (message != null) ...[
              const SizedBox(height: 16),
              Text(
                message!,
                style: const TextStyle(
                  fontSize: 16,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LoadingOverlay extends StatelessWidget {
  final bool isLoading;
  final Widget child;

  const _LoadingOverlay({
    required this.isLoading,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading)
          Container(
            color: Colors.black26,
            child: const Center(
              child: AppLoading(),
            ),
          ),
      ],
    );
  }
}

/// Shimmer loading effect
class ShimmerLoading extends StatefulWidget {
  final double width;
  final double height;
  final double borderRadius;

  const ShimmerLoading({
    super.key,
    this.width = double.infinity,
    this.height = 100,
    this.borderRadius = 8,
  });

  /// Card shimmer
  factory ShimmerLoading.card({double? height}) {
    return ShimmerLoading(
      height: height ?? 200,
      borderRadius: 16,
    );
  }

  /// List item shimmer
  factory ShimmerLoading.listItem() {
    return const ShimmerLoading(
      height: 80,
      borderRadius: 12,
    );
  }

  /// Avatar shimmer
  factory ShimmerLoading.avatar({double size = 48}) {
    return ShimmerLoading(
      width: size,
      height: size,
      borderRadius: size / 2,
    );
  }

  /// Text shimmer
  factory ShimmerLoading.text({double? width, double height = 16}) {
    return ShimmerLoading(
      width: width ?? 100,
      height: height,
      borderRadius: 4,
    );
  }

  @override
  State<ShimmerLoading> createState() => _ShimmerLoadingState();
}

class _ShimmerLoadingState extends State<ShimmerLoading>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat();
    _animation = Tween<double>(begin: -2, end: 2).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutSine),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            gradient: LinearGradient(
              begin: Alignment(_animation.value, 0),
              end: Alignment(_animation.value + 1, 0),
              colors: const [
                AppColors.shimmerBase,
                AppColors.shimmerHighlight,
                AppColors.shimmerBase,
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Shimmer list builder
class ShimmerList extends StatelessWidget {
  final int itemCount;
  final Widget Function(BuildContext, int) itemBuilder;
  final EdgeInsetsGeometry? padding;
  final double spacing;

  const ShimmerList({
    super.key,
    this.itemCount = 5,
    required this.itemBuilder,
    this.padding,
    this.spacing = 16,
  });

  /// Default list shimmer
  factory ShimmerList.defaultList({int count = 5}) {
    return ShimmerList(
      itemCount: count,
      itemBuilder: (_, __) => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: _DefaultListItemShimmer(),
      ),
    );
  }

  /// Card list shimmer
  factory ShimmerList.cards({int count = 3}) {
    return ShimmerList(
      itemCount: count,
      itemBuilder: (_, __) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: ShimmerLoading.card(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: padding ?? const EdgeInsets.symmetric(vertical: 16),
      physics: const NeverScrollableScrollPhysics(),
      itemCount: itemCount,
      separatorBuilder: (_, __) => SizedBox(height: spacing),
      itemBuilder: itemBuilder,
    );
  }
}

class _DefaultListItemShimmer extends StatelessWidget {
  const _DefaultListItemShimmer();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          ShimmerLoading.avatar(),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerLoading.text(width: 150),
                const SizedBox(height: 8),
                ShimmerLoading.text(width: 100, height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
