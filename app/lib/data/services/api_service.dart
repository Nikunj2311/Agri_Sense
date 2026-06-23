// lib/data/services/api_service.dart

import 'dart:io';
import 'package:dio/dio.dart';
import 'package:get/get.dart' hide Response, FormData, MultipartFile;
import '../models/disease_result_model.dart';
import '../models/yield_result_model.dart';
import '../models/treatment_model.dart';
import '../models/scheme_model.dart';
import '../models/hsi_result_model.dart';
import '../../core/constants/app_constants.dart';

class ApiService extends GetxService {
  late final Dio _dio;

  @override
  void onInit() {
    super.onInit();
    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 120),
      headers: {'Content-Type': 'application/json'},
    ));

    // Request/Response logging
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      error: true,
    ));
  }

  // ── Disease Detection ─────────────────────────────────────────────────
  Future<DiseaseResultModel?> detectDisease({
    required File imageFile,
    String? cropType,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          imageFile.path,
          filename: 'leaf_image.jpg',
        ),
      });

      final response = await _dio.post(
        AppConstants.detectEndpoint,
        data: formData,
      );

      if (response.statusCode == 200) {
        return DiseaseResultModel.fromJson(
          response.data,
          imagePath: imageFile.path,
        );
      }
      return null;
    } on DioException catch (e) {
      _handleError(e);
      return null;
    }
  }

  // ── Yield Prediction ──────────────────────────────────────────────────
  // NOTE: UI dropdown values in app_constants.dart now match backend encodings exactly.
  // No translation needed — values are passed through directly.
  Future<YieldResultModel?> predictYield(Map<String, dynamic> formData) async {
    try {
      final body = {
        'Crop_Type': formData['crop'],
        'Area_Hectares': double.tryParse(formData['area'].toString()) ?? 0,
        'Season': formData['season'],
        'Soil_Type': formData['soil'],
        'Irrigation_Method': formData['irrigation'] ?? '',
        'Fertilizer_Type': formData['fertilizer'] ?? '',
        'Annual_rainfail': double.tryParse(formData['rainfall'].toString()) ?? 0,
        'Avg_temp': double.tryParse(formData['temperature'].toString()) ?? 0,
        'Humidity': double.tryParse(formData['humidity'].toString()) ?? 0,
        'N': double.tryParse(formData['nitrogen'].toString()) ?? 0,
        'P': double.tryParse(formData['phosphorus'].toString()) ?? 0,
        'K': double.tryParse(formData['potassium'].toString()) ?? 0,
      };

      final response = await _dio.post(AppConstants.predictEndpoint, data: body);

      if (response.statusCode == 200) {
        return YieldResultModel.fromJson(response.data, formData);
      }
      return null;
    } on DioException catch (e) {
      _handleError(e);
      return null;
    }
  }

  // ── AI Crop Doctor (Treatment Plan) ───────────────────────────────────
  Future<TreatmentResponse?> generateTreatmentPlan(TreatmentRequest request) async {
    try {
      final response = await _dio.post(
        AppConstants.treatmentEndpoint,
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        return TreatmentResponse.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      _handleError(e);
      return null;
    }
  }

  // ── Government Scheme Matchmaker ──────────────────────────────────────
  Future<SchemeMatchResponse?> matchSchemes(SchemeMatchRequest request) async {
    try {
      final response = await _dio.post(
        AppConstants.matchEndpoint,
        data: request.toJson(),
      );

      if (response.statusCode == 200) {
        return SchemeMatchResponse.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      _handleError(e);
      return null;
    }
  }

  // ── HSI Analysis ──────────────────────────────────────────────────────
  Future<HsiResultModel?> analyzeHsiCube(File file) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          file.path,
          filename: 'cube.npy',
        ),
      });

      print('📤 Sending HSI Request to: ${AppConstants.baseUrl}${AppConstants.analyzeHsiEndpoint}');
      final response = await _dio.post(
        AppConstants.analyzeHsiEndpoint,
        data: formData,
      );
      print('📥 HSI Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        return HsiResultModel.fromJson(response.data);
      }
      return null;
    } on DioException catch (e) {
      _handleError(e);
      return null;
    }
  }

  // ── Health Check ──────────────────────────────────────────────────────
  Future<bool> checkHealth() async {
    try {
      final response = await _dio.get(AppConstants.healthEndpoint);
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ── Error Handler ─────────────────────────────────────────────────────
  void _handleError(DioException e) {
    String message = 'Something went wrong';
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.connectionError) {
      message = 'Backend se connect nahi ho pa raha. Check karo backend run ho raha hai.';
    } else if (e.response?.statusCode == 500) {
      message = 'Server error. ML model ko check karo.';
    } else if (e.response?.statusCode == 404) {
      message = 'API Route not found (404). Check if the backend is updated and running.';
    } else if (e.response?.statusCode == 400) {
      message = 'Invalid request. Form data check karo.';
    }
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
