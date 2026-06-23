// lib/modules/weather/weather_controller.dart

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForecastDay {
  final String day;
  final String icon;
  final double minTemp;
  final double maxTemp;

  ForecastDay({
    required this.day,
    required this.icon,
    required this.minTemp,
    required this.maxTemp,
  });
}

class WeatherController extends GetxController {
  static String get _apiKey => dotenv.env['WEATHER_API_KEY'] ?? '';

  final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));

  // Observable state
  final isLoading = false.obs;
  final hasData = false.obs;
  final hasError = false.obs;
  final errorMessage = ''.obs;

  // City search
  final searchController = TextEditingController();

  // Weather data
  final cityName = ''.obs;
  final countryCode = ''.obs;
  final description = ''.obs;
  final temperature = 0.0.obs;
  final feelsLike = 0.0.obs;
  final humidity = 0.obs;
  final windSpeed = 0.0.obs;
  final weatherCode = '01d'.obs;

  // Forecast
  final forecast = <ForecastDay>[].obs;

  @override
  void onInit() {
    super.onInit();
    // Default fetch so alerts aren't empty globally
    fetchWeather('New Delhi');
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  Future<void> fetchWeather(String city) async {
    if (city.trim().isEmpty) return;

    isLoading.value = true;
    hasError.value = false;
    hasData.value = false;

    try {
      // Current weather
      final currentResp = await _dio.get(
        'https://api.openweathermap.org/data/2.5/weather',
        queryParameters: {
          'q': city.trim(),
          'appid': _apiKey,
          'units': 'metric',
        },
      );

      final data = currentResp.data;
      cityName.value = data['name'] ?? '';
      countryCode.value = data['sys']?['country'] ?? '';
      description.value = _capitalize(data['weather']?[0]?['description'] ?? '');
      temperature.value = (data['main']?['temp'] ?? 0).toDouble();
      feelsLike.value = (data['main']?['feels_like'] ?? 0).toDouble();
      humidity.value = (data['main']?['humidity'] ?? 0).toInt();
      windSpeed.value = (data['wind']?['speed'] ?? 0).toDouble();
      weatherCode.value = data['weather']?[0]?['icon'] ?? '01d';

      // 5-day forecast
      final forecastResp = await _dio.get(
        'https://api.openweathermap.org/data/2.5/forecast',
        queryParameters: {
          'q': city.trim(),
          'appid': _apiKey,
          'units': 'metric',
        },
      );

      _parseForecast(forecastResp.data);
      hasData.value = true;
    } on DioException catch (e) {
      hasError.value = true;
      if (e.response?.statusCode == 404) {
        errorMessage.value = 'City not found. Please check the name and try again.';
      } else if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        errorMessage.value = 'Request timed out. Check your internet connection.';
      } else {
        errorMessage.value = 'Failed to fetch weather. Please try again.';
      }
      Get.snackbar(
        '❌ Error',
        errorMessage.value,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFFEE2E2),
        colorText: const Color(0xFFEF4444),
        margin: const EdgeInsets.all(16),
        borderRadius: 12,
        duration: const Duration(seconds: 3),
      );
    } finally {
      isLoading.value = false;
    }
  }

  void _parseForecast(Map<String, dynamic> data) {
    final list = data['list'] as List<dynamic>;

    // Group by date and pick noon reading (or first of day)
    final Map<String, Map<String, dynamic>> dailyMap = {};
    for (final item in list) {
      final dtTxt = item['dt_txt'] as String;
      final date = dtTxt.split(' ')[0];
      if (!dailyMap.containsKey(date)) {
        dailyMap[date] = item;
      } else if (dtTxt.contains('12:00:00')) {
        dailyMap[date] = item;
      }
    }

    final days = dailyMap.keys.toList()..sort();
    // Skip today if we already have current weather, take next 5
    final futureDays = days.length > 1 ? days.skip(1).take(5).toList() : days.take(5).toList();

    forecast.value = futureDays.map((date) {
      final item = dailyMap[date]!;
      final dt = DateTime.parse(date);
      final dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      final dayName = dayNames[dt.weekday - 1];
      return ForecastDay(
        day: dayName,
        icon: item['weather']?[0]?['icon'] ?? '01d',
        minTemp: (item['main']?['temp_min'] ?? 0).toDouble(),
        maxTemp: (item['main']?['temp_max'] ?? 0).toDouble(),
      );
    }).toList();
  }

  String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s.split(' ').map((w) => w[0].toUpperCase() + w.substring(1)).join(' ');
  }

  String getCropAdvisory() {
    final h = humidity.value;
    final t = temperature.value;
    final w = windSpeed.value;
    if (t > 35) return 'Very high temperature — increase irrigation frequency.';
    if (t < 10) return 'Cold conditions — protect sensitive crops from frost.';
    if (h > 80) return 'High humidity — risk of fungal diseases. Monitor crops.';
    if (h >= 50 && h <= 70) return 'Humidity levels are optimal for most crops.';
    if (h < 40) return 'Low humidity — consider mulching to retain soil moisture.';
    if (w > 10) return 'Strong winds — secure tall crops and check irrigation lines.';
    return 'Conditions look good. Regular monitoring recommended.';
  }

  // Generate 5-Day Advanced Crop Warnings based on agronomic thresholds
  List<String> getCropWarnings() {
    if (forecast.isEmpty) return [];
    
    final warnings = <String>{};

    for (var day in forecast) {
      // High Heat Wave
      if (day.maxTemp >= 38) {
        warnings.add('Extreme heat wave forecasted (${day.maxTemp.toStringAsFixed(1)}°C). Increase soil moisture and monitor for heat stress.');
      }
      
      // Frost / Cold Alert
      if (day.minTemp <= 5) {
        warnings.add('Frost conditions detected (${day.minTemp.toStringAsFixed(1)}°C). Protect sensitive crops and apply light irrigation.');
      }
      
      // Heavy Rain Alert
      if (day.icon.startsWith('09') || day.icon.startsWith('10') || day.icon.startsWith('11')) {
        warnings.add('Heavy rainfall or thunderstorms expected. Avoid irrigation and ensure proper field drainage.');
      }
    }

    // High Winds
    if (windSpeed.value > 25) {
      warnings.add('Strong winds forecasted (>25 km/h). Secure loose structures and delay spraying pesticides.');
    }
    
    // High Humidity + Disease Risk
    if (humidity.value > 85 && temperature.value > 25) {
      warnings.add('High humidity and warm temperatures ahead. Highly favorable for fungal diseases. Keep a close watch.');
    }

    return warnings.toList();
  }

  // Weather icon code to IconData mapping
  IconData getWeatherIcon(String iconCode) {
    final code = iconCode.replaceAll('n', 'd');
    const map = {
      '01d': Icons.wb_sunny_rounded,
      '02d': Icons.wb_cloudy_rounded,
      '03d': Icons.cloud_rounded,
      '04d': Icons.cloud_queue_rounded,
      '09d': Icons.water_drop_rounded,
      '10d': Icons.cloudy_snowing,
      '11d': Icons.thunderstorm_rounded,
      '13d': Icons.ac_unit_rounded,
      '50d': Icons.foggy,
    };
    return map[code] ?? Icons.thermostat_rounded;
  }

  // Gradient colors based on weather
  List<Color> getCardGradient() {
    final code = weatherCode.value;
    if (code.startsWith('01')) return [const Color(0xFFFFD27F), const Color(0xFFFF9A5C)];
    if (code.startsWith('02') || code.startsWith('03') || code.startsWith('04')) {
      return [const Color(0xFFB0C4DE), const Color(0xFF6E8FAF)];
    }
    if (code.startsWith('09') || code.startsWith('10')) {
      return [const Color(0xFF74B9E8), const Color(0xFF3A7BE0)];
    }
    if (code.startsWith('11')) return [const Color(0xFF7B68EE), const Color(0xFF4B0082)];
    if (code.startsWith('13')) return [const Color(0xFFE0F7FA), const Color(0xFF80DEEA)];
    return [const Color(0xFFFFD27F), const Color(0xFFFF9A5C)];
  }
}
