import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

// ---------------------------------------------------------------------------
// SkeletonCard — shimmer placeholder for loading states
// ---------------------------------------------------------------------------
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'جاري التحميل',
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: kSpacingMd,
          vertical: 6,
        ),
        constraints: const BoxConstraints(minHeight: kControlCardMinHeight),
        height: 110,
        decoration: premiumCardDecoration(lifted: false),
        child: const _Shimmer(),
      ),
    );
  }
}

class _Shimmer extends StatefulWidget {
  const _Shimmer();

  @override
  State<_Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<_Shimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(kRadiusLg),
            gradient: LinearGradient(
              begin: Alignment(
                -1 + _controller.value * 2,
                0,
              ),
              end: Alignment(
                _controller.value * 2,
                0,
              ),
              colors: [
                kCardBg,
                kSurfaceGlow.withValues(alpha: 0.82),
                kCardBg,
              ],
              stops: const [0.0, 0.5, 1.0],
            ),
          ),
        );
      },
    );
  }
}
