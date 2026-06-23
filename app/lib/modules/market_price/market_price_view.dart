import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:get/get.dart';
import '../../core/theme/app_theme.dart';
import 'market_price_controller.dart';

class MarketPriceView extends GetView<MarketPriceController> {
  const MarketPriceView({super.key});

  @override
  Widget build(BuildContext context) {
    final searchController = TextEditingController();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Market Prices (MSP)', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: Column(
        children: [
          // Search Section
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
              borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(24), bottomRight: Radius.circular(24)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Check Current Mandi Prices', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textPrimary)),
                const SizedBox(height: 8),
                const Text('Enter a crop name (e.g. Wheat, Paddy, Tomato) to fetch live data from data.gov.in', style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: searchController,
                        decoration: InputDecoration(
                          hintText: 'Crop name...',
                          prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                          filled: true,
                          fillColor: AppColors.bg,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                        ),
                        onSubmitted: (val) => controller.searchMarketPrice(val),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Obx(() => ElevatedButton(
                      onPressed: controller.isLoading.value ? null : () {
                        controller.searchMarketPrice(searchController.text);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: controller.isLoading.value 
                          ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('Search', style: TextStyle(fontWeight: FontWeight.w700)),
                    )),
                  ],
                ),
              ],
            ),
          ),
          
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value && controller.results.isEmpty) {
                return const Center(child: CircularProgressIndicator(color: AppColors.primary));
              }
              
              if (controller.errorMessage.isNotEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 48, color: Colors.orange),
                        const SizedBox(height: 16),
                        Text(controller.errorMessage.value, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                      ],
                    ),
                  ),
                );
              }

              if (controller.results.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.query_stats, size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      const Text('Search for a crop to view market prices', style: TextStyle(color: Colors.grey, fontSize: 14)),
                    ],
                  ),
                );
              }

              return ListView(
                padding: const EdgeInsets.symmetric(vertical: 16),
                children: [
                  _AnalyticsCards(),
                  _PriceChart(),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text('Detailed Market Data', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.textPrimary)),
                  ),
                  ...controller.results.map((item) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: _PriceCard(item: item),
                      )),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _PriceCard extends StatelessWidget {
  final Map<String, dynamic> item;
  const _PriceCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final state = item['state'] ?? 'Unknown State';
    final market = item['market'] ?? 'Unknown Market';
    final price = item['modal_price'] ?? item['msp_rate'] ?? 'N/A';
    final date = item['arrival_date'] ?? item['year'] ?? '';
    final variety = item['variety'] ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(market, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16, color: AppColors.textPrimary)),
                    const SizedBox(height: 2),
                    Text(state, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: AppColors.tealLight, borderRadius: BorderRadius.circular(8)),
                child: Text('₹$price / qtl', style: const TextStyle(color: AppColors.tealDark, fontWeight: FontWeight.w800, fontSize: 14)),
              ),
            ],
          ),
          if (variety.isNotEmpty || date.isNotEmpty) ...[
            const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider(height: 1)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (variety.isNotEmpty && variety != 'Other')
                  Row(children: [
                    const Icon(Icons.grass, size: 14, color: AppColors.primary),
                    const SizedBox(width: 4),
                    Text(variety, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
                  ])
                else
                  const SizedBox(),
                if (date.isNotEmpty)
                  Row(children: [
                    const Icon(Icons.calendar_today, size: 12, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(date, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  ]),
              ],
            ),
          ]
        ],
      ),
    );
  }
}

class _AnalyticsCards extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MarketPriceController>();
    return Obx(() {
      if (controller.results.isEmpty) return const SizedBox();
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Expanded(child: _buildStatCard('Average', controller.averagePrice.value, Icons.analytics, Colors.blue)),
            const SizedBox(width: 8),
            Expanded(child: _buildStatCard('Highest', controller.highestPrice.value, Icons.arrow_upward, Colors.green)),
            const SizedBox(width: 8),
            Expanded(child: _buildStatCard('Lowest', controller.lowestPrice.value, Icons.arrow_downward, Colors.red)),
          ],
        ),
      );
    });
  }

  Widget _buildStatCard(String label, double value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
          const SizedBox(height: 2),
          Text('₹${value.toStringAsFixed(0)}', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }
}

class _PriceChart extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MarketPriceController>();
    
    return Obx(() {
      if (controller.stateAverages.isEmpty) return const SizedBox();

      // Sort and take top 5 states by string name
      final states = controller.stateAverages.keys.toList()..sort();
      final displayStates = states.take(5).toList();

      if (displayStates.isEmpty) return const SizedBox();

      double maxY = 0;
      for (var s in displayStates) {
        if (controller.stateAverages[s]! > maxY) maxY = controller.stateAverages[s]!;
      }

      return Container(
        height: 250,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Average Price by State', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.textPrimary)),
            const SizedBox(height: 16),
            Expanded(
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxY * 1.2,
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (double value, TitleMeta meta) {
                          const style = TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold, fontSize: 10);
                          String text = '';
                          if (value.toInt() >= 0 && value.toInt() < displayStates.length) {
                            text = displayStates[value.toInt()];
                            if (text.length > 5) text = '${text.substring(0, 5)}..';
                          }
                          return SideTitleWidget(
                            axisSide: meta.axisSide,
                            child: Text(text, style: style),
                          );
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barGroups: displayStates.asMap().entries.map((e) {
                    return BarChartGroupData(
                      x: e.key,
                      barRods: [
                        BarChartRodData(
                          toY: controller.stateAverages[e.value]!,
                          color: AppColors.primary,
                          width: 16,
                          borderRadius: const BorderRadius.only(topLeft: Radius.circular(4), topRight: Radius.circular(4)),
                        )
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
