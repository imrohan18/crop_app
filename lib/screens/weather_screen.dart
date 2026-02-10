import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../l10n/app_localizations.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _bgController;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(vsync: this, duration: const Duration(seconds: 14))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final localeName = Localizations.localeOf(context).toLanguageTag();

    final now = DateTime.now();
    final currentTempC = 28;
    final currentHumidityPct = 65;
    final currentWindKmh = 12;
    final currentRainPct = 10;

    final forecast = List.generate(7, (i) {
      final date = now.add(Duration(days: i + 1));
      final isCloudy = i % 3 == 0;
      return _ForecastDay(
        date: date,
        highC: currentTempC - i,
        lowC: math.max(18, currentTempC - i - 6),
        condition: isCloudy ? _WeatherCondition.cloudy : _WeatherCondition.sunny,
      );
    });

    return Scaffold(
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: _bgController,
            builder: (context, child) {
              final t = Curves.easeInOut.transform(_bgController.value);
              final c1 = Color.lerp(const Color(0xFF0B3D91), const Color(0xFF3B82F6), t)!;
              final c2 = Color.lerp(const Color(0xFF1E40AF), const Color(0xFF06B6D4), t)!;
              final c3 = Color.lerp(const Color(0xFF0EA5E9), const Color(0xFF7C3AED), t)!;

              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [c1, c2, c3],
                  ),
                ),
              );
            },
          ),
          SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverAppBar(
                  pinned: true,
                  backgroundColor: Colors.transparent,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  centerTitle: true,
                  leading: IconButton(
                    icon: const Icon(Icons.arrow_back),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                  title: Text(l10n.weatherForecast),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  sliver: SliverToBoxAdapter(
                    child: Hero(
                      tag: 'weather-card',
                      child: _GlassCard(
                        borderRadius: 28,
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  _WeatherIcon(condition: _WeatherCondition.sunny).animate(
                                    onPlay: (controller) => controller.repeat(),
                                  ).rotate(
                                    duration: const Duration(seconds: 6),
                                    begin: 0,
                                    end: 1,
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '$currentTempC°C',
                                          style: theme.textTheme.displayMedium?.copyWith(
                                            color: Colors.white,
                                            height: 1.0,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          l10n.sunny,
                                          style: theme.textTheme.titleLarge?.copyWith(
                                            color: Colors.white.withAlpha(230),
                                          ),
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          DateFormat('EEEE, d MMM', localeName).format(now),
                                          style: theme.textTheme.bodyMedium?.copyWith(
                                            color: Colors.white.withAlpha(217),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 18),
                              Row(
                                children: [
                                  Expanded(
                                    child: _MetricTile(
                                      icon: Icons.water_drop_rounded,
                                      label: l10n.humidity,
                                      value: '$currentHumidityPct%',
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _MetricTile(
                                      icon: Icons.air_rounded,
                                      label: l10n.windSpeed,
                                      value: '$currentWindKmh km/h',
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: _MetricTile(
                                      icon: Icons.umbrella_rounded,
                                      label: l10n.rainChance,
                                      value: '$currentRainPct%',
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                        .animate()
                        .fadeIn(duration: const Duration(milliseconds: 450))
                        .slideY(begin: 0.06, end: 0, curve: Curves.easeOutCubic),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      l10n.sevenDayForecast,
                      style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white),
                    )
                        .animate()
                        .fadeIn(duration: const Duration(milliseconds: 350), delay: 150.ms)
                        .slideX(begin: -0.02, end: 0),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final day = forecast[index];
                        final isCloudy = day.condition == _WeatherCondition.cloudy;
                        final icon = isCloudy ? Icons.cloud_rounded : Icons.wb_sunny_rounded;
                        final iconColor = isCloudy ? Colors.white.withAlpha(217) : Colors.amber;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _GlassCard(
                            borderRadius: 22,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                              child: Row(
                                children: [
                                  Icon(icon, color: iconColor, size: 24),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      DateFormat('EEEE', localeName).format(day.date),
                                      style: theme.textTheme.titleMedium?.copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  _TempPill(
                                    highC: day.highC,
                                    lowC: day.lowC,
                                  ),
                                ],
                              ),
                            ),
                          )
                              .animate()
                              .fadeIn(duration: const Duration(milliseconds: 320), delay: (140 + index * 70).ms)
                              .slideY(begin: 0.08, end: 0, curve: Curves.easeOutCubic),
                        );
                      },
                      childCount: forecast.length,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

enum _WeatherCondition { sunny, cloudy }

class _ForecastDay {
  final DateTime date;
  final int highC;
  final int lowC;
  final _WeatherCondition condition;

  const _ForecastDay({
    required this.date,
    required this.highC,
    required this.lowC,
    required this.condition,
  });
}

class _GlassCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;

  const _GlassCard({
    required this.child,
    required this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: Colors.white.withAlpha(46)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withAlpha(56),
                Colors.white.withAlpha(26),
              ],
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _WeatherIcon extends StatelessWidget {
  final _WeatherCondition condition;

  const _WeatherIcon({required this.condition});

  @override
  Widget build(BuildContext context) {
    final icon = condition == _WeatherCondition.cloudy ? Icons.cloud_rounded : Icons.wb_sunny_rounded;
    final color = condition == _WeatherCondition.cloudy ? Colors.white.withAlpha(230) : Colors.amber;

    return Container(
      height: 70,
      width: 70,
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(36),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withAlpha(46)),
      ),
      alignment: Alignment.center,
      child: Icon(icon, color: color, size: 38),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _MetricTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(31),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withAlpha(41)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white.withAlpha(230), size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.white.withAlpha(217),
            ),
          ),
        ],
      ),
    );
  }
}

class _TempPill extends StatelessWidget {
  final int highC;
  final int lowC;

  const _TempPill({required this.highC, required this.lowC});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(31),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withAlpha(41)),
      ),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '$highC°',
              style: theme.textTheme.titleMedium?.copyWith(color: Colors.white),
            ),
            TextSpan(
              text: '  ',
              style: theme.textTheme.titleMedium?.copyWith(color: Colors.white),
            ),
            TextSpan(
              text: '$lowC°',
              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white.withAlpha(217)),
            ),
          ],
        ),
      ),
    );
  }
}
