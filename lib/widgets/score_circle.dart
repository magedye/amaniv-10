import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// ---------------------------------------------------------------------------
// ScoreCircle — Hero animated security score with dynamic glow
// ---------------------------------------------------------------------------
class ScoreCircle extends StatelessWidget {
  const ScoreCircle({
    super.key,
    required this.score,
    this.size = 180,
  });

  final double score;
  final double size;

  Color get _color {
    if (score < 40) return kGlowDanger;
    if (score < 70) return kGlowWarning;
    if (score < 90) return kGlowPrimary;
    return kGlowSuccess;
  }

  @override
  Widget build(BuildContext context) {
    final color = _color;
    final clamped = score.clamp(0.0, 100.0);
    final value = clamped / 100;

    return Semantics(
      label: 'درجة الأمان ${clamped.toStringAsFixed(0)} من 100',
      child: Tooltip(
        message: 'درجة الأمان ${clamped.toStringAsFixed(0)}%',
        child: RepaintBoundary(
          child: SizedBox.square(
            dimension: size,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.0, end: value),
              duration: const Duration(milliseconds: 1200),
              curve: Curves.easeOutCubic,
              builder: (context, animValue, child) {
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    // outer glow ring
                    Container(
                      width: size,
                      height: size,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            color.withValues(alpha: 0.16),
                            Colors.transparent,
                          ],
                        ),
                        boxShadow: glowShadow(color, blur: 36, spread: 1),
                      ),
                    ),
                    // background track
                    SizedBox.square(
                      dimension: size,
                      child: CircularProgressIndicator(
                        value: 1,
                        strokeWidth: 14,
                        color: kBorder.withValues(alpha: 0.42),
                        backgroundColor: Colors.transparent,
                      ),
                    ),
                    // animated value arc
                    SizedBox.square(
                      dimension: size,
                      child: CircularProgressIndicator(
                        value: animValue,
                        strokeWidth: 14,
                        color: color,
                        backgroundColor: Colors.transparent,
                        strokeCap: StrokeCap.round,
                      ),
                    ),
                    // inner content
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          clamped.toStringAsFixed(0),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: size * 0.32,
                            fontWeight: FontWeight.w900,
                            color: kTextPrimary,
                            height: 1.0,
                          ),
                        ),
                        const SizedBox(height: kSpacingXs),
                        Text(
                          'درجة الأمان',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: kLabel(color: kTextSecondary),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
