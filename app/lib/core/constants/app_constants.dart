// lib/core/constants/app_constants.dart

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConstants {
  // ── API ──────────────────────────────────────────────────────────────
  static String get baseUrl => dotenv.env['BACKEND_URL'] ?? 'http://localhost:8000';

  static const String detectEndpoint = '/api/v1/analyze-leaf';
  static const String predictEndpoint = '/api/v1/predict-yield';
  static const String treatmentEndpoint = '/api/v1/treatment-plan';
  static const String matchEndpoint = '/api/v1/match';
  static const String healthEndpoint = '/api/v1/health';
  static const String analyzeHsiEndpoint = '/api/v1/hsi/predict';

  // ── App Info ──────────────────────────────────────────────────────────
  static const String appName = 'CropAI';
  static const String appTagline = 'Smart Crop Intelligence';
  static const String version = '1.0.0';

  // ── Storage Keys ─────────────────────────────────────────────────────
  static const String historyKey = 'crop_history';

  // ── Disease Detection ─────────────────────────────────────────────────
  static const List<String> cropTypes = [
    'Tomato', 'Potato', 'Corn', 'Wheat', 'Rice',
    'Grapes', 'Apple', 'Cotton', 'Mango', 'Other'
  ];

  // ── Yield Prediction ──────────────────────────────────────────────────
  // Values EXACTLY match backend ENCODINGS dict (predict_yield.py)
  static const List<String> yieldCropOptions = [
    'Cotton', 'Maize', 'Potato', 'Rice', 'Soybean', 'Sugarcane', 'Tomato', 'Wheat'
  ];

  static const List<String> seasonOptions = [
    'Kharif', 'Rabi', 'Zaid',
  ];

  static const List<String> soilOptions = [
    'Alluvial', 'Black', 'Clay', 'Laterite', 'Red', 'Sandy Loam'
  ];

  static const List<String> irrigationOptions = [
    'Drip', 'Flood', 'Furrow', 'Rainfed', 'Sprinkler'
  ];

  static const List<String> fertilizerOptions = [
    'DAP', 'Mixed', 'NPK Complex', 'Organic', 'Urea'
  ];

  // ── Stats (Home Screen) ───────────────────────────────────────────────
  static final List<Map<String, dynamic>> homeStats = [
    {'value': '95%+', 'label': 'Detection Accuracy', 'icon': Icons.track_changes},
    {'value': '85k+', 'label': 'Trained Images', 'icon': Icons.image_search},
    {'value': '38+', 'label': 'Disease Classes', 'icon': Icons.coronavirus},
    {'value': '<0.5s', 'label': 'Inference Time', 'icon': Icons.bolt},
  ];

  // ── Detectable Diseases (showcase) ───────────────────────────────────
  static const List<Map<String, dynamic>> detectableDiseases = [
    {'name': 'Leaf Blight', 'crop': 'Wheat', 'severity': 'High'},
    {'name': 'Powdery Mildew', 'crop': 'Grapes', 'severity': 'Medium'},
    {'name': 'Early Blight', 'crop': 'Tomato', 'severity': 'Low'},
    {'name': 'Rust Disease', 'crop': 'Corn', 'severity': 'High'},
    {'name': 'Fusarium Wilt', 'crop': 'Cotton', 'severity': 'Medium'},
    {'name': 'Anthracnose', 'crop': 'Mango', 'severity': 'Low'},
  ];
}
