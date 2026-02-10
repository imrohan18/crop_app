import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../design/agri_motion.dart';
import '../design/agri_palette.dart';
import '../providers/motion_provider.dart';
import '../services/soil_analysis_service.dart';

class NutrientComparisonBar extends StatefulWidget {
  final SoilIssue issue;

  const NutrientComparisonBar({super.key, required this.issue});

  @override
  State<NutrientComparisonBar> createState() => _NutrientComparisonBarState();
}

class _NutrientComparisonBarState extends State<NutrientComparisonBar> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: AgriMotion.pulse)..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  double _adequacyPct(SoilIssue i) {
    if (i.value <= 0) return 0;
    if (i.value < i.ideal.min) return (i.value / i.ideal.min) * 100;
    if (i.value > i.ideal.max) return (i.ideal.max / i.value) * 100;
    return 100;
  }

  Color _levelColor(double pct) {
    if (pct < 30) return AgriPalette.danger;
    if (pct < 60) return AgriPalette.warning;
    return AgriPalette.success;
  }

  @override
  Widget build(BuildContext context) {
    final reduced = AgriMotion.reduced(context) || context.watch<MotionProvider>().reduceMotion;
    final theme = Theme.of(context);

    final pct = _adequacyPct(widget.issue).clamp(0.0, 100.0).toDouble();
    final color = _levelColor(pct);
    final critical = pct < 30;

    final baseMax = widget.issue.ideal.max <= 0 ? 1.0 : widget.issue.ideal.max;
    final currentFactor = (widget.issue.value / baseMax).clamp(0.0, 1.6).toDouble();
    final idealMinFactor = (widget.issue.ideal.min / baseMax).clamp(0.0, 1.0).toDouble();
    final idealMaxFactor = (widget.issue.ideal.max / baseMax).clamp(0.0, 1.0).toDouble();

    final tooltip = "Your value: ${widget.issue.value}\nIdeal: ${widget.issue.ideal.min}–${widget.issue.ideal.max}\nAdequacy: ${pct.round()}%";

    return Tooltip(
      message: tooltip,
      waitDuration: const Duration(milliseconds: 250),
      child: AnimatedBuilder(
        animation: _pulse,
        builder: (context, child) {
          final pulseT = (reduced || !critical) ? 0 : _pulse.value;
          final glow = critical ? (6.0 + (10.0 * pulseT)) : 0.0;
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: color.withAlpha(10),
              border: Border.all(color: color.withAlpha(50)),
              boxShadow: [
                if (critical)
                  BoxShadow(
                    color: color.withAlpha(70),
                    blurRadius: glow,
                    spreadRadius: glow / 3,
                  ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.issue.parameter,
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w900),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: color.withAlpha(18),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: color.withAlpha(50)),
                      ),
                      child: Text(
                        "${pct.round()}%",
                        style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final w = constraints.maxWidth;
                    final idealLeft = w * idealMinFactor;
                    final idealWidth = (w * (idealMaxFactor - idealMinFactor)).clamp(0.0, w).toDouble();
                    final currentWidth = (w * currentFactor).clamp(0.0, w).toDouble();

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          children: [
                            Container(
                              height: 12,
                              width: w,
                              decoration: BoxDecoration(
                                color: Colors.black.withAlpha(10),
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                            AnimatedContainer(
                              duration: AgriMotion.maybe(AgriMotion.bars, reduced: reduced),
                              curve: AgriMotion.easeOut,
                              height: 12,
                              width: currentWidth,
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                            Positioned(
                              left: idealLeft,
                              child: AnimatedContainer(
                                duration: AgriMotion.maybe(AgriMotion.bars, reduced: reduced),
                                curve: AgriMotion.easeOut,
                                height: 12,
                                width: idealWidth,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary.withAlpha(20),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(color: theme.colorScheme.primary.withAlpha(50)),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Current: ${widget.issue.value}    Ideal: ${widget.issue.ideal.min}–${widget.issue.ideal.max}",
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
