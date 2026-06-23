import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/app_routes.dart';
import '../../data/models/yield_result_model.dart';
import 'yield_controller.dart';

class YieldResultView extends GetView<YieldController> {
  const YieldResultView({super.key});

  @override
  Widget build(BuildContext context) {
    final result = controller.result.value;
    if (result == null) {
      return Scaffold(
        backgroundColor: AppColors.bg,
        body: Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Icon(Icons.analytics_outlined, size: 64, color: AppColors.primary),
          const SizedBox(height: 16),
          const Text('No prediction found', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text('Please fill the form first', style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => Get.toNamed(AppRoutes.yield_),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            child: const Text('Go to Predictor'),
          ),
        ])),
      );
    }

    final isPositive = result.variancePercent >= 0;

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.textPrimary),
          onPressed: () => Get.back(),
        ),
        title: const Text('Yield Forecast', style: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold)),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.teal.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.teal.withValues(alpha: 0.5)),
            ),
            child: const Row(children: [
              Icon(Icons.check_circle_outline, color: Colors.teal, size: 12),
              SizedBox(width: 4),
              Text('AI Complete', style: TextStyle(color: Colors.teal, fontSize: 11, fontWeight: FontWeight.w700)),
            ]),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: Column(children: [
          // ─── HERO YIELD CARD ─────────────────────────────────────────────
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft, end: Alignment.bottomRight,
                colors: [Color(0xFF004D40), Color(0xFF006064)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [BoxShadow(color: Colors.teal.withValues(alpha: 0.4), blurRadius: 20, offset: const Offset(0, 8))],
            ),
            padding: const EdgeInsets.all(24),
            child: Column(children: [
              Text('Total Predicted Yield', style: TextStyle(color: Colors.teal.shade100, fontSize: 13, letterSpacing: 1.0)),
              const SizedBox(height: 8),
              Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(
                  result.predictedYield.toStringAsFixed(1),
                  style: const TextStyle(color: Colors.white, fontSize: 64, fontWeight: FontWeight.w900, height: 1.0),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 10, left: 6),
                  child: Text(result.yieldUnit, style: const TextStyle(color: Colors.white70, fontSize: 18, fontWeight: FontWeight.w500)),
                ),
              ]),
              const SizedBox(height: 12),
              // Variance pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                decoration: BoxDecoration(
                  color: isPositive ? Colors.green.withValues(alpha: 0.25) : Colors.red.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: isPositive ? Colors.green.shade400 : Colors.red.shade400),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(
                    isPositive ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                    color: isPositive ? Colors.green.shade300 : Colors.red.shade300,
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${isPositive ? '+' : ''}${result.variancePercent.toStringAsFixed(1)}% vs regional avg',
                    style: TextStyle(
                      color: isPositive ? Colors.green.shade300 : Colors.red.shade300,
                      fontWeight: FontWeight.bold, fontSize: 13,
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 20),
              // Stats row
              Row(children: [
                Expanded(child: _StatChip(label: 'Confidence', value: '${result.confidence.toStringAsFixed(0)}%', icon: Icons.verified_outlined)),
                const SizedBox(width: 8),
                Expanded(child: _StatChip(label: 'Grade', value: result.grade, icon: Icons.grade_outlined)),
                const SizedBox(width: 8),
                Expanded(child: _StatChip(label: 'Per Hectare', value: '${result.yieldPerHectare.toStringAsFixed(1)} ${result.yieldUnit}', icon: Icons.landscape_outlined)),
              ]),
            ]),
          ),
          const SizedBox(height: 20),

          // ─── CROP BADGE ──────────────────────────────────────────────────
          Container(
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(children: [
              Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.teal.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
                child: const Icon(Icons.eco_rounded, color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: 12),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(result.crop, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 16)),
                Text('${result.area.toStringAsFixed(1)} ha · ${result.season} · ${result.soil}',
                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
              ]),
            ]),
          ),
          const SizedBox(height: 20),

          // ─── FACTOR ANALYSIS ─────────────────────────────────────────────
          _DashCard(
            title: '🔍 Impact Factors',
            child: Column(
              children: result.factorAnalysis.map((f) => _FactorBar(factor: f)).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // ─── AI RECOMMENDATIONS ──────────────────────────────────────────
          _DashCard(
            title: '💡 AI Recommendations',
            child: Column(
              children: List.generate(result.recommendations.length, (i) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: 26, height: 26,
                    decoration: BoxDecoration(color: Colors.teal.withValues(alpha: 0.2), shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: Text('${i + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(result.recommendations[i],
                      style: const TextStyle(color: AppColors.textPrimary, fontSize: 13, height: 1.5))),
                ]),
              )),
            ),
          ),
          const SizedBox(height: 16),

          // ─── NEW PREDICTION BUTTON ────────────────────────────────────────
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: () => Get.toNamed(AppRoutes.yield_),
              icon: const Icon(Icons.refresh_rounded, color: Colors.teal),
              label: const Text('New Prediction', style: TextStyle(color: Colors.teal, fontWeight: FontWeight.w700)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Colors.teal),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

// ─── Shared Dashboard Card ────────────────────────────────────────────────────
class _DashCard extends StatelessWidget {
  final String title;
  final Widget child;
  const _DashCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 15)),
        const SizedBox(height: 16),
        child,
      ]),
    );
  }
}

// ─── Factor Progress Bar ──────────────────────────────────────────────────────
class _FactorBar extends StatelessWidget {
  final FactorAnalysis factor;
  const _FactorBar({required this.factor});

  @override
  Widget build(BuildContext context) {
    final Color barColor = factor.isInverse
        ? Color.lerp(Colors.green, Colors.red, factor.score)!
        : Color.lerp(Colors.red, Colors.green, factor.score)!;

    final String percentage = '${(factor.score * 100).toStringAsFixed(0)}%';

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(factor.label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          Row(children: [
            if (factor.isInverse) const Text('↓ lower = better  ', style: TextStyle(color: AppColors.textMuted, fontSize: 10)),
            Text(percentage, style: TextStyle(color: barColor, fontWeight: FontWeight.bold, fontSize: 13)),
          ]),
        ]),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: factor.score,
            minHeight: 8,
            backgroundColor: AppColors.border,
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
          ),
        ),
      ]),
    );
  }
}

// ─── Stat Chip ────────────────────────────────────────────────────────────────
class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _StatChip({required this.label, required this.value, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(children: [
        Icon(icon, color: AppColors.primary, size: 18),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 13), textAlign: TextAlign.center),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 10), textAlign: TextAlign.center),
      ]),
    );
  }
}
