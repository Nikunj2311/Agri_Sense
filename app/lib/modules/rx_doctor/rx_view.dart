import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'rx_controller.dart';
import '../../core/theme/app_theme.dart';

class RxView extends GetView<CropRxController> {
  const RxView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('AgriSense Rx', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18, color: AppColors.textPrimary)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Description
            const Text(
              'AI Crop Doctor',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.primary),
            ),
            const SizedBox(height: 8),
            const Text(
              'Describe the symptoms and let our AI generate a professional agronomic prescription schedule for recovery.',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.5),
            ),
            const SizedBox(height: 24),

            // Input Form Container
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    spreadRadius: 2,
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Crop Name
                  const Text('Crop Type', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: controller.cropController,
                    decoration: InputDecoration(
                      hintText: 'e.g., Tomato, Wheat, Mango',
                      hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Symptoms
                  const Text('Disease Symptoms', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.textSecondary)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: controller.symptomController,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Describe what you see. e.g., Brown spots on leaves with yellow halos, wilting branches...',
                      hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 14),
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.all(16),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Error Message
                  Obx(() {
                    if (controller.errorMessage.value.isNotEmpty) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                          controller.errorMessage.value,
                          style: const TextStyle(color: Colors.red, fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  }),

                  // Action Button
                  Obx(() => ElevatedButton(
                    onPressed: controller.isLoading.value ? null : controller.generatePrescription,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: controller.isLoading.value
                        ? const SizedBox(
                            width: 24, height: 24,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                          )
                        : const Text(
                            '🩺 Generate Agronomic Rx',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white),
                          ),
                  )),
                ],
              ),
            ),
            
            const SizedBox(height: 32),

            // The Prescription Pad
            Obx(() {
              if (controller.treatmentResult.value != null && !controller.isLoading.value) {
                return Column(
                  children: [
                    _buildPrescriptionPad(context, controller.treatmentResult.value!),
                    const SizedBox(height: 20),
                    // Print Button
                    OutlinedButton.icon(
                      onPressed: () {
                        Get.snackbar('Action Pending', 'PDF generation will be implemented in future version.',
                            backgroundColor: Colors.black87, colorText: Colors.white);
                      },
                      icon: const Icon(Icons.print, size: 18),
                      label: const Text('Print / Save PDF', style: TextStyle(fontWeight: FontWeight.w600)),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                );
              }
              return const SizedBox.shrink();
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildPrescriptionPad(BuildContext context, String markdownPayload) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFFFDFBF7), // Warm paper-like white
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 15, offset: const Offset(0, 8)),
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: CustomPaint(
          painter: PrescriptionPadPainter(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Medical Header Band
              Container(
                color: AppColors.teal,
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                child: const Row(
                  children: [
                    Icon(Icons.medical_services_outlined, color: Colors.white, size: 24),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AgriSense AI',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 0.5),
                          ),
                          Text(
                            'Diagnostic Prescription',
                            style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'Rₓ',
                      style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold, fontStyle: FontStyle.italic),
                    ),
                  ],
                ),
              ),

              // The rendered Markdown Content
              Padding(
                // Leave space on the left for the red margin line painted by the CustomPainter
                padding: const EdgeInsets.only(left: 45, right: 20, top: 24, bottom: 24),
                child: MarkdownBody(
                  data: markdownPayload,
                  styleSheet: MarkdownStyleSheet(
                    h1: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary, height: 1.4),
                    h2: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary, height: 1.4),
                    h3: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary, height: 1.4),
                    p: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.6),
                    listBullet: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
                    strong: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    blockquote: const TextStyle(
                      fontStyle: FontStyle.italic,
                      color: AppColors.textMuted,
                      fontSize: 13,
                    ),
                    blockquoteDecoration: const BoxDecoration(
                      border: Border(left: BorderSide(color: AppColors.border, width: 4)),
                    ),
                  ),
                ),
              ),

              // Signature Footer
              Padding(
                padding: const EdgeInsets.only(left: 45, right: 20, bottom: 30, top: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(height: 1, width: 150, color: AppColors.border),
                    const SizedBox(height: 8),
                    const Text(
                      'Electronically signed by:',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 11, fontStyle: FontStyle.italic),
                    ),
                    const Text(
                      'AgriSense AI Engine',
                      style: TextStyle(
                        fontFamily: 'cursive', // Falls back to system cursive/italic
                        color: AppColors.teal,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    Text(
                      'Date: ${DateTime.now().toLocal().toString().split(' ')[0]}',
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A CustomPainter that draws the lined aesthetic of a medical prescription pad.
class PrescriptionPadPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paintLine = Paint()
      ..color = const Color(0xFFE0E6ED) // Faint blue/grey standard paper line
      ..strokeWidth = 1.0;

    final paintMargin = Paint()
      ..color = const Color(0xFFFFCDD2) // Faint pink/red vertical margin
      ..strokeWidth = 1.5;

    // Draw horizontal lines starting below the teal header (approx 60px padding)
    const double lineSpacing = 28.0;
    for (double i = 60.0; i < size.height; i += lineSpacing) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), paintLine);
    }

    // Draw vertical margin line
    // Leaving about 30 pixels from the left
    canvas.drawLine(const Offset(30, 0), Offset(30, size.height), paintMargin);
    // Draw a very faint second red line closely parallel to the left margin
    canvas.drawLine(const Offset(34, 0), Offset(34, size.height), paintMargin..strokeWidth = 0.5);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
