import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../design/agri_motion.dart';
import '../providers/motion_provider.dart';
import 'agri_card.dart';

class AgriSlider extends StatelessWidget {
  final String label;
  final String unit;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;
  final IconData icon;

  const AgriSlider({
    super.key,
    required this.label,
    required this.unit,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reduced = AgriMotion.reduced(context) || context.watch<MotionProvider>().reduceMotion;

    final display = value.toStringAsFixed(value % 1 == 0 ? 0 : 1);

    return AgriCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withAlpha(20),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: theme.colorScheme.primary.withAlpha(35)),
                ),
                child: Icon(icon, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              AnimatedSwitcher(
                duration: AgriMotion.maybe(AgriMotion.slider, reduced: reduced),
                switchInCurve: AgriMotion.easeOut,
                switchOutCurve: AgriMotion.easeOut,
                child: Container(
                  key: ValueKey(display),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withAlpha(18),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: theme.colorScheme.primary.withAlpha(35)),
                  ),
                  child: Text(
                    "$display $unit",
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 6,
              overlayShape: SliderComponentShape.noOverlay,
              activeTrackColor: theme.colorScheme.primary,
              inactiveTrackColor: theme.colorScheme.primary.withAlpha(35),
              thumbColor: theme.colorScheme.primary,
              valueIndicatorColor: theme.colorScheme.primary,
              valueIndicatorTextStyle: theme.textTheme.bodySmall?.copyWith(color: Colors.white),
            ),
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              divisions: divisions,
              label: "$display $unit",
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}
