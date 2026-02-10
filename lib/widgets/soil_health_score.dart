import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../design/agri_palette.dart';
import '../design/agri_motion.dart';
import '../providers/motion_provider.dart';

class SoilHealthScore extends StatefulWidget {
  final double score0to100;

  const SoilHealthScore({super.key, required this.score0to100});

  @override
  State<SoilHealthScore> createState() => _SoilHealthScoreState();
}

class _SoilHealthScoreState extends State<SoilHealthScore> with SingleTickerProviderStateMixin {
  late final AnimationController _glow;

  @override
  void initState() {
    super.initState();
    _glow = AnimationController(vsync: this, duration: AgriMotion.pulse)..repeat(reverse: true);
  }

  @override
  void dispose() {
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = AgriMotion.reduced(context) || context.watch<MotionProvider>().reduceMotion;
    final theme = Theme.of(context);
    final score = widget.score0to100.clamp(0.0, 100.0).toDouble();
    final progress = score / 100;

    final needsGlow = score < 50;

    return AnimatedBuilder(
      animation: _glow,
      builder: (context, child) {
        final glowT = reduced ? 0 : _glow.value;
        final glow = needsGlow ? (6.0 + (10.0 * glowT)) : 0.0;
        final glowColor = needsGlow ? AgriPalette.danger.withAlpha(70) : Colors.transparent;

        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              if (needsGlow)
                BoxShadow(
                  color: glowColor,
                  blurRadius: glow,
                  spreadRadius: glow / 2,
                ),
            ],
          ),
          child: Column(
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: progress),
                duration: AgriMotion.maybe(const Duration(milliseconds: 900), reduced: reduced),
                curve: AgriMotion.easeOut,
                builder: (context, v, _) {
                  return CustomPaint(
                    painter: _ScoreRingPainter(value: v),
                    child: SizedBox(
                      height: 132,
                      width: 132,
                      child: Center(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: score),
                          duration: AgriMotion.maybe(const Duration(milliseconds: 1100), reduced: reduced),
                          curve: AgriMotion.easeOut,
                          builder: (context, val, _) {
                            return Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  "${val.round()}",
                                  style: theme.textTheme.displayMedium?.copyWith(fontWeight: FontWeight.w900),
                                ),
                                Text(
                                  "Score",
                                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withAlpha(170)),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),
              Text(
                score >= 70
                    ? "Healthy soil"
                    : score >= 50
                        ? "Moderate soil"
                        : "Needs improvement",
                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ScoreRingPainter extends CustomPainter {
  final double value;

  _ScoreRingPainter({required this.value});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2;

    final backgroundPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round
      ..color = Colors.black.withAlpha(20);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - 8),
      -pi / 2,
      2 * pi,
      false,
      backgroundPaint,
    );

    final gradient = SweepGradient(
      startAngle: -pi / 2,
      endAngle: (2 * pi) - (pi / 2),
      colors: const [
        AgriPalette.danger,
        AgriPalette.warning,
        AgriPalette.success,
      ],
    );

    final foregroundPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round
      ..shader = gradient.createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius - 8),
      -pi / 2,
      (2 * pi) * value.clamp(0, 1),
      false,
      foregroundPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ScoreRingPainter oldDelegate) => oldDelegate.value != value;
}
