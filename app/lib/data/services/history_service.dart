// lib/data/services/history_service.dart

import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/disease_result_model.dart';
import '../models/yield_result_model.dart';
import '../../core/constants/app_constants.dart';

class HistoryItem {
  final String type; // 'disease' | 'yield'
  final String title;
  final String subtitle;
  final DateTime timestamp;
  final Map<String, dynamic> data;

  HistoryItem({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.timestamp,
    required this.data,
  });

  Map<String, dynamic> toJson() => {
    'type': type,
    'title': title,
    'subtitle': subtitle,
    'timestamp': timestamp.toIso8601String(),
    'data': data,
  };

  factory HistoryItem.fromJson(Map<String, dynamic> json) => HistoryItem(
    type: json['type'],
    title: json['title'],
    subtitle: json['subtitle'],
    timestamp: DateTime.parse(json['timestamp']),
    data: json['data'],
  );
}

class HistoryService extends GetxService {
  final RxList<HistoryItem> items = <HistoryItem>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(AppConstants.historyKey) ?? [];
    items.value = raw
        .map((e) => HistoryItem.fromJson(jsonDecode(e)))
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  Future<void> saveDisease(DiseaseResultModel result) async {
    final item = HistoryItem(
      type: 'disease',
      title: result.disease,
      subtitle: '${result.crop} • ${result.confidence.toStringAsFixed(1)}% confidence',
      timestamp: result.timestamp,
      data: result.toJson(),
    );
    await _save(item);
  }

  Future<void> saveYield(YieldResultModel result) async {
    final item = HistoryItem(
      type: 'yield',
      title: '${result.crop} Yield Prediction',
      subtitle: '${result.predictedYield} ${result.yieldUnit} • ${result.area} ha',
      timestamp: result.timestamp,
      data: result.toJson(),
    );
    await _save(item);
  }

  Future<void> _save(HistoryItem item) async {
    items.insert(0, item);
    final prefs = await SharedPreferences.getInstance();
    final raw = items.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList(AppConstants.historyKey, raw);
  }

  Future<void> clearHistory() async {
    items.clear();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.historyKey);
  }
}
