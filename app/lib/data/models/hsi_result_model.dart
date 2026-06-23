// lib/data/models/hsi_result_model.dart

class HsiResultModel {
  final String imageBase64;
  final int height;
  final int width;

  HsiResultModel({
    required this.imageBase64,
    required this.height,
    required this.width,
  });

  factory HsiResultModel.fromJson(Map<String, dynamic> json) {
    return HsiResultModel(
      imageBase64: json['image'] ?? '',
      height: json['height'] ?? 0,
      width: json['width'] ?? 0,
    );
  }
}
