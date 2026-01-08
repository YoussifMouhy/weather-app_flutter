import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../app_localizations.dart';
import '../providers/theme_provider.dart';
import '../providers/locale_provider.dart';
import '../providers/weather_provider.dart';

class SettingsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final localeProvider = Provider.of<LocaleProvider>(context);
    final weatherProvider = Provider.of<WeatherProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text(localizations.translate('settings'))),
      body: ListView(
        children: [
          ListTile(
            title: Text(localizations.translate('theme')),
            trailing: Switch(
              value: themeProvider.isDark,
              onChanged: (value) => themeProvider.toggleTheme(value),
            ),
          ),
          ListTile(
            title: Text(localizations.translate('language')),
            trailing: DropdownButton<Locale>(
              value: localeProvider.locale,
              items: const [
                DropdownMenuItem(value: Locale('en', 'US'), child: Text('US English')),
                DropdownMenuItem(value: Locale('ar'), child: Text('العربية')),
              ],
              onChanged: (locale) => localeProvider.setLocale(locale!),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(localizations.translate('savedLocations'), style: const TextStyle(fontSize: 18)),
          ),
          ...weatherProvider.savedLocations.map((loc) => ListTile(
            title: Text(loc),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => weatherProvider.removeLocation(loc),
            ),
          )),
          ListTile(
            title: Text(localizations.translate('addLocation')),
            onTap: () {
              // Placeholder: In real app, open search or dialog
              weatherProvider.addLocation('New Location');
            },
          ),
        ],
      ),
    );
  }
}