// lib/data/models/yield_result_model.dart

class FactorAnalysis {
  final String label;
  final double score; // 0.0 – 1.0
  final bool isInverse; // true = low score is GOOD (e.g. Pest Risk)

  const FactorAnalysis({
    required this.label,
    required this.score,
    required this.isInverse,
  });
}

class YieldResultModel {
  final String crop;
  final double area;
  final String season;
  final String soil;
  final String irrigation;
  final String fertilizer;
  final double rainfall;
  final double temperature;
  final double humidity;
  final double ph;
  final double nitrogen;
  final double phosphorus;
  final double potassium;

  // Results
  final double predictedYield;
  final String yieldUnit;
  final double yieldPerHectare;
  final double averageYield;
  final double variancePercent;
  final double confidence;
  final String grade;
  final List<FactorAnalysis> factorAnalysis;
  final List<String> recommendations;
  final DateTime timestamp;

  YieldResultModel({
    required this.crop,
    required this.area,
    required this.season,
    required this.soil,
    required this.irrigation,
    required this.fertilizer,
    required this.rainfall,
    required this.temperature,
    required this.humidity,
    required this.ph,
    required this.nitrogen,
    required this.phosphorus,
    required this.potassium,
    required this.predictedYield,
    required this.yieldUnit,
    required this.yieldPerHectare,
    required this.averageYield,
    required this.variancePercent,
    required this.confidence,
    required this.grade,
    required this.factorAnalysis,
    required this.recommendations,
    required this.timestamp,
  });

  factory YieldResultModel.fromJson(Map<String, dynamic> json, Map<String, dynamic> input) {
    final area = double.tryParse(input['area']?.toString() ?? '') ?? 1.0;
    final crop = input['crop']?.toString() ?? '';
    final baseYield = _baseYieldMap[crop] ?? 3.0;

    final yieldTonsPerHa = (json['predicted_yield_tonnes_per_ha'] ?? 0.0).toDouble();
    final isSugarcane = crop == 'Sugarcane';
    final yieldUnit = isSugarcane ? 'tonnes' : 'quintals';

    final yieldPerHectare = isSugarcane ? yieldTonsPerHa : yieldTonsPerHa * 10;
    final totalPredicted = yieldPerHectare * area;

    final avgTotal = baseYield * area;
    final variance = totalPredicted > 0 ? ((totalPredicted - avgTotal) / avgTotal) * 100 : 0.0;

    final rainfall   = double.tryParse(input['rainfall']?.toString() ?? '') ?? 800.0;
    final nitrogen   = double.tryParse(input['nitrogen']?.toString() ?? '') ?? 80.0;
    final phosphorus = double.tryParse(input['phosphorus']?.toString() ?? '') ?? 40.0;
    final potassium  = double.tryParse(input['potassium']?.toString() ?? '') ?? 40.0;
    final humidity   = double.tryParse(input['humidity']?.toString() ?? '') ?? 65.0;
    final temperature = double.tryParse(input['temperature']?.toString() ?? '') ?? 28.0;

    return YieldResultModel(
      crop: crop,
      area: area,
      season: input['season']?.toString() ?? '',
      soil: input['soil']?.toString() ?? '',
      irrigation: input['irrigation']?.toString() ?? '',
      fertilizer: input['fertilizer']?.toString() ?? '',
      rainfall: rainfall,
      temperature: temperature,
      humidity: humidity,
      ph: double.tryParse(input['ph']?.toString() ?? '') ?? 6.5,
      nitrogen: nitrogen,
      phosphorus: phosphorus,
      potassium: potassium,
      predictedYield: double.parse(totalPredicted.toStringAsFixed(2)),
      yieldUnit: yieldUnit,
      yieldPerHectare: double.parse(yieldPerHectare.toStringAsFixed(2)),
      averageYield: avgTotal,
      variancePercent: double.parse(variance.toStringAsFixed(1)),
      confidence: 89.3,
      grade: _computeGrade(variance),
      factorAnalysis: _computeFactors(
        rainfall: rainfall, temperature: temperature, humidity: humidity,
        nitrogen: nitrogen, phosphorus: phosphorus, potassium: potassium,
        irrigation: input['irrigation'] ?? '',
      ),
      recommendations: _defaultRecs(crop, input),
      timestamp: DateTime.tryParse(json['timestamp'] ?? '') ?? DateTime.now(),
    );
  }

  // Mock result for UI testing when network is unavailable
  static YieldResultModel mock(Map<String, dynamic> form) {
    final crop = form['crop'] ?? 'Wheat';
    final area = double.tryParse(form['area']?.toString() ?? '1') ?? 1.0;
    final baseYield = _baseYieldMap[crop] ?? 3.0;
    final rainfall = double.tryParse(form['rainfall']?.toString() ?? '800') ?? 800.0;
    final nitrogen = double.tryParse(form['nitrogen']?.toString() ?? '80') ?? 80.0;
    final phosphorus = double.tryParse(form['phosphorus']?.toString() ?? '40') ?? 40.0;
    final potassium = double.tryParse(form['potassium']?.toString() ?? '40') ?? 40.0;
    final humidity = double.tryParse(form['humidity']?.toString() ?? '65') ?? 65.0;
    final temperature = double.tryParse(form['temperature']?.toString() ?? '28') ?? 28.0;
    final irrigation = form['irrigation'] ?? '';

    final factor = 1 + (nitrogen - 80) / 500 + (rainfall - 800) / 10000;
    final predicted = (baseYield * area * factor.clamp(0.6, 1.4));
    final variance = ((predicted - baseYield * area) / (baseYield * area)) * 100;

    return YieldResultModel(
      crop: crop,
      area: area,
      season: form['season'] ?? '',
      soil: form['soil'] ?? '',
      irrigation: irrigation,
      fertilizer: form['fertilizer'] ?? '',
      rainfall: rainfall,
      temperature: temperature,
      humidity: humidity,
      ph: double.tryParse(form['ph']?.toString() ?? '6.5') ?? 6.5,
      nitrogen: nitrogen,
      phosphorus: phosphorus,
      potassium: potassium,
      predictedYield: double.parse(predicted.toStringAsFixed(2)),
      yieldUnit: crop == 'Sugarcane' ? 'tonnes' : 'quintals',
      yieldPerHectare: double.parse((predicted / area).toStringAsFixed(2)),
      averageYield: double.parse((baseYield * area).toStringAsFixed(2)),
      variancePercent: double.parse(variance.toStringAsFixed(1)),
      confidence: 89.3,
      grade: _computeGrade(variance),
      factorAnalysis: _computeFactors(
        rainfall: rainfall, temperature: temperature, humidity: humidity,
        nitrogen: nitrogen, phosphorus: phosphorus, potassium: potassium,
        irrigation: irrigation,
      ),
      recommendations: _defaultRecs(crop, form),
      timestamp: DateTime.now(),
    );
  }

  static String _computeGrade(double variance) {
    if (variance >= 20) return 'A+';
    if (variance >= 10) return 'A';
    if (variance >= 0) return 'B';
    return 'C';
  }

  static List<FactorAnalysis> _computeFactors({
    required double rainfall,
    required double temperature,
    required double humidity,
    required double nitrogen,
    required double phosphorus,
    required double potassium,
    required String irrigation,
  }) {
    // Normalize each factor to 0.0–1.0
    final climateSuit = (rainfall / 1500).clamp(0.0, 1.0);
    final soilNutrient = ((nitrogen / 200 + phosphorus / 100 + potassium / 100) / 3).clamp(0.0, 1.0);
    final waterAvail = irrigation.isNotEmpty && irrigation != 'Rainfed' ? 0.85 : 0.50;
    final tempScore = temperature >= 20 && temperature <= 35 ? 1.0 - ((temperature - 27).abs() / 15) : 0.3;
    final humidityScore = (humidity / 100).clamp(0.0, 1.0);
    final pestRisk = (humidity > 70 ? 0.7 : 0.3).clamp(0.0, 1.0); // isInverse

    return [
      FactorAnalysis(label: 'Climate Suitability', score: climateSuit.clamp(0.0, 1.0), isInverse: false),
      FactorAnalysis(label: 'Soil Nutrient Index', score: soilNutrient.clamp(0.0, 1.0), isInverse: false),
      FactorAnalysis(label: 'Water Availability', score: waterAvail.clamp(0.0, 1.0), isInverse: false),
      FactorAnalysis(label: 'Temperature Score', score: tempScore.clamp(0.0, 1.0), isInverse: false),
      FactorAnalysis(label: 'Humidity Level', score: humidityScore.clamp(0.0, 1.0), isInverse: false),
      FactorAnalysis(label: 'Pest Risk', score: pestRisk.clamp(0.0, 1.0), isInverse: true),
    ];
  }

  Map<String, dynamic> toJson() => {
    'crop': crop,
    'area': area,
    'season': season,
    'predictedYield': predictedYield,
    'yieldUnit': yieldUnit,
    'confidence': confidence,
    'grade': grade,
    'timestamp': timestamp.toIso8601String(),
    'type': 'yield',
  };

  static const Map<String, double> _baseYieldMap = {
    'Cotton': 1.8, 'Maize': 5.1, 'Potato': 18.0,
    'Rice': 4.5, 'Soybean': 2.6, 'Sugarcane': 65.0,
    'Tomato': 22.0, 'Wheat': 3.2,
  };

  static List<String> _defaultRecs(String crop, Map<String, dynamic> form) => [
    'Apply ${form['fertilizer'] ?? 'balanced NPK'} fertilizer at sowing stage for optimal $crop growth.',
    'Maintain soil pH between 6.0–7.5 using lime or sulfur amendments as needed.',
    'Ensure ${form['irrigation'] ?? 'adequate'} irrigation every 7–10 days during the vegetative stage.',
    'Scout for pest activity weekly after monsoon onset; use integrated pest management strategies.',
    'Harvest when grain moisture content drops below 14% to minimize post-harvest losses.',
  ];
}
