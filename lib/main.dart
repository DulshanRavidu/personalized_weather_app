import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'weather_service.dart';

void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Personalized Weather',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const WeatherHomePage(),
    );
  }
}

class WeatherHomePage extends StatefulWidget {
  const WeatherHomePage({super.key});

  @override
  State<WeatherHomePage> createState() => _WeatherHomePageState();
}

class _WeatherHomePageState extends State<WeatherHomePage> {
  final TextEditingController _indexController = TextEditingController(text: '224080v');
  WeatherData? _weatherData;
  bool _isLoading = false;
  String? _errorMessage;
  double? _latitude;
  double? _longitude;
  String? _requestUrl;
  bool _isOffline = false;

  @override
  void initState() {
    super.initState();
    _loadCachedData();
    _updateCoordinates();
  }

  Future<void> _loadCachedData() async {
    final cached = await WeatherService.getCachedWeatherData();
    if (cached != null && mounted) {
      setState(() {
        _weatherData = cached;
        _isOffline = true;
      });
    }
  }

  void _updateCoordinates() {
    try {
      final coords = CoordinateCalculator.deriveCoordinates(_indexController.text);
      setState(() {
        _latitude = coords['latitude'];
        _longitude = coords['longitude'];
        if (_latitude != null && _longitude != null) {
          _requestUrl = WeatherService.buildRequestUrl(_latitude!, _longitude!);
        }
      });
    } catch (e) {
      setState(() {
        _latitude = null;
        _longitude = null;
        _requestUrl = null;
      });
    }
  }

  Future<void> _fetchWeather() async {
    if (_latitude == null || _longitude == null) {
      setState(() {
        _errorMessage = 'Invalid student index. Please enter a valid index.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _isOffline = false;
    });

    try {
      final weather = await WeatherService.fetchWeather(_latitude!, _longitude!);
      setState(() {
        _weatherData = weather;
        _isLoading = false;
        _isOffline = weather.isCached;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to fetch weather: ${e.toString()}';
        _isLoading = false;
        // Try to show cached data if available
        _loadCachedData();
      });
    }
  }

  IconData _getWeatherIcon(int weatherCode) {
    // Weather code mapping (simplified)
    if (weatherCode == 0) return Icons.wb_sunny;
    if (weatherCode >= 1 && weatherCode <= 3) return Icons.wb_cloudy;
    if (weatherCode >= 45 && weatherCode <= 48) return Icons.foggy;
    if (weatherCode >= 51 && weatherCode <= 67) return Icons.umbrella;
    if (weatherCode >= 71 && weatherCode <= 77) return Icons.ac_unit;
    if (weatherCode >= 80 && weatherCode <= 82) return Icons.grain;
    if (weatherCode >= 95 && weatherCode <= 99) return Icons.flash_on;
    return Icons.wb_cloudy;
  }

  Color _getWeatherColor(int weatherCode) {
    if (weatherCode == 0) return Colors.orange;
    if (weatherCode >= 1 && weatherCode <= 3) return Colors.blueGrey;
    if (weatherCode >= 45 && weatherCode <= 48) return Colors.grey;
    if (weatherCode >= 51 && weatherCode <= 67) return Colors.blue;
    if (weatherCode >= 71 && weatherCode <= 77) return Colors.lightBlue;
    if (weatherCode >= 80 && weatherCode <= 82) return Colors.indigo;
    if (weatherCode >= 95 && weatherCode <= 99) return Colors.deepPurple;
    return Colors.blueGrey;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _weatherData != null
                ? [
                    _getWeatherColor(_weatherData!.weatherCode).withOpacity(0.3),
                    _getWeatherColor(_weatherData!.weatherCode).withOpacity(0.1),
                  ]
                : [
                    Colors.blue.shade100,
                    Colors.blue.shade50,
                  ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                const Text(
                  'Personalized Weather',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        color: Colors.black26,
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Enter your student index to get weather',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 30),

                // Student Index Input
                Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.badge, color: Colors.blue),
                            SizedBox(width: 8),
                            Text(
                              'Student Index',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _indexController,
                          decoration: InputDecoration(
                            hintText: 'Enter student index',
                            prefixIcon: const Icon(Icons.edit),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                          ),
                          onChanged: (_) => _updateCoordinates(),
                        ),
                        if (_latitude != null && _longitude != null) ...[
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              const Icon(Icons.location_on, color: Colors.red, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'Coordinates: ${_latitude!.toStringAsFixed(2)}°N, ${_longitude!.toStringAsFixed(2)}°E',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Fetch Button
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : _fetchWeather,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.cloud_download),
                  label: Text(_isLoading ? 'Fetching...' : 'Fetch Weather'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    backgroundColor: Colors.blue.shade600,
                    foregroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),

                // Request URL
                if (_requestUrl != null)
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    color: Colors.grey.shade100,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.link, size: 16, color: Colors.grey),
                              SizedBox(width: 4),
                              Text(
                                'Request URL',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          SelectableText(
                            _requestUrl!,
                            style: const TextStyle(
                              fontSize: 10,
                              color: Colors.grey,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 20),

                // Error Message
                if (_errorMessage != null)
                  Card(
                    elevation: 4,
                    color: Colors.red.shade50,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.red.shade200),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Icon(Icons.error_outline, color: Colors.red.shade700),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: TextStyle(
                                color: Colors.red.shade900,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                // Weather Data Display
                if (_weatherData != null) ...[
                  const SizedBox(height: 20),
                  Card(
                    elevation: 12,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            _getWeatherColor(_weatherData!.weatherCode).withOpacity(0.2),
                            _getWeatherColor(_weatherData!.weatherCode).withOpacity(0.1),
                          ],
                        ),
                      ),
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        children: [
                          if (_isOffline)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.orange.shade100,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.orange.shade300),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.offline_bolt,
                                    size: 16,
                                    color: Colors.orange.shade700,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '(Cached)',
                                    style: TextStyle(
                                      color: Colors.orange.shade900,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (_isOffline) const SizedBox(height: 16),
                          Icon(
                            _getWeatherIcon(_weatherData!.weatherCode),
                            size: 100,
                            color: _getWeatherColor(_weatherData!.weatherCode),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            '${_weatherData!.temperature.toStringAsFixed(1)}°C',
                            style: const TextStyle(
                              fontSize: 64,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildWeatherInfo(
                                Icons.air,
                                'Wind Speed',
                                '${_weatherData!.windSpeed.toStringAsFixed(1)} km/h',
                              ),
                              _buildWeatherInfo(
                                Icons.tag,
                                'Weather Code',
                                '${_weatherData!.weatherCode}',
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Divider(color: Colors.grey.shade300),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.access_time,
                                size: 16,
                                color: Colors.grey.shade600,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Last Updated: ${_formatDateTime(_weatherData!.lastUpdated)}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWeatherInfo(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue.shade600, size: 28),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  String _formatDateTime(DateTime dateTime) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _indexController.dispose();
    super.dispose();
  }
}
