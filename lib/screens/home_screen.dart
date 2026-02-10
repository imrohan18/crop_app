import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/app_localizations.dart';
import '../providers/user_provider.dart';
import 'profile_screen.dart';
import 'soil_input_screen.dart';
import 'market_screen.dart';
import 'settings_screen.dart';
import 'weather_screen.dart';
import '../widgets/agri_card.dart';
import '../widgets/agri_scaffold.dart';
import '../widgets/hover_scale.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const SoilInputPage(),
    const HomeDashboardPage(),
    const MarketScreen(), // Market is now a main tab
    const ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onItemTapped,
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.science_outlined),
            selectedIcon: Icon(Icons.science_rounded),
            label: l10n.soilAnalysis,
          ),
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: l10n.home,
          ),
          NavigationDestination(
            icon: Icon(Icons.storefront_outlined),
            selectedIcon: Icon(Icons.storefront),
            label: l10n.market,
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: l10n.profile,
          ),
        ],
      ),
    );
  }
}

class HomeDashboardPage extends StatelessWidget {
  const HomeDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final user = context.watch<UserProvider>();

    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? l10n.goodMorning
        : hour < 17
            ? l10n.goodAfternoon
            : l10n.goodEvening;

    final dateLabel = DateFormat('EEEE, d MMMM', Localizations.localeOf(context).toLanguageTag())
        .format(DateTime.now());

    return AgriScaffold(
      title: l10n.home,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AgriCard(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  height: 52,
                  width: 52,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withAlpha(16),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: theme.colorScheme.primary.withAlpha(50)),
                  ),
                  alignment: Alignment.center,
                  child: Icon(Icons.agriculture_rounded, color: theme.colorScheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "$greeting, ${user.username ?? "Farmer"}",
                        style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 4),
                      Text(dateLabel, style: theme.textTheme.bodyLarge),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            "Start here",
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          HoverScale(
            child: AgriCard(
              padding: const EdgeInsets.all(18),
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  height: 46,
                  width: 46,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withAlpha(16),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: theme.colorScheme.primary.withAlpha(50)),
                  ),
                  child: const Icon(Icons.science_rounded),
                ),
                title: Text(
                  "Soil Analysis & Top 3 Crops",
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                ),
                subtitle: const Text("Enter your values and get deficiency insights."),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SoilInputPage()));
                },
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            "Features",
            style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.12,
            children: [
              _FeatureTile(
                title: l10n.weather,
                subtitle: l10n.weatherForecast,
                icon: Icons.cloud_rounded,
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const WeatherScreen()));
                },
              ),
              _FeatureTile(
                title: l10n.market,
                subtitle: l10n.marketPrices,
                icon: Icons.storefront_rounded,
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const MarketScreen()));
                },
              ),
              _FeatureTile(
                title: "Crop Library",
                subtitle: "Basics and ideal ranges",
                icon: Icons.menu_book_rounded,
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CropLibraryScreen()));
                },
              ),
              _FeatureTile(
                title: "Fertilizer Guide",
                subtitle: "Organic + NPK tips",
                icon: Icons.spa_rounded,
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const FertilizerGuideScreen()));
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          HoverScale(
            child: AgriCard(
              child: ListTile(
                leading: const Icon(Icons.settings_rounded),
                title: Text(l10n.settings),
                subtitle: const Text("Language, theme, reduce motion"),
                trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16),
                onTap: () {
                  Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _FeatureTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return HoverScale(
      child: GestureDetector(
        onTap: onTap,
        child: AgriCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withAlpha(16),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: theme.colorScheme.primary.withAlpha(50)),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: theme.colorScheme.primary),
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              Row(
                children: [
                  Text("Open", style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.primary)),
                  const SizedBox(width: 6),
                  Icon(Icons.arrow_forward_rounded, size: 18, color: theme.colorScheme.primary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CropLibraryScreen extends StatelessWidget {
  const CropLibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AgriScaffold(
      title: "Crop Library",
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AgriCard(
            padding: const EdgeInsets.all(18),
            child: Text(
              "Quick reference for common crops and what they generally prefer.",
              style: theme.textTheme.bodyLarge,
            ),
          ),
          const SizedBox(height: 14),
          ...const [
            _CropInfoTile(name: "Rice", notes: "Prefers high humidity and moisture; slightly acidic to neutral pH."),
            _CropInfoTile(name: "Wheat", notes: "Cooler temperature range; moderate moisture."),
            _CropInfoTile(name: "Maize (Corn)", notes: "Moderate humidity; neutral pH range."),
            _CropInfoTile(name: "Cotton", notes: "Warm temperatures; moderate moisture."),
            _CropInfoTile(name: "Sugarcane", notes: "High nutrients (K) and good moisture; warm climate."),
          ].map(
            (w) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: w,
            ),
          ),
        ],
      ),
    );
  }
}

class _CropInfoTile extends StatelessWidget {
  final String name;
  final String notes;

  const _CropInfoTile({required this.name, required this.notes});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AgriCard(
      child: ListTile(
        leading: const Icon(Icons.local_florist_rounded),
        title: Text(name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
        subtitle: Text(notes),
      ),
    );
  }
}

class FertilizerGuideScreen extends StatelessWidget {
  const FertilizerGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AgriScaffold(
      title: "Fertilizer Guide",
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AgriCard(
            padding: const EdgeInsets.all(18),
            child: Text(
              "Use your soil deficiency analysis first. Apply inputs gradually and re-test when possible.",
              style: theme.textTheme.bodyLarge,
            ),
          ),
          const SizedBox(height: 14),
          AgriCard(
            child: Column(
              children: const [
                ListTile(
                  leading: Icon(Icons.bubble_chart_rounded),
                  title: Text("Low Nitrogen (N)"),
                  subtitle: Text("Compost, farmyard manure, green manure; split doses help."),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.scatter_plot_rounded),
                  title: Text("Low Phosphorus (P)"),
                  subtitle: Text("Rock phosphate, bone meal; apply near root zone."),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.grain_rounded),
                  title: Text("Low Potassium (K)"),
                  subtitle: Text("Wood ash (carefully), compost, potassium-rich organic mixes."),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.science_rounded),
                  title: Text("pH issues"),
                  subtitle: Text("Acidic soil: lime; alkaline soil: organic matter + gypsum guidance."),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

