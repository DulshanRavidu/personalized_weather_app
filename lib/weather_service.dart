import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class WeatherData {
  final double temperature;
  final double windSpeed;
  final int weatherCode;
  final DateTime lastUpdated;
  final bool isCached;

  WeatherData({
    required this.temperature,
    required this.windSpeed,
    required this.weatherCode,
    required this.lastUpdated,
    this.isCached = false,
  });

  Map<String, dynamic> toJson() {
    return {
      'temperature': temperature,
      'windSpeed': windSpeed,
      'weatherCode': weatherCode,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  factory WeatherData.fromJson(Map<String, dynamic> json, {bool isCached = false}) {
    return WeatherData(
      temperature: json['temperature']?.toDouble() ?? 0.0,
      windSpeed: json['windSpeed']?.toDouble() ?? 0.0,
      weatherCode: json['weatherCode'] ?? 0,
      lastUpdated: DateTime.parse(json['lastUpdated']),
      isCached: isCached,
    );
  }
}

class CoordinateCalculator {
  static Map<String, double> deriveCoordinates(String index) {
    if (index.length < 4) {
      throw ArgumentError('Index must be at least 4 characters long');
    }

    final firstTwo = int.tryParse(index.substring(0, 2)) ?? 0;
    final nextTwo = int.tryParse(index.substring(2, 4)) ?? 0;

    final lat = 5.0 + (firstTwo / 10.0);
    final lon = 79.0 + (nextTwo / 10.0);

    return {
      'latitude': lat,
      'longitude': lon,
    };
  }
}

class WeatherService {
  static const String _baseUrl = 'https://api.open-meteo.com/v1/forecast';
  static const String _cacheKey = 'last_weather_data';

  static String buildRequestUrl(double latitude, double longitude) {
    return '$_baseUrl?latitude=$latitude&longitude=$longitude&current_weather=true';
  }

  static Future<WeatherData> fetchWeather(double latitude, double longitude) async {
    final url = buildRequestUrl(latitude, longitude);
    
    try {
      final response = await http.get(Uri.parse(url));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final currentWeather = data['current_weather'];

        final weatherData = WeatherData(
          temperature: currentWeather['temperature']?.toDouble() ?? 0.0,
          windSpeed: currentWeather['windspeed']?.toDouble() ?? 0.0,
          weatherCode: currentWeather['weathercode'] ?? 0,
          lastUpdated: DateTime.now(),
        );

        // Cache the successful result
        await _cacheWeatherData(weatherData);

        return weatherData;
      } else {
        throw Exception('Failed to load weather: ${response.statusCode}');
      }
    } catch (e) {
      // Try to return cached data if available
      final cachedData = await getCachedWeatherData();
      if (cachedData != null) {
        return cachedData;
      }
      rethrow;
    }
  }

  static Future<void> _cacheWeatherData(WeatherData weatherData) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cacheKey, json.encode(weatherData.toJson()));
  }

  static Future<WeatherData?> getCachedWeatherData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedJson = prefs.getString(_cacheKey);
      
      if (cachedJson != null) {
        final jsonData = json.decode(cachedJson);
        return WeatherData.fromJson(jsonData, isCached: true);
      }
    } catch (e) {
      // Ignore cache errors
    }
    return null;
  }
}

