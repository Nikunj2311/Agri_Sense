import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../widgets/weather_warning_card.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/app_routes.dart';
import 'home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            _HeroSection(),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: WeatherWarningCard(),
            ),
            _StatsBar(),
            _FeaturesSection(),
            _HowItWorksSection(),
            _DiseaseShowcase(),
            _TechStackSection(),
            _CTABanner(),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      scrolledUnderElevation: 0,
      title: Row(
        children: [
          Container(
            width: 34, height: 34,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Center(child: Icon(Icons.eco_rounded, color: Colors.white, size: 18)),
          ),
          const SizedBox(width: 10),
          const Text(
            'AgriSense AI',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 19, color: AppColors.textPrimary, letterSpacing: -0.3),
          ),
        ],
      ),
      actions: [
        Obx(() => Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: controller.isBackendLive.value ? AppColors.primaryLight : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Container(
                width: 7, height: 7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: controller.isBackendLive.value ? AppColors.primary : AppColors.textMuted,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                controller.isBackendLive.value ? 'API Live' : 'Mock Mode',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: controller.isBackendLive.value ? AppColors.primaryDark : AppColors.textMuted,
                ),
              ),
            ],
          ),
        )),
        IconButton(
          icon: const Icon(Icons.history_rounded, color: AppColors.textSecondary),
          onPressed: () => Get.toNamed(AppRoutes.history),
        ),
      ],
    );
  }
}

// ── Hero ──────────────────────────────────────────────────────────────────────
class _HeroSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.heroGradient),
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 36),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.35)),
            ),
            child: const Text(
              '🏆 Hackathon Project 2026',
              style: TextStyle(color: AppColors.primary, fontSize: 11.5, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: 16),

          // Headline
          const Text(
            'Smart Crop\nIntelligence',
            style: TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800, height: 1.15, letterSpacing: -0.5),
          ),
          const SizedBox(height: 4),
          ShaderMask(
            shaderCallback: (bounds) => AppColors.primaryGradient.createShader(bounds),
            child: const Text(
              'Powered by AI',
              style: TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -0.5),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Detect crop diseases instantly and predict yields accurately using advanced machine learning.',
            style: TextStyle(color: Colors.white60, fontSize: 14, height: 1.55),
          ),
          const SizedBox(height: 28),

          // All 6 actions – uniform outlined ghost style
          _HeroGhostButton(label: 'Detect Disease', icon: Icons.document_scanner_rounded, onTap: () => Get.toNamed(AppRoutes.disease)),
          const SizedBox(height: 8),
          _HeroGhostButton(label: 'Predict Yield', icon: Icons.bar_chart_rounded, onTap: () => Get.toNamed(AppRoutes.yield_)),
          const SizedBox(height: 8),
          _HeroGhostButton(label: 'Field Weather Forecast', icon: Icons.cloud_outlined, onTap: () => Get.toNamed(AppRoutes.weather)),
          const SizedBox(height: 8),
          _HeroGhostButton(label: 'AgriSense Rx: AI Crop Doctor', icon: Icons.medical_services_outlined, onTap: () => Get.toNamed(AppRoutes.rxDoctor)),
          const SizedBox(height: 8),
          _HeroGhostButton(label: 'Check Market Prices', icon: Icons.currency_rupee_rounded, onTap: () => Get.toNamed(AppRoutes.marketPrice)),
          const SizedBox(height: 8),
          _HeroGhostButton(label: 'Match Government Schemes', icon: Icons.account_balance_rounded, onTap: () => Get.toNamed(AppRoutes.scheme)),
          const SizedBox(height: 8),
          _HeroGhostButton(label: 'Hyperspectral AI', icon: Icons.satellite_alt_rounded, onTap: () => Get.toNamed(AppRoutes.hsi)),

          const SizedBox(height: 20),
          // Feature Chips
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: ['No signup', 'Free to use', 'Instant results']
                .map((e) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 13),
                        const SizedBox(width: 4),
                        Text(e, style: const TextStyle(color: Colors.white54, fontSize: 11.5)),
                      ]),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _HeroPrimaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final LinearGradient gradient;
  const _HeroPrimaryButton({required this.label, required this.icon, required this.onTap, required this.gradient});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Ink(
        decoration: BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: Colors.white, size: 17),
            const SizedBox(width: 7),
            Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13.5)),
          ]),
        ),
      ),
    );
  }
}

class _HeroGhostButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _HeroGhostButton({required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 16),
        label: Text(label, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: BorderSide(color: Colors.white.withValues(alpha: 0.25)),
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}

// ── Stats Bar ─────────────────────────────────────────────────────────────────
class _StatsBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: AppConstants.homeStats.map((s) => Column(children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(12)),
            child: Icon(s['icon'] as IconData, size: 22, color: AppColors.primaryDark),
          ),
          const SizedBox(height: 6),
          Text(s['value']!, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
          Text(s['label']!, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary), textAlign: TextAlign.center),
        ])).toList(),
      ),
    );
  }
}

// ── Features ──────────────────────────────────────────────────────────────────
class _FeaturesSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const _SectionTag(label: '🚀 Core Features'),
        const SizedBox(height: 8),
        const Text('Powerful AI Tools', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
        const SizedBox(height: 4),
        const Text('From disease diagnosis to harvest forecasting', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        const SizedBox(height: 16),
        _FeatureCard(icon: '🔬', title: 'AI Disease Detection',
          desc: 'Upload a leaf image — our ResNet-50 model identifies diseases with 95%+ accuracy in under 2 seconds.',
          gradient: AppColors.primaryGradient, badges: ['CNN Model', 'ResNet-50', 'Real-time'],
          ctaLabel: 'Detect Now →', onTap: () => Get.toNamed(AppRoutes.disease)),
        const SizedBox(height: 14),
        _FeatureCard(icon: '📈', title: 'Yield Prediction',
          desc: 'Enter crop parameters and get accurate yield forecasts powered by ensemble ML models.',
          gradient: AppColors.tealGradient, badges: ['Random Forest', 'XGBoost', 'MLR'],
          ctaLabel: 'Predict Yield →', onTap: () => Get.toNamed(AppRoutes.yield_)),
        const SizedBox(height: 14),
        _FeatureCard(icon: '🌤', title: 'Field Weather Insights',
          desc: 'Real-time weather conditions for any location — temperature, humidity, wind speed.',
          gradient: const LinearGradient(colors: [Color(0xFF38BDF8), Color(0xFF0284C7)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          badges: ['OpenWeatherMap', 'Live Data', 'Forecast'],
          ctaLabel: 'Check Weather →', onTap: () => Get.toNamed(AppRoutes.weather)),
        const SizedBox(height: 14),
        _FeatureCard(icon: '🛰️', title: 'Hyperspectral AI',
          desc: 'Analyze invisible stress markers using 3D-CNN Satellite/Drone Imagery for early disease detection.',
          gradient: const LinearGradient(colors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)], begin: Alignment.topLeft, end: Alignment.bottomRight),
          badges: ['3D-CNN', 'Hyperspectral', '.npy'],
          ctaLabel: 'Analyze Cube →', onTap: () => Get.toNamed(AppRoutes.hsi)),
        const SizedBox(height: 20),
      ]),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final String icon, title, desc, ctaLabel;
  final LinearGradient gradient;
  final List<String> badges;
  final VoidCallback onTap;

  const _FeatureCard({required this.icon, required this.title, required this.desc,
      required this.gradient, required this.badges, required this.ctaLabel, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            width: 46, height: 46,
            decoration: BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(12)),
            child: Center(child: Text(icon, style: const TextStyle(fontSize: 21))),
          ),
          const SizedBox(width: 12),
          Text(title, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        ]),
        const SizedBox(height: 10),
        Text(desc, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.5)),
        const SizedBox(height: 10),
        Wrap(spacing: 6, children: badges.map((b) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
          child: Text(b, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
        )).toList()),
        const SizedBox(height: 14),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Ink(
            decoration: BoxDecoration(gradient: gradient, borderRadius: BorderRadius.circular(10)),
            child: Container(
              alignment: Alignment.center,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(ctaLabel, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13.5)),
            ),
          ),
        ),
      ]),
    );
  }
}

// ── How It Works ──────────────────────────────────────────────────────────────
class _HowItWorksSection extends StatelessWidget {
  static const _steps = [
    {'step': '01', 'icon': '📸', 'title': 'Upload / Enter Data', 'desc': 'Upload a crop image or enter field parameters like crop type, area, and climate data.'},
    {'step': '02', 'icon': '🧠', 'title': 'AI Processing', 'desc': 'Our Python ML models analyze the data using deep learning and ensemble algorithms.'},
    {'step': '03', 'icon': '⚡', 'title': 'Go API Layer', 'desc': 'Results are served through a high-performance Golang REST API in milliseconds.'},
    {'step': '04', 'icon': '📊', 'title': 'Actionable Insights', 'desc': 'Get detailed results: disease name, severity, treatment advice, or yield forecast.'},
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      color: Colors.white,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const _SectionTag(label: '⚙️ Process'),
        const SizedBox(height: 8),
        const Text('How It Works', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
        const SizedBox(height: 18),
        ..._steps.map((s) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 40, height: 40,
              decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(10)),
              child: Center(child: Text(s['step']!, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800))),
            ),
            const SizedBox(width: 14),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text(s['icon']!, style: const TextStyle(fontSize: 15)),
                const SizedBox(width: 6),
                Text(s['title']!, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              ]),
              const SizedBox(height: 3),
              Text(s['desc']!, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4)),
            ])),
          ]),
        )),
      ]),
    );
  }
}

// ── Disease Showcase ──────────────────────────────────────────────────────────
class _DiseaseShowcase extends StatelessWidget {
  static const _severityColors = {
    'High': AppColors.sevHigh,
    'Medium': AppColors.sevMedium,
    'Low': AppColors.sevLow,
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const _SectionTag(label: '🦠 Disease Library'),
        const SizedBox(height: 8),
        const Text('Detectable Diseases', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
        const SizedBox(height: 4),
        const Text('Trained on 50+ crop diseases across multiple crop types', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 8, mainAxisSpacing: 8, childAspectRatio: 3.2,
          children: AppConstants.detectableDiseases.map((d) {
            final color = _severityColors[d['severity']] ?? AppColors.sevMedium;
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(children: [
                Container(width: 8, height: 8, decoration: BoxDecoration(shape: BoxShape.circle, color: color)),
                const SizedBox(width: 8),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(d['name'], style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: AppColors.textPrimary), overflow: TextOverflow.ellipsis),
                  Text(d['crop'], style: const TextStyle(fontSize: 9.5, color: AppColors.textSecondary)),
                ])),
              ]),
            );
          }).toList(),
        ),
        const SizedBox(height: 14),
        InkWell(
          onTap: () => Get.toNamed(AppRoutes.disease),
          borderRadius: BorderRadius.circular(12),
          child: Ink(
            decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(12)),
            child: Container(
              alignment: Alignment.center,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: const Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.search, color: Colors.white, size: 17),
                SizedBox(width: 8),
                Text('Check Your Crop', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
              ]),
            ),
          ),
        ),
        const SizedBox(height: 20),
      ]),
    );
  }
}

// ── Tech Stack ────────────────────────────────────────────────────────────────
class _TechStackSection extends StatelessWidget {
  static const List<Map<String, Object>> _techs = [
    {'icon': Icons.phone_android_rounded, 'title': 'Flutter Frontend', 'desc': 'GetX + MVVM for blazing-fast mobile app with clean architecture', 'tags': ['Flutter', 'GetX', 'Dio'], 'gradient': 0},
    {'icon': Icons.bolt_rounded, 'title': 'Go REST API', 'desc': 'High-performance Golang backend with minimal latency', 'tags': ['Golang', 'Gin', 'CORS'], 'gradient': 1},
    {'icon': Icons.psychology_rounded, 'title': 'Python ML', 'desc': 'ResNet-50 CNN for disease detection and XGBoost for yield prediction', 'tags': ['PyTorch', 'ResNet-50', 'XGBoost'], 'gradient': 0},
  ];

  static const _gradients = [AppColors.primaryGradient, AppColors.tealGradient];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const _SectionTag(label: '🔧 Technology'),
        const SizedBox(height: 8),
        const Text('Built with Modern Tech', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
        const SizedBox(height: 16),
        ..._techs.map((t) {
          final grad = _gradients[(t['gradient'] as int)];
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.bg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 42, height: 42,
                decoration: BoxDecoration(gradient: grad, borderRadius: BorderRadius.circular(10)),
                child: Icon(t['icon'] as IconData, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t['title'] as String, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                const SizedBox(height: 3),
                Text(t['desc'] as String, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4)),
                const SizedBox(height: 7),
                Wrap(spacing: 5, children: (t['tags'] as List<Object>).cast<String>().map((tag) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(6)),
                  child: Text(tag, style: const TextStyle(fontSize: 10, color: AppColors.primaryDark, fontWeight: FontWeight.w600)),
                )).toList()),
              ])),
            ]),
          );
        }),
      ]),
    );
  }
}

// ── CTA Banner ────────────────────────────────────────────────────────────────
class _CTABanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppColors.heroGradient,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Column(children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.15),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.eco_rounded, color: AppColors.primary, size: 28),
        ),
        const SizedBox(height: 12),
        const Text('Ready to protect your harvest?',
            style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800), textAlign: TextAlign.center),
        const SizedBox(height: 6),
        const Text('AI-powered tools built for every farmer',
            style: TextStyle(color: Colors.white54, fontSize: 12.5), textAlign: TextAlign.center),
        const SizedBox(height: 20),
        Row(children: [
          Expanded(child: InkWell(
            onTap: () => Get.toNamed(AppRoutes.disease),
            borderRadius: BorderRadius.circular(10),
            child: Ink(
              decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(10)),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.search, color: Colors.white, size: 15),
                  SizedBox(width: 5),
                  Text('Detect', style: TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w700)),
                ]),
              ),
            ),
          )),
          const SizedBox(width: 8),
          Expanded(child: InkWell(
            onTap: () => Get.toNamed(AppRoutes.yield_),
            borderRadius: BorderRadius.circular(10),
            child: Ink(
              decoration: BoxDecoration(gradient: AppColors.tealGradient, borderRadius: BorderRadius.circular(10)),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.bar_chart_rounded, color: Colors.white, size: 15),
                  SizedBox(width: 5),
                  Text('Predict', style: TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w700)),
                ]),
              ),
            ),
          )),
          const SizedBox(width: 8),
          Expanded(child: OutlinedButton.icon(
            onPressed: () => Get.toNamed(AppRoutes.weather),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            icon: const Icon(Icons.wb_sunny_outlined, size: 15),
            label: const Text('Weather', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
          )),
        ]),
      ]),
    );
  }
}

// ── Reusable ──────────────────────────────────────────────────────────────────
class _SectionTag extends StatelessWidget {
  final String label;
  const _SectionTag({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(color: AppColors.primaryLight, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: AppColors.primaryDark)),
    );
  }
}
