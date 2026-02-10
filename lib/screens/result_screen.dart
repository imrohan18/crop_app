import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import '../design/agri_motion.dart';
import '../providers/motion_provider.dart';
import '../services/soil_analysis_service.dart';
import '../widgets/agri_card.dart';
import '../widgets/agri_scaffold.dart';
import '../widgets/flip_crop_card.dart';
import '../widgets/nutrient_comparison_bar.dart';
import '../widgets/soil_health_score.dart';

class ResultPage extends StatelessWidget {
  final SoilAnalysisResult result;

  const ResultPage({super.key, required this.result});

  double _adequacyPct(SoilIssue i) {
    if (i.value <= 0) return 0;
    if (i.value < i.ideal.min) return (i.value / i.ideal.min) * 100;
    if (i.value > i.ideal.max) return (i.ideal.max / i.value) * 100;
    return 100;
  }

  double _cropPercent(CropSuitability s) {
    final idealCount = s.issues.where((i) => i.status == 'Ideal').length;
    return ((idealCount / s.issues.length) * 100).clamp(0, 100);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final top = result.topCrops;
    final issues = result.overallIssues;
    final reduced = AgriMotion.reduced(context) || context.watch<MotionProvider>().reduceMotion;

    final primaryCrop = top.isEmpty ? null : top.first.crop.crop;
    final score = top.isEmpty ? 0.0 : _cropPercent(top.first);
    final critical = issues.where((i) => _adequacyPct(i) < 30).toList();

    final cards = List.generate(top.length, (index) {
      final card = FlipCropCard(rank: index + 1, suitability: top[index]);
      if (reduced) return card;

      return card
          .animate(delay: (AgriMotion.stagger.inMilliseconds * index).ms)
          .fadeIn(duration: AgriMotion.fade, curve: AgriMotion.easeOut)
          .slideY(begin: 0.18, end: 0, duration: const Duration(milliseconds: 560), curve: Curves.easeOutBack);
    });

    return AgriScaffold(
      title: "Results",
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AgriCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                SoilHealthScore(score0to100: score),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        primaryCrop == null ? "Soil vs ideal" : "Soil vs ideal (for $primaryCrop)",
                        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        critical.isEmpty
                            ? "No critical deficiencies detected. Review the comparison bars for fine tuning."
                            : "Critical items need attention now: ${critical.take(3).map((i) => i.parameter).join(", ")}.",
                        style: theme.textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Text(
            "Soil Deficiency Analysis",
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          ...issues.map(
            (i) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: NutrientComparisonBar(issue: i),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "Top 3 Crop Recommendations",
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          ...cards.map(
            (w) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: w,
            ),
          ),
          const SizedBox(height: 6),
          AgriCard(
            padding: const EdgeInsets.all(16),
            child: Text(
              reduced
                  ? "Reduced motion is enabled. Turn it off in Settings for full animations."
                  : "Tip: Hover or tap a crop card to flip for details.",
              style: theme.textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}
