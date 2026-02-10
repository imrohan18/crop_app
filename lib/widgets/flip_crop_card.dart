import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../design/agri_motion.dart';
import '../providers/motion_provider.dart';
import '../services/soil_analysis_service.dart';
import 'agri_card.dart';
import 'hover_scale.dart';

class FlipCropCard extends StatefulWidget {
  final int rank;
  final CropSuitability suitability;

  const FlipCropCard({super.key, required this.rank, required this.suitability});

  @override
  State<FlipCropCard> createState() => _FlipCropCardState();
}

class _FlipCropCardState extends State<FlipCropCard> {
  bool _hovered = false;
  bool _tapped = false;

  @override
  Widget build(BuildContext context) {
    final reduced = AgriMotion.reduced(context) || context.watch<MotionProvider>().reduceMotion;
    final theme = Theme.of(context);

    final idealCount = widget.suitability.issues.where((i) => i.status == 'Ideal').length;
    final percent = ((idealCount / widget.suitability.issues.length) * 100).clamp(0.0, 100.0).toDouble();

    final isFlipped = (_hovered || _tapped) && !reduced;
    final duration = AgriMotion.maybe(const Duration(milliseconds: 420), reduced: reduced);

    final reasons = widget.suitability.issues.where((i) => i.status == 'Ideal').take(3).toList();
    final adjust = widget.suitability.issues.where((i) => i.status != 'Ideal').take(4).toList();

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () => setState(() => _tapped = !_tapped),
        child: HoverScale(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: isFlipped ? 1 : 0),
            duration: duration,
            curve: AgriMotion.easeOut,
            builder: (context, t, child) {
              final angle = pi * t;
              final showBack = angle > (pi / 2);

              return Transform(
                alignment: Alignment.center,
                transform: Matrix4.identity()
                  ..setEntry(3, 2, 0.0014)
                  ..rotateY(angle),
                child: showBack
                    ? Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()..rotateY(pi),
                        child: _BackFace(
                          theme: theme,
                          crop: widget.suitability.crop.crop,
                          rank: widget.rank,
                          reasons: reasons,
                          adjust: adjust,
                        ),
                      )
                    : _FrontFace(
                        theme: theme,
                        crop: widget.suitability.crop.crop,
                        rank: widget.rank,
                        percent: percent,
                      ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FrontFace extends StatelessWidget {
  final ThemeData theme;
  final String crop;
  final int rank;
  final double percent;

  const _FrontFace({
    required this.theme,
    required this.crop,
    required this.rank,
    required this.percent,
  });

  @override
  Widget build(BuildContext context) {
    final color = switch (rank) {
      1 => theme.colorScheme.primary,
      2 => theme.colorScheme.secondary,
      _ => theme.colorScheme.tertiary,
    };

    return AgriCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  color: color.withAlpha(18),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: color.withAlpha(50)),
                ),
                alignment: Alignment.center,
                child: Text(
                  "$rank",
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900, color: color),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  crop,
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
              ),
              _CirclePercent(value: percent / 100),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            "Hover or tap to flip",
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withAlpha(170)),
          ),
          const SizedBox(height: 8),
          Text(
            "Suitability: ${percent.round()}%",
            style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: theme.colorScheme.primary),
          ),
        ],
      ),
    );
  }
}

class _BackFace extends StatelessWidget {
  final ThemeData theme;
  final String crop;
  final int rank;
  final List<SoilIssue> reasons;
  final List<SoilIssue> adjust;

  const _BackFace({
    required this.theme,
    required this.crop,
    required this.rank,
    required this.reasons,
    required this.adjust,
  });

  @override
  Widget build(BuildContext context) {
    return AgriCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            crop,
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          if (reasons.isNotEmpty) ...[
            Text("Strong matches", style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: reasons
                  .map(
                    (i) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withAlpha(18),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: theme.colorScheme.primary.withAlpha(50)),
                      ),
                      child: Text(i.parameter, style: theme.textTheme.bodySmall),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 12),
          ],
          if (adjust.isNotEmpty) ...[
            Text("Adjustments", style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            ...adjust.map(
              (i) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      i.status == 'Low' ? Icons.trending_down_rounded : Icons.trending_up_rounded,
                      size: 18,
                      color: i.status == 'Low' ? const Color(0xFFDC2626) : const Color(0xFFF59E0B),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "${i.parameter}: ${i.status.toLowerCase()} (ideal ${i.ideal.min}–${i.ideal.max})",
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ] else
            Text(
              "All parameters are in the ideal range.",
              style: theme.textTheme.bodyMedium,
            ),
        ],
      ),
    );
  }
}

class _CirclePercent extends StatelessWidget {
  final double value;

  const _CirclePercent({required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final v = value.clamp(0.0, 1.0).toDouble();

    return SizedBox(
      height: 44,
      width: 44,
      child: Stack(
        fit: StackFit.expand,
        children: [
          CircularProgressIndicator(
            value: v,
            strokeWidth: 5,
            backgroundColor: Colors.black.withAlpha(10),
            valueColor: AlwaysStoppedAnimation<Color>(theme.colorScheme.primary),
          ),
          Center(
            child: Text(
              "${(v * 100).round()}",
              style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}
