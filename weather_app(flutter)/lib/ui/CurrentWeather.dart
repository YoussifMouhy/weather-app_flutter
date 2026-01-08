import 'package:flutter/material.dart';
import 'package:weather_app/ui/weatherDetail.dart';
import '../app_localizations.dart';
import '../providers/theme_provider.dart';
import '../providers/weather_provider.dart';

class CurrentWeather extends StatelessWidget {
  @override
  final WeatherProvider provider;
  final AppLocalizations localizations;
  final ThemeProvider themeProvider;
  final bool isRTL;
  CurrentWeather({
    required this.localizations,
    required,
    required this.provider,
    required this.isRTL,
    required this.themeProvider,
  });
  Widget build(BuildContext context) {
    // TODO: implement build

    final weather = provider.currentWeather;
    print(weather);

    final temp = weather?['temperature_2m'] != null
        ? weather!['temperature_2m'].toStringAsFixed(0)
        : 'N/A';
    // final description =weather?['weather']?[0]['description'] ?? 'N/A';
    final humidity = weather?['relative_humidity_2m'] ?? 'N/A';
    final wind = weather?['wind_speed_10m'] ?? 'N/A';
    final visibility = weather?['visibility'] != null
        ? provider.currentWeather!['visibility'] / 1000
        : 'N/A';
    final pressure = provider.currentWeather?['surface_pressure'] ?? 'N/A';

    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF4A90E2), Color(0xFF9013FE)],
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            provider.currentLocation,
            style: const TextStyle(color: Colors.white, fontSize: 18),
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$temp°C',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 60,
                  fontWeight: FontWeight.w300,
                ),
              ),
              const Icon(Icons.cloud, color: Colors.white, size: 60),
            ],
          ),
          // Text(
          //   description,
          //   style: const TextStyle(color: Colors.white, fontSize: 18),
          // ),
          const SizedBox(height: 20),

          // === 2x2 Grid of Details ===
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            childAspectRatio: 2.2, // Adjusts height to match design
            children: [
              WeatherDetail(
                icon: Icons.water_drop,
                label: localizations.translate('humidity'),
                value: '$humidity%',
              ),
              WeatherDetail(
                icon: Icons.air,
                label: localizations.translate('wind'),
                value: '$wind km/h',
              ),
              WeatherDetail(
                icon: Icons.visibility,
                label: localizations.translate('visibility'),
                value: '$visibility km',
              ),
              WeatherDetail(
                  icon: Icons.speed,
                  label: localizations.translate('pressure'),
                  value: '$pressure mb'
              ),

            ],
          ),
        ],
      ),
    );
  }

  // Helper widget for each detail card
  Widget _buildDetailCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
        // backdropFilter: BlurFilter(blurX: 4, blurY: 4), // Optional frosted glass effect
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 28),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
    //
    // return Container(
    //   margin: const EdgeInsets.all(16),
    //   padding: const EdgeInsets.all(16),
    //   decoration: BoxDecoration(
    //     gradient: const LinearGradient(colors: [Colors.blue, Colors.purple]),
    //     borderRadius: BorderRadius.circular(16),
    //   ),
    //   child: Column(
    //     crossAxisAlignment: CrossAxisAlignment.start,
    //     children: [
    //       Text(provider.currentLocation, style: const TextStyle(color: Colors.white, fontSize: 18)),
    //       Row(
    //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //         children: [
    //           Text('$temp°C', style: const TextStyle(color: Colors.white, fontSize: 48)),
    //           const Icon(Icons.cloud, color: Colors.white, size: 48),
    //         ],
    //       ),
    //       const SizedBox(height: 16),
    //       Row(
    //         mainAxisAlignment: MainAxisAlignment.spaceAround,
    //         children: [
    //           //
    //           WeatherDetail(label: localizations.translate('humidity'), value: '$humidity%'),
    //           WeatherDetail(label: localizations.translate('wind'), value: '$wind km/h'),
    //           WeatherDetail(label: localizations.translate('visibility'), value: '$visibility km'),
    //           WeatherDetail(label: localizations.translate('pressure'), value: '$pressure mb'),
    //
    //         ],
    //       ),
    //     ],
    //   ),
    // );
  }
}
