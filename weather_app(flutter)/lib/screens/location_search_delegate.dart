import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../providers/weather_provider.dart';
import '../app_localizations.dart';

class LocationSearchDelegate extends SearchDelegate<String> {
  final String searchHint;

  LocationSearchDelegate(this.searchHint);

  @override
  String get searchFieldLabel => searchHint;

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, '');
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    // When user presses Enter/Submit
    if (query.trim().isNotEmpty) {
      Provider.of<WeatherProvider>(context, listen: false).fetchWeather(query.trim());
      close(context, '');
    }
    return const SizedBox.shrink();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.trim().isEmpty) {
      return Center(child: Text(AppLocalizations.of(context).translate('searchHint') ?? 'Type a city name'));
    }

    return FutureBuilder<List<String>>(
      future: _fetchSuggestions(query.trim()),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final suggestions = snapshot.data ?? [];

        if (suggestions.isEmpty) {
          return const Center(
            child: Text(
              'No cities found. Try a different name or spelling.',
              textAlign: TextAlign.center,
            ),
          );
        }

        return ListView.builder(
          itemCount: suggestions.length,
          itemBuilder: (context, index) {
            final location = suggestions[index];
            return ListTile(
              title: Text(location),
              onTap: () {
                Provider.of<WeatherProvider>(context, listen: false).fetchWeather(location);
                close(context, '');
              },
            );
          },
        );
      },
    );
  }

  Future<List<String>> _fetchSuggestions(String query) async {
    final url = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': query,
      'count': '10',
      'language': 'en',
    });

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final results = data['results'] as List<dynamic>?;

        if (results == null || results.isEmpty) {
          return [];
        }

        return results.map((item) {
          final name = item['name'] ?? '';
          final admin1 = item['admin1'] ?? ''; // State/region
          final country = item['country_code'] ?? '';
          final parts = [name];
          if (admin1.isNotEmpty) parts.add(admin1);
          parts.add(country);
          return parts.join(', ');
        }).toList();
      }
    } catch (e) {
      // Silent fail or log
      print('Geocoding suggestion error: $e');
    }

    return [];
  }
}