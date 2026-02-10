import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../design/agri_motion.dart';
import '../design/agri_palette.dart';
import '../providers/motion_provider.dart';
import 'agri_card.dart';

class GrowingPlantLoader extends StatefulWidget {
  final ValueListenable<double>? progress;

  const GrowingPlantLoader({super.key, this.progress});

  @override
  State<GrowingPlantLoader> createState() => _GrowingPlantLoaderState();
}

class _GrowingPlantLoaderState extends State<GrowingPlantLoader> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reduced = AgriMotion.reduced(context) || context.watch<MotionProvider>().reduceMotion;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: AgriCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: _controller,
                builder: (context, child) {
                  final t = reduced ? 1.0 : Curves.easeInOut.transform(_controller.value);
                  final stem = 28 + (48 * t);
                  final leafScale = 0.65 + (0.45 * t);

                  return SizedBox(
                    height: 120,
                    child: Stack(
                      alignment: Alignment.bottomCenter,
                      children: [
                        Container(
                          height: 26,
                          width: 140,
                          decoration: BoxDecoration(
                            color: AgriPalette.earth600.withAlpha(60),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: AgriPalette.earth700.withAlpha(80)),
                          ),
                        ),
                        Positioned(
                          bottom: 18,
                          child: Container(
                            height: stem,
                            width: 10,
                            decoration: BoxDecoration(
                              color: AgriPalette.green800,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 18 + (stem * 0.65),
                          left: 0,
                          right: 0,
                          child: Transform.scale(
                            scale: leafScale,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Transform.rotate(
                                  angle: -0.6,
                                  child: Icon(Icons.eco_rounded, color: AgriPalette.green500, size: 34),
                                ),
                                const SizedBox(width: 8),
                                Transform.rotate(
                                  angle: 0.6,
                                  child: Icon(Icons.eco_rounded, color: AgriPalette.green300, size: 34),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              Text(
                "Analyzing soil and matching crops…",
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              if (widget.progress == null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: null,
                    minHeight: 8,
                    backgroundColor: theme.colorScheme.primary.withAlpha(20),
                    valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
                  ),
                )
              else
                ValueListenableBuilder<double>(
                  valueListenable: widget.progress!,
                  builder: (context, value, _) {
                    final v = value.clamp(0.0, 1.0).toDouble();
                    return Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: v,
                            minHeight: 8,
                            backgroundColor: theme.colorScheme.primary.withAlpha(20),
                            valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
                          ),
                        ),
                        const SizedBox(height: 10),
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: v),
                          duration: AgriMotion.maybe(const Duration(milliseconds: 400), reduced: reduced),
                          curve: AgriMotion.easeOut,
                          builder: (context, val, _) {
                            return Text(
                              "${(val * 100).round()}%",
                              style: theme.textTheme.bodyLarge?.copyWith(color: theme.colorScheme.primary),
                            );
                          },
                        ),
                      ],
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
