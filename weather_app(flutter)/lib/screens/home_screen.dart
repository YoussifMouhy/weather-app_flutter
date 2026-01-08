import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:weather_app/ui/CurrentWeather.dart';
import 'package:weather_app/ui/DrawerWidget.dart';
import 'package:weather_app/ui/weatherDetail.dart';
import '../app_localizations.dart';
import '../providers/weather_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/locale_provider.dart';
import '../ui/Forecast.dart';
import 'settings_screen.dart';
import 'location_search_delegate.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Provider.of<WeatherProvider>(context, listen: false).fetchWeather('Cairo');
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final weatherProvider = Provider.of<WeatherProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isRTL = Directionality.of(context) == TextDirection.rtl;
    print(weatherProvider.isLoading);
    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.translate('appTitle')),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => showSearch(
              context: context,
              delegate: LocationSearchDelegate(
                AppLocalizations.of(context).translate('searchHint'),
              ),
            ),
          ),
        ],
      ),
      drawer: DrawerWidget(localizations: localizations),
      body: weatherProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : weatherProvider.error.isNotEmpty
          ? Center(child: Text(weatherProvider.error))
          : SingleChildScrollView(
              child: Column(
                children: [
                  CurrentWeather(
                    localizations: localizations,
                    provider: weatherProvider,
                    isRTL: isRTL,
                    themeProvider: themeProvider,
                  ),
                  Forecast(
                    provider: weatherProvider,
                    localizations: localizations,
                    themeProvider: themeProvider,
                  ),
                ],
              ),
            ),
    );
  }
}
