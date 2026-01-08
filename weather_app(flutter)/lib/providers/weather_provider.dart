import 'dart:convert';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http/http.dart';
class WeatherProvider extends ChangeNotifier {
  String currentLocation = ' UK';
  Map<String, dynamic>? currentWeather;
  Map<String, dynamic>? dailyForecast;  // Now a Map with arrays (e.g., 'time', 'temperature_2m_max')
  List<String> savedLocations = [];
  bool isLoading = false;
  String error = '';

  final DatabaseReference _dbRef = FirebaseDatabase.instance.ref('users/default_user/locations');
  // "temperature_2m": 7.4,
  // "relative_humidity_2m": 85,
  // "surface_pressure": 1006.1,
  // "wind_speed_10m": 8.7,
  // "visibility": 21080

  WeatherProvider() {
    _loadSavedLocations();
    isLoading = true;
  }


  Future<void> _loadSavedLocations() async {
    try {
      final snapshot = await _dbRef.get();
      if (snapshot.exists) {
        final data = snapshot.value as Map<dynamic, dynamic>?;
        if (data != null) {
          savedLocations = data.values.map((e) => e.toString()).toList();
          notifyListeners();
        }
      }
    } catch (e) {
      print('Error loading locations: $e');
    }
  }

  Future<void> addLocation(String location) async {
    if (savedLocations.contains(location)) return;

    try {
      final key = _dbRef.push().key;
      await _dbRef.child(key!).set(location);
      savedLocations.add(location);
      notifyListeners();
    } catch (e) {
      print('Error adding location: $e');
    }
  }

  Future<void> removeLocation(String location) async {
    try {
      final snapshot = await _dbRef.get();
      if (snapshot.exists) {
        final data = snapshot.value as Map<dynamic, dynamic>;
        String? keyToRemove;
        data.forEach((key, value) {
          if (value == location) {
            keyToRemove = key;
          }
        });
        if (keyToRemove != null) {
          await _dbRef.child(keyToRemove!).remove();
          savedLocations.remove(location);
          notifyListeners();
        }
      }
    } catch (e) {
      print('Error removing location: $e');
    }
  }

  Future<void> fetchWeather(String location) async {
    isLoading = true;
    error = '';
    try {
      // Parse location for geocoding
      List<String> parts = location.split(',');
      String name = parts[0].trim();
      String? country = parts.length > 1 ? parts[1].trim() : null;
      print("try block");
      // Geocoding API
      String geoQuery = 'https://geocoding-api.open-meteo.com/v1/search?name=$name';
       if (country != null) geoQuery += '&country=$country';
      geoQuery += '&count=1';
      dynamic geoUrl = Uri.parse(geoQuery);
      final geoResponse = await http.get(geoUrl);
      print(geoResponse);
      print(geoResponse.statusCode);
      if (geoResponse.statusCode != 200) {
        print("geo respone failed");
        throw Exception('Failed to get location');
      };

      final geoData = json.decode(geoResponse.body);
      if (geoData['results'] == null || geoData['results'].isEmpty) {
        error='failed to obtain geolocation';
        print("false reslts while fetching");
        notifyListeners();
        throw Exception('Location not found');
      }
      final lat = geoData['results'][0]['latitude'];
      final lon = geoData['results'][0]['longitude'];

      // Forecast API (current + 7-day daily)
      final Map<String,dynamic> queryParams={
        'latitude': lat.toString(),
        'longitude': lon.toString(),
        // 'current': 'temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m,visibility,pressure_msl',
          'daily': 'weather_code,temperature_2m_max,temperature_2m_min',
        'forecast_days': '7',
        // 'timezone': 'auto',
        // '&current=temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m,visibility,pressure_msl'
        //     '&daily=weather_code,temperature_2m_max,temperature_2m_min'
        //     '&forecast_days=7&timezone=auto'
      };
      // final Uri  parsedUrl=Uri.https('api.open-meteo.com','/v1/forecast',queryParams);
      // https://geocoding-api.open-meteo.com/v1/search?name=cairo&forecast_days=7
      // https://api.open-meteo.com/v1/forecast?latitude=51.50853&longitude=-0.12574&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_sum&timezone=Europe%2FLondon
     final url =Uri.parse('https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon&current=weather_code,temperature_2m,relative_humidity_2m,surface_pressure,wind_speed_10m,visibility&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_sum');

      //https://api.open-meteo.com/v1/forecast?latitude=51.50853&longitude=-0.12574&daily=weather_code,temperature_2m_max,temperature_2m_min,precipitation_sum
      final weatherResponse = await http.get(url);

      print('wetaherResponsestatus code');
      print(weatherResponse.statusCode);
      if (weatherResponse.statusCode != 200) {
      print('status code is not 200');
      error='failed to fetch';
      notifyListeners();
        throw Exception('Failed to get weather');

      }
      final data = json.decode(weatherResponse.body);
      currentWeather = data['current'];
      dailyForecast = data['daily'];
      currentLocation = location;
      addLocation(location);
      isLoading = false;
      notifyListeners();
      debugPrint("try block");
      print("try block");
    } catch (e) {
      error = e.toString();
    }
    //
    finally {
      isLoading = false;
      notifyListeners();
    }
  }
}