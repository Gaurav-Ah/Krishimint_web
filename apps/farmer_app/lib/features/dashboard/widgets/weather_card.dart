import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../../core/network/api_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';

class WeatherCard extends StatefulWidget {
  final String defaultLocation;

  const WeatherCard({
    super.key,
    this.defaultLocation = 'Nashik, IN',
  });

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  String _temperature = '28°C';
  String _condition = 'Clear / Mild';
  String _location = 'Nashik, Maharashtra';
  String _details = 'Humidity 54% · Wind 10 km/h (Cached fallback)';
  IconData _icon = Icons.wb_sunny_rounded;
  bool _isLive = false;

  @override
  void initState() {
    super.initState();
    _fetchWeather();
  }

  Future<void> _fetchWeather() async {
    const apiKey = ApiConstants.openWeatherApiKey;
    if (apiKey.isEmpty) return;

    try {
      final resp = await Dio().get(
        'https://api.openweathermap.org/data/2.5/weather',
        queryParameters: {
          'q': widget.defaultLocation,
          'units': 'metric',
          'appid': apiKey,
        },
      );
      if (resp.statusCode == 200 && resp.data is Map<String, dynamic>) {
        final data = resp.data as Map<String, dynamic>;
        final temp = (data['main']?['temp'] as num?)?.round();
        final humidity = data['main']?['humidity'];
        final wind = data['wind']?['speed'];
        final weatherList = data['weather'] as List?;
        final desc = weatherList != null && weatherList.isNotEmpty
            ? (weatherList.first['description']?.toString() ?? 'Clear')
            : 'Clear';
        if (mounted && temp != null) {
          setState(() {
            _temperature = '$temp°C';
            _condition = desc[0].toUpperCase() + desc.substring(1);
            _location = '${data['name'] ?? 'Nashik'}, IN';
            _details = 'Humidity ${humidity ?? '--'}% · Wind ${wind ?? '--'} m/s';
            _icon = desc.contains('rain')
                ? Icons.umbrella_rounded
                : desc.contains('cloud')
                    ? Icons.wb_cloudy_rounded
                    : Icons.wb_sunny_rounded;
            _isLive = true;
          });
        }
      }
    } catch (_) {
      // Keep clean cached fallback without crashing UI
    }
  }

  void _showDetailsDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text('Weather — $_location'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Temperature: $_temperature', style: AppTextStyles.bodyLarge),
            const SizedBox(height: 6),
            Text('Condition: $_condition'),
            const SizedBox(height: 6),
            Text(_details, style: AppTextStyles.caption),
            const SizedBox(height: 10),
            Text(
              _isLive
                  ? 'Source: OpenWeatherMap Live'
                  : 'Offline/Demo Mode (set OPENWEATHER_API_KEY via --dart-define for live updates)',
              style: AppTextStyles.caption,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Close')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: _showDetailsDialog,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primary,
                AppColors.primary.withValues(alpha: 0.75),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isLive ? 'Weather · Live' : 'Weather',
                      style: AppTextStyles.caption.copyWith(
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _temperature,
                      style: AppTextStyles.heading1.copyWith(
                        color: Colors.white,
                        fontSize: 32,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _condition,
                      style: AppTextStyles.bodyLarge.copyWith(
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _location,
                      style: AppTextStyles.caption.copyWith(
                        color: Colors.white.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(_icon, color: Colors.white, size: 36),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
