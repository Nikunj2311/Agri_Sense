import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import 'disease_controller.dart';

class DiseaseView extends GetView<DiseaseController> {
  const DiseaseView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Disease Detection'),
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_rounded), onPressed: () => Get.back()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
                child: const Text('🔬 AI Diagnosis', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 8),
              const Text('Crop Disease Detection',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              const Text('Upload a photo of the affected crop leaf and our AI will diagnose the disease with 95%+ accuracy',
                  style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.4)),
            ]),
          ),
          const SizedBox(height: 24),

          // Crop Type
          const Text('Crop Type (Optional)', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          Obx(() => DropdownButtonFormField<String>(
            initialValue: controller.selectedCrop.value.isEmpty ? null : controller.selectedCrop.value,
            decoration: const InputDecoration(hintText: '— Select crop type —'),
            items: AppConstants.cropTypes.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (v) => controller.selectedCrop.value = v ?? '',
          )),
          const SizedBox(height: 20),

          // Image Upload
          const Text('Leaf Image *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          Obx(() => controller.selectedImage.value == null
              ? _UploadZone(controller: controller)
              : _ImagePreview(controller: controller)),
          const SizedBox(height: 24),

          // Analyze Button
          Obx(() => SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: controller.selectedImage.value != null && !controller.isLoading.value
                  ? controller.analyzeDisease
                  : null,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: AppColors.primary,
                disabledBackgroundColor: Colors.grey.shade200,
              ),
              child: controller.isLoading.value
                  ? Column(mainAxisSize: MainAxisSize.min, children: [
                      const SizedBox(
                        width: 20, height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      ),
                      const SizedBox(height: 8),
                      Text(controller.loadingStep.value,
                          style: const TextStyle(color: Colors.white, fontSize: 13)),
                    ])
                  : const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.search, size: 20), SizedBox(width: 8), Text('Analyze Disease', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700))]),
            ),
          )),
          const SizedBox(height: 24),

          // Tips Card
          const _InfoCard(
            title: '📸 Photography Tips',
            children: [
              '📸 Use clear, well-lit photos of affected leaves',
              '🔭 Focus on the diseased area for best results',
              '🌿 Capture the whole leaf, not just the spot',
              '📐 Keep the leaf flat and in the frame',
            ],
          ),
          const SizedBox(height: 12),

          // Model Info Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('🧠 AI Model Details', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              const SizedBox(height: 12),
              ...[
                ['Architecture', 'ResNet-50 CNN'],
                ['Training Data', '87,000+ images'],
                ['Accuracy', '95.3%'],
                ['Diseases', '50+ types'],
                ['Inference Time', '≈ 1.2 seconds'],
              ].map((row) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(row[0], style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                  Text(row[1], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                ]),
              )),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _UploadZone extends StatelessWidget {
  final DiseaseController controller;
  const _UploadZone({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32),
      decoration: BoxDecoration(
        color: AppColors.primaryBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.4), width: 2, style: BorderStyle.solid),
      ),
      child: Column(children: [
        const Text('📸', style: TextStyle(fontSize: 48)),
        const SizedBox(height: 12),
        const Text('Upload Leaf Image', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 4),
        const Text('Supports: JPG, PNG, WEBP · Max 10MB',
            style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
        const SizedBox(height: 20),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          ElevatedButton.icon(
            onPressed: controller.pickFromGallery,
            icon: const Icon(Icons.photo_library_rounded, size: 18),
            label: const Text('Gallery'),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
          ),
          const SizedBox(width: 12),
          ElevatedButton.icon(
            onPressed: controller.pickFromCamera,
            icon: const Icon(Icons.camera_alt_rounded, size: 18),
            label: const Text('Camera'),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.teal),
          ),
        ]),
      ]),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  final DiseaseController controller;
  const _ImagePreview({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
          child: Image.file(
            controller.selectedImage.value!,
            width: double.infinity,
            height: 220,
            fit: BoxFit.cover,
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            const Icon(Icons.check_circle_rounded, color: AppColors.primary, size: 18),
            const SizedBox(width: 6),
            const Expanded(child: Text('Image selected', style: TextStyle(fontSize: 12, color: AppColors.textSecondary))),
            TextButton(
              onPressed: controller.pickFromGallery,
              child: const Text('Change', style: TextStyle(color: AppColors.primary, fontSize: 12)),
            ),
            TextButton(
              onPressed: controller.removeImage,
              child: const Text('Remove', style: TextStyle(color: AppColors.sevHigh, fontSize: 12)),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final List<String> children;
  const _InfoCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
        const SizedBox(height: 10),
        ...children.map((tip) => Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(tip, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary, height: 1.4)),
        )),
      ]),
    );
  }
}
