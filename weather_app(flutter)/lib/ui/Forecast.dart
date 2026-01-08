import 'package:flutter/material.dart';
import '../app_localizations.dart';
import '../providers/theme_provider.dart';
import '../providers/weather_provider.dart';

class Forecast extends StatelessWidget {
  final WeatherProvider provider;
  final AppLocalizations localizations;
  final ThemeProvider themeProvider;

  const Forecast({
    Key? key, // Added Key for best practice
    required this.localizations,
    required this.provider,
    required this.themeProvider,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final day = provider.dailyForecast;

    // 1. Safety check: If data is completely missing, hide the widget
    if (day == null) {
      return const SizedBox.shrink(); 
    }

    final List<dynamic>? dates = day['time'];
    final List<dynamic>? maxTemps = day['temperature_2m_max'];
    final List<dynamic>? minTemps = day['temperature_2m_min'];

    // 2. Safety check: If arrays are empty or null, show message
    if (dates == null || maxTemps == null || minTemps == null || dates.isEmpty) {
      return const Center(child: Text('No forecast data'));
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: dates.length,
      itemBuilder: (context, index) {
        final String dateString = dates[index] as String;
        final DateTime date = DateTime.parse(dateString);
        final String dayName = _getDayName(date.weekday, localizations);
        final String maxTemp = (maxTemps[index] as num).toStringAsFixed(0);
        final String minTemp = (minTemps[index] as num).toStringAsFixed(0);

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: ListTile(
            // --- UPDATED COLOR LOGIC ---
            tileColor: themeProvider.forecastColor, 
            
            // Text color changes to white so it's visible on dark backgrounds
            textColor: Colors.white, 
            iconColor: Colors.white,
            
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            leading: const Icon(Icons.wb_sunny),
            title: Text(dayName, style: const TextStyle(fontWeight: FontWeight.bold)),
            trailing: Text('$maxTemp° / $minTemp°'),
          ),
        );
      },
    );
  }

  String _getDayName(int weekday, AppLocalizations localizations) {
    switch (weekday) {
      case 1: return localizations.translate('dayMon');
      case 2: return localizations.translate('dayTue');
      case 3: return localizations.translate('dayWed');
      case 4: return localizations.translate('dayThu');
      case 5: return localizations.translate('dayFri');
      case 6: return localizations.translate('daySat');
      case 7: return localizations.translate('daySun');
      default: return '';
    }
  }
}