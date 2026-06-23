import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../modules/weather/weather_controller.dart';

class WeatherWarningCard extends StatelessWidget {
  const WeatherWarningCard({super.key});

  @override
  Widget build(BuildContext context) {
    // Eagerly mount the controller via Get.put so it is available globally
    final weatherController = Get.put(WeatherController());

    return Obx(() {
      // Show a loading UI if weather data hasn't loaded yet
      if (weatherController.isLoading.value && !weatherController.hasData.value) {
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 24),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.blue.shade200),
          ),
          child: const Row(
            children: [
              SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
              SizedBox(width: 16),
              Text('Analyzing weather for agronomic warnings...', style: TextStyle(color: Colors.blue)),
            ],
          ),
        );
      }

      if (!weatherController.hasData.value) {
        return const SizedBox.shrink();
      }

      final warnings = weatherController.getCropWarnings();

      if (warnings.isEmpty) {
        // Green "Optimal" State
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 24),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.green.shade200),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.check_circle_outline, color: Colors.green.shade700, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Optimal Weather Conditions', style: TextStyle(fontWeight: FontWeight.w800, color: Colors.green.shade900)),
                    const SizedBox(height: 4),
                    Text('No critical weather warnings for the next 5 days. Conditions are optimal for your field.', style: TextStyle(color: Colors.green.shade800, fontSize: 13, height: 1.4)),
                  ],
                ),
              ),
            ],
          ),
        );
      }

      // Yellow/Orange "Warning" State with Multi-line alerts
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 24),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.orange.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.orange.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.orange.shade800, size: 24),
                const SizedBox(width: 8),
                Text('Agronomic Weather Advisory', style: TextStyle(fontWeight: FontWeight.w800, color: Colors.orange.shade900, fontSize: 15)),
              ],
            ),
            const SizedBox(height: 12),
            ...warnings.map((warning) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 4, right: 8),
                    child: Icon(Icons.circle, size: 6, color: Colors.orange.shade700),
                  ),
                  Expanded(
                    child: Text(warning, style: TextStyle(color: Colors.orange.shade900, fontSize: 13, height: 1.4)),
                  ),
                ],
              ),
            )),
          ],
        ),
      );
    });
  }
}
