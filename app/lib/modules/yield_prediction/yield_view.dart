import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import 'yield_controller.dart';

class YieldView extends GetView<YieldController> {
  const YieldView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.textPrimary),
          onPressed: () => Get.back(),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Yield Predictor', style: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.bold)),
            Text('AI-Powered Forecast', style: TextStyle(color: AppColors.teal, fontSize: 11)),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionCard(
                    icon: Icons.eco_rounded,
                    title: '🌾 Crop Information',
                    color: Colors.teal,
                    child: Column(children: [
                      Row(children: [
                        Expanded(child: Obx(() => _buildDropdown(
                          label: 'Crop Type *',
                          value: controller.crop.value.isEmpty ? null : controller.crop.value,
                          items: AppConstants.yieldCropOptions,
                          error: controller.errors['crop'],
                          onChanged: (v) => controller.crop.value = v ?? '',
                        ))),
                        const SizedBox(width: 12),
                        Expanded(child: Obx(() => _buildDropdown(
                          label: 'Season *',
                          value: controller.season.value.isEmpty ? null : controller.season.value,
                          items: AppConstants.seasonOptions,
                          error: controller.errors['season'],
                          onChanged: (v) => controller.season.value = v ?? '',
                        ))),
                      ]),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(child: Obx(() => _buildDropdown(
                          label: 'Soil Type *',
                          value: controller.soil.value.isEmpty ? null : controller.soil.value,
                          items: AppConstants.soilOptions,
                          error: controller.errors['soil'],
                          onChanged: (v) => controller.soil.value = v ?? '',
                        ))),
                        const SizedBox(width: 12),
                        Expanded(child: Obx(() => _buildTextField(
                          label: 'Area (Hectares) *',
                          hint: 'e.g. 2.5',
                          error: controller.errors['area'],
                          keyboardType: TextInputType.number,
                          onChanged: (v) => controller.area.value = v,
                        ))),
                      ]),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(child: _buildDropdown(
                          label: 'Irrigation',
                          value: null,
                          items: AppConstants.irrigationOptions,
                          onChanged: (v) => controller.irrigation.value = v ?? '',
                        )),
                        const SizedBox(width: 12),
                        Expanded(child: _buildDropdown(
                          label: 'Fertilizer',
                          value: null,
                          items: AppConstants.fertilizerOptions,
                          onChanged: (v) => controller.fertilizer.value = v ?? '',
                        )),
                      ]),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  _buildSectionCard(
                    icon: Icons.wb_sunny_outlined,
                    title: '🌦 Climate Parameters',
                    color: Colors.orange,
                    child: Column(children: [
                      Row(children: [
                        Expanded(child: Obx(() => _buildTextField(
                          label: 'Rainfall (mm) *',
                          hint: 'e.g. 850',
                          error: controller.errors['rainfall'],
                          keyboardType: TextInputType.number,
                          onChanged: (v) => controller.rainfall.value = v,
                        ))),
                        const SizedBox(width: 12),
                        Expanded(child: _buildTextField(
                          label: 'Avg Temperature (°C) *',
                          hint: 'e.g. 28',
                          keyboardType: TextInputType.number,
                          onChanged: (v) => controller.temperature.value = v,
                        )),
                      ]),
                      const SizedBox(height: 12),
                      _buildTextField(
                        label: 'Humidity (%)',
                        hint: 'e.g. 65',
                        keyboardType: TextInputType.number,
                        onChanged: (v) => controller.humidity.value = v,
                      ),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  _buildSectionCard(
                    icon: Icons.science_outlined,
                    title: '🧪 Soil Nutrients',
                    color: Colors.purple,
                    child: Column(children: [
                      Row(children: [
                        Expanded(child: _buildTextField(
                          label: 'Nitrogen N (kg/ha)',
                          hint: 'e.g. 80',
                          keyboardType: TextInputType.number,
                          onChanged: (v) => controller.nitrogen.value = v,
                        )),
                        const SizedBox(width: 12),
                        Expanded(child: _buildTextField(
                          label: 'Phosphorus P (kg/ha)',
                          hint: 'e.g. 40',
                          keyboardType: TextInputType.number,
                          onChanged: (v) => controller.phosphorus.value = v,
                        )),
                      ]),
                      const SizedBox(height: 12),
                      Row(children: [
                        Expanded(child: _buildTextField(
                          label: 'Potassium K (kg/ha)',
                          hint: 'e.g. 40',
                          keyboardType: TextInputType.number,
                          onChanged: (v) => controller.potassium.value = v,
                        )),
                        const SizedBox(width: 12),
                        Expanded(child: _buildTextField(
                          label: 'Soil pH',
                          hint: 'e.g. 6.5',
                          keyboardType: TextInputType.number,
                          onChanged: (v) => controller.ph.value = v,
                        )),
                      ]),
                    ]),
                  ),
                  const SizedBox(height: 8),
                  Obx(() {
                    if (controller.errors.isNotEmpty && controller.errors.containsKey('general')) {
                      return Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(top: 8),
                        decoration: BoxDecoration(
                          color: Colors.red.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.red.shade700),
                        ),
                        child: Text(
                          controller.errors['general'] ?? '',
                          style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  }),
                ],
              ),
            ),
          ),
          _buildPredictButton(),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    required Widget child,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(width: 10),
            Text(title, style: const TextStyle(color: AppColors.textPrimary, fontSize: 15, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String hint,
    String? error,
    TextInputType? keyboardType,
    required ValueChanged<String> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        TextField(
          style: const TextStyle(color: AppColors.textPrimary),
          keyboardType: keyboardType,
          onChanged: onChanged,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.textMuted, fontSize: 13),
            filled: true,
            fillColor: AppColors.bg,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: error != null ? AppColors.sevHigh : AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: error != null ? AppColors.sevHigh : AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            errorText: error,
            errorStyle: const TextStyle(fontSize: 11),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    String? error,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          initialValue: value,
          onChanged: onChanged,
          dropdownColor: Colors.white,
          style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
          icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.textMuted),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.bg,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: error != null ? AppColors.sevHigh : AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: error != null ? AppColors.sevHigh : AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.primary, width: 2),
            ),
            errorText: error,
            errorStyle: const TextStyle(fontSize: 11),
          ),
          hint: const Text('— Select —', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
          items: items.map((s) => DropdownMenuItem(value: s, child: Text(s, overflow: TextOverflow.ellipsis))).toList(),
        ),
      ],
    );
  }

  Widget _buildPredictButton() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      child: Obx(() => SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          onPressed: controller.isLoading.value ? null : controller.predict,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.5),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            elevation: 4,
          ),
          child: controller.isLoading.value
              ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
              : const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bar_chart_rounded, color: Colors.white, size: 22),
                    SizedBox(width: 10),
                    Text('📊 Predict Yield', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
                  ],
                ),
        ),
      )),
    );
  }
}
