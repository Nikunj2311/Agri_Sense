// lib/data/models/disease_result_model.dart

class DiseaseResultModel {
  final String disease;
  final double confidence;
  final String severity;
  final String pathogen;
  final String crop;
  final List<String> symptoms;
  final List<String> treatments;
  final String prevention;
  final int affectedArea;
  final String? imageLocalPath;
  final DateTime timestamp;

  DiseaseResultModel({
    required this.disease,
    required this.confidence,
    required this.severity,
    required this.pathogen,
    required this.crop,
    required this.symptoms,
    required this.treatments,
    required this.prevention,
    required this.affectedArea,
    this.imageLocalPath,
    required this.timestamp,
  });

  factory DiseaseResultModel.fromJson(Map<String, dynamic> json, {String? imagePath}) {
    List<String> parsedSymptoms = [];
    if (json['visual_symptoms'] != null) parsedSymptoms.add(json['visual_symptoms']);
    if (json['identified_issues'] is List) {
      parsedSymptoms.addAll(List<String>.from(json['identified_issues']));
    }
    
    List<String> parsedTreatments = [];
    if (json['recommendations'] != null) parsedTreatments.add(json['recommendations']);

    return DiseaseResultModel(
      disease: json['most_probable_disease'] ?? 'Unknown',
      confidence: ((json['crop_health_probability'] ?? 0.0) * 100).toDouble(),
      severity: 'Analyzed', 
      pathogen: json['weather_causes'] ?? 'Environmental or Pathogenic Factor',
      crop: json['identified_crop'] ?? 'Unknown',
      symptoms: parsedSymptoms.isEmpty ? ['No visual symptoms identified.'] : parsedSymptoms,
      treatments: parsedTreatments.isEmpty ? ['Regular monitoring recommended.'] : parsedTreatments,
      prevention: json['confidence_description'] ?? 'Maintain optimal field conditions.',
      affectedArea: 35, 
      imageLocalPath: imagePath,
      timestamp: DateTime.now(),
    );
  }

  // Mock data for UI testing (backend nahi hai abhi)
  factory DiseaseResultModel.mock({String crop = 'Tomato', String? imagePath}) {
    return DiseaseResultModel(
      disease: 'Tomato Late Blight',
      confidence: 94.7,
      severity: 'Moderate',
      pathogen: 'Phytophthora infestans',
      crop: crop.isEmpty ? 'Tomato' : crop,
      symptoms: [
        'Dark brown lesions on leaves',
        'White fungal growth on undersides',
        'Rapid tissue necrosis',
      ],
      treatments: [
        'Apply copper-based fungicide immediately',
        'Remove and destroy infected plant parts',
        'Improve air circulation around plants',
        'Avoid overhead watering',
      ],
      prevention:
          'Use disease-resistant varieties. Maintain proper plant spacing. Apply preventive fungicides during humid conditions.',
      affectedArea: 35,
      imageLocalPath: imagePath,
      timestamp: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'disease': disease,
    'confidence': confidence,
    'severity': severity,
    'pathogen': pathogen,
    'crop': crop,
    'symptoms': symptoms,
    'treatments': treatments,
    'prevention': prevention,
    'affected_area': affectedArea,
    'imageLocalPath': imageLocalPath,
    'timestamp': timestamp.toIso8601String(),
    'type': 'disease',
  };
}
