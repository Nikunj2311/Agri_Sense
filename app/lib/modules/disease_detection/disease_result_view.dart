import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/app_routes.dart';
import 'disease_controller.dart';

class DiseaseResultView extends GetView<DiseaseController> {
  const DiseaseResultView({super.key});

  @override
  Widget build(BuildContext context) {
    final result = controller.result.value;
    if (result == null) {
      return Scaffold(
        backgroundColor: AppColors.bg,
        body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.info_outline, size: 64, color: AppColors.textMuted),
          const SizedBox(height: 16),
          const Text('No result found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          const Text('Please analyze a disease first', style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Get.toNamed(AppRoutes.disease),
            child: const Text('Go to Detection'),
          ),
        ])),
      );
    }

    final sevConfig = {
      'Low':      {'color': AppColors.sevLow,    'bg': AppColors.sevLowBg},
      'Moderate': {'color': AppColors.sevMedium, 'bg': AppColors.sevMediumBg},
      'High':     {'color': AppColors.sevHigh,   'bg': AppColors.sevHighBg},
    };

    final sev = sevConfig[result.severity] ?? sevConfig['Moderate']!;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Disease Result'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_rounded), onPressed: () => Get.back()),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: sev['bg'] as Color,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(result.severity,
                style: TextStyle(color: sev['color'] as Color, fontSize: 12, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          // ── Hero Card ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
                  child: Text(result.crop, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: sev['bg'] as Color, borderRadius: BorderRadius.circular(20)),
                  child: Text(result.severity,
                      style: TextStyle(color: sev['color'] as Color, fontSize: 11, fontWeight: FontWeight.w700)),
                ),
              ]),
              const SizedBox(height: 12),
              Text(result.disease, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
              Text('Caused by ${result.pathogen}',
                  style: const TextStyle(color: Colors.white60, fontSize: 12, fontStyle: FontStyle.italic)),
              const SizedBox(height: 16),
              _HeroStat(label: 'AI Confidence', value: '${result.confidence.toStringAsFixed(1)}%'),
            ]),
          ),
          const SizedBox(height: 16),

          // ── Symptoms ──
          _ResultCard(
            icon: Icons.coronavirus_outlined,
            title: 'Identified Symptoms',
            child: Column(
              children: result.symptoms.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Icon(Icons.circle, size: 8, color: sev['color'] as Color),
                  const SizedBox(width: 8),
                  Expanded(child: Text(s, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary, height: 1.4))),
                ]),
              )).toList(),
            ),
          ),
          const SizedBox(height: 12),

          // ── Treatment ──
          _ResultCard(
            icon: Icons.medical_services_outlined,
            title: 'Recommended Treatment',
            child: Column(
              children: result.treatments.map((t) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.check_circle_outline, size: 16, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Expanded(child: Text(t, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary, height: 1.4))),
                ]),
              )).toList(),
            ),
          ),
          const SizedBox(height: 12),

          // ── Prevention ──
          _ResultCard(
            icon: Icons.shield_outlined,
            title: 'Prevention Tips',
            child: Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(Icons.eco_outlined, size: 16, color: AppColors.teal),
                const SizedBox(width: 8),
                Expanded(child: Text(result.prevention, style: const TextStyle(fontSize: 13, color: AppColors.textPrimary, height: 1.4))),
              ]),
            ),
          ),
          const SizedBox(height: 24),

          // ── Actions ──
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () { controller.reset(); Get.toNamed(AppRoutes.disease); },
              icon: const Icon(Icons.search, size: 18),
              label: const Text('Scan Another Disease'),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => Get.toNamed(AppRoutes.yield_),
              icon: const Icon(Icons.bar_chart, size: 18),
              label: const Text('Predict Yield'),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.primary),
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  final String label, value;
  const _HeroStat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
      Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
    ]);
  }
}

class _ResultCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget child;
  final Color accentColor = AppColors.primary;
  const _ResultCard({required this.icon, required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0,2))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(icon, color: accentColor, size: 20),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        ]),
        const SizedBox(height: 12),
        child,
      ]),
    );
  }
}
