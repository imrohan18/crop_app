import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';
import '../providers/motion_provider.dart';
import '../providers/theme_provider.dart';
import '../l10n/app_localizations.dart';
import '../widgets/agri_card.dart';
import '../widgets/agri_scaffold.dart';
import '../widgets/hover_scale.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final themeProvider = Provider.of<ThemeProvider>(context);
    final localeProvider = Provider.of<LocaleProvider>(context);
    final motionProvider = Provider.of<MotionProvider>(context);
    final isDark = themeProvider.themeMode == ThemeMode.dark;

    final selectedLanguageCode = localeProvider.locale?.languageCode;

    return AgriScaffold(
      title: l10n.settings,
      body: Column(
        children: [
          AgriCard(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.language_rounded),
                  title: Text(l10n.language),
                  subtitle: DropdownButtonHideUnderline(
                    child: DropdownButton<String?>(
                      value: selectedLanguageCode,
                      isExpanded: true,
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text(l10n.systemDefault),
                        ),
                        DropdownMenuItem<String?>(
                          value: 'en',
                          child: Text(l10n.languageEnglish),
                        ),
                        DropdownMenuItem<String?>(
                          value: 'hi',
                          child: Text(l10n.languageHindi),
                        ),
                        DropdownMenuItem<String?>(
                          value: 'mr',
                          child: Text(l10n.languageMarathi),
                        ),
                      ],
                      onChanged: (code) {
                        localeProvider.setLocale(code == null ? null : Locale(code));
                      },
                    ),
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_rounded),
                  title: Text(l10n.darkMode),
                  value: isDark,
                  onChanged: (val) {
                    themeProvider.toggleTheme(val);
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.motion_photos_on_rounded),
                  title: const Text("Reduce motion"),
                  value: motionProvider.reduceMotion,
                  onChanged: (val) {
                    motionProvider.setReduceMotion(val);
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_active_rounded),
                  title: Text(l10n.notifications),
                  value: _notificationsEnabled,
                  onChanged: (val) {
                    setState(() {
                      _notificationsEnabled = val;
                    });
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          HoverScale(
            child: AgriCard(
              child: ListTile(
                leading: const Icon(Icons.info_rounded),
                title: Text(l10n.about),
                subtitle: const Text('Version 1.0.0'),
              ),
            ),
          ),
          const SizedBox(height: 14),
          HoverScale(
            child: const AgriCard(
              child: ListTile(
                leading: Icon(Icons.privacy_tip_rounded),
                title: Text('Privacy Policy'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
