import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/locale_provider.dart';
import '../providers/theme_provider.dart';
import '../l10n/app_localizations.dart';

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
    final isDark = themeProvider.themeMode == ThemeMode.dark;

    final selectedLanguageCode = localeProvider.locale?.languageCode;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.language),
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
          SwitchListTile(
            title: Text(l10n.darkMode),
            value: isDark,
            onChanged: (val) {
              themeProvider.toggleTheme(val);
            },
          ),
          SwitchListTile(
            title: Text(l10n.notifications),
            value: _notificationsEnabled,
            onChanged: (val) {
              setState(() {
                _notificationsEnabled = val;
              });
            },
          ),
          ListTile(
            leading: const Icon(Icons.info),
            title: Text(l10n.about),
            subtitle: const Text('Version 1.0.0'),
          ),
          const ListTile(
            leading: Icon(Icons.privacy_tip),
            title: Text('Privacy Policy'),
          ),
        ],
      ),
    );
  }
}
