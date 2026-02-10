import 'package:flutter/material.dart';
import '../services/soil_analysis_service.dart';

class ResultPage extends StatelessWidget {
  final SoilAnalysisResult result;

  const ResultPage({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final top = result.topCrops;
    final issues = result.overallIssues.where((i) => i.status != 'Ideal').toList();

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(title: const Text("Soil Analysis Result")),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            "Top 3 Recommended Crops",
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          ...List.generate(top.length, (index) {
            final c = top[index];
            return _TopCropCard(rank: index + 1, suitability: c);
          }),
          const SizedBox(height: 18),
          Text(
            "Soil Deficiencies / Excess",
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          if (issues.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withAlpha(18),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: theme.colorScheme.primary.withAlpha(35)),
              ),
              child: Text(
                "Your soil values look close to ideal for ${top.first.crop.crop}.",
                style: theme.textTheme.bodyLarge,
              ),
            )
          else
            ...issues.map((i) => _IssueTile(issue: i)),
          const SizedBox(height: 18),
          Text(
            "Why these crops?",
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          ...top.map((c) => _CropExplanationTile(suitability: c)),
        ],
      ),
    );
  }
}

class _TopCropCard extends StatelessWidget {
  final int rank;
  final CropSuitability suitability;

  const _TopCropCard({required this.rank, required this.suitability});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final idealCount = suitability.issues.where((i) => i.status == 'Ideal').length;
    final percent = ((idealCount / suitability.issues.length) * 100).round();

    final highlight = switch (rank) {
      1 => const Color(0xFF16A34A),
      2 => const Color(0xFF0EA5E9),
      _ => const Color(0xFFF59E0B),
    };

    final keyReasons = suitability.issues
        .where((i) => i.status == 'Ideal')
        .take(3)
        .map((i) => i.parameter)
        .toList();

    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 40,
              width: 40,
              decoration: BoxDecoration(
                color: highlight.withAlpha(30),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: highlight.withAlpha(80)),
              ),
              alignment: Alignment.center,
              child: Text(
                '$rank',
                style: theme.textTheme.titleLarge?.copyWith(color: highlight, fontWeight: FontWeight.w800),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    suitability.crop.crop,
                    style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Suitability: $percent%",
                    style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.primary),
                  ),
                  if (keyReasons.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: keyReasons
                          .map(
                            (r) => Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.black.withAlpha(10),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: Colors.black.withAlpha(18)),
                              ),
                              child: Text(r, style: theme.textTheme.bodySmall),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IssueTile extends StatelessWidget {
  final SoilIssue issue;

  const _IssueTile({required this.issue});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLow = issue.status == 'Low';
    final color = isLow ? const Color(0xFFDC2626) : const Color(0xFFF59E0B);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withAlpha(18),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withAlpha(60)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(isLow ? Icons.trending_down_rounded : Icons.trending_up_rounded, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${issue.parameter} is ${issue.status}",
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  "Your value: ${issue.value} | Ideal: ${issue.ideal.min}–${issue.ideal.max}",
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CropExplanationTile extends StatelessWidget {
  final CropSuitability suitability;

  const _CropExplanationTile({required this.suitability});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nonIdeal = suitability.issues.where((i) => i.status != 'Ideal').toList();
    final ideal = suitability.issues.where((i) => i.status == 'Ideal').toList();

    String summary() {
      if (nonIdeal.isEmpty) return "All main parameters are in the ideal range.";
      final top = nonIdeal.take(2).map((i) => "${i.parameter} is ${i.status.toLowerCase()}").join(", ");
      return "Mostly suitable; adjust: $top.";
    }

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ExpansionTile(
        title: Text(
          suitability.crop.crop,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        subtitle: Text(summary()),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        children: [
          if (ideal.isNotEmpty) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: Text("In ideal range", style: theme.textTheme.titleSmall),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ideal
                  .take(6)
                  .map(
                    (i) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF16A34A).withAlpha(18),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: const Color(0xFF16A34A).withAlpha(60)),
                      ),
                      child: Text(i.parameter, style: theme.textTheme.bodySmall),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 14),
          ],
          if (nonIdeal.isNotEmpty) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: Text("Needs adjustment", style: theme.textTheme.titleSmall),
            ),
            const SizedBox(height: 6),
            ...nonIdeal.map(
              (i) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Icon(
                      i.status == 'Low' ? Icons.remove_circle_outline : Icons.add_circle_outline,
                      size: 18,
                      color: i.status == 'Low' ? const Color(0xFFDC2626) : const Color(0xFFF59E0B),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "${i.parameter}: ${i.value} (ideal ${i.ideal.min}–${i.ideal.max})",
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
