import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import 'history_controller.dart';

class HistoryView extends GetView<HistoryController> {
  const HistoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('History'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_rounded), onPressed: () => Get.back()),
        actions: [
          Obx(() => controller.service.items.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.delete_sweep_rounded, color: AppColors.sevHigh),
                  onPressed: () => _confirmClear(context),
                )
              : const SizedBox()),
        ],
      ),
      body: Obx(() {
        final items = controller.service.items;
        if (items.isEmpty) {
          return const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('📋', style: TextStyle(fontSize: 56)),
            SizedBox(height: 16),
            Text('No history yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
            SizedBox(height: 8),
            Text('Your disease detections and yield\npredictions will appear here',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13), textAlign: TextAlign.center),
          ]));
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final item = items[i];
            final isDisease = item.type == 'disease';
            return Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0,2))],
              ),
              child: Row(children: [
                Container(
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    gradient: isDisease ? AppColors.primaryGradient : AppColors.tealGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Icon(
                      isDisease ? Icons.science : Icons.bar_chart,
                      color: AppColors.primaryDark,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(item.title,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(item.subtitle,
                      style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(
                    DateFormat('dd MMM yyyy • hh:mm a').format(item.timestamp),
                    style: const TextStyle(fontSize: 10, color: AppColors.textMuted),
                  ),
                ])),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDisease ? AppColors.primaryLight : AppColors.tealLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    isDisease ? 'Disease' : 'Yield',
                    style: TextStyle(
                      fontSize: 10, fontWeight: FontWeight.w600,
                      color: isDisease ? AppColors.primaryDark : AppColors.tealDark,
                    ),
                  ),
                ),
              ]),
            );
          },
        );
      }),
    );
  }

  void _confirmClear(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Clear History'),
        content: const Text('Are you sure you want to delete all history?'),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () { Get.back(); controller.clearAll(); },
            child: const Text('Clear', style: TextStyle(color: AppColors.sevHigh)),
          ),
        ],
      ),
    );
  }
}
