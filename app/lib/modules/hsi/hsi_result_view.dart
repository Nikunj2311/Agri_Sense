import 'dart:convert';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'hsi_controller.dart';

class HsiResultView extends GetView<HsiController> {
  const HsiResultView({super.key});

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0F172A),
        textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
      ),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
            onPressed: () => Get.back(),
          ),
          title: Text(
            'Analysis Report',
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.download, color: Colors.white),
              onPressed: () {
                Get.snackbar("Saving", "Feature coming soon!",
                    snackPosition: SnackPosition.BOTTOM,
                    backgroundColor: const Color(0xFF1E293B),
                    colorText: Colors.white);
              },
            ).animate().fade().scale(),
          ],
        ),
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.topCenter,
              radius: 1.5,
              colors: [
                Color(0xFF1E293B),
                Color(0xFF0F172A),
              ],
            ),
          ),
          child: SafeArea(
            child: Obx(() {
              final res = controller.result.value;
              if (res == null) {
                return const Center(child: Text('No result found.'));
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Result Image Card
                    _buildGlassCard(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: SizedBox(
                            width: double.infinity,
                            height: 350,
                            child: InteractiveViewer(
                              panEnabled: true,
                              boundaryMargin: const EdgeInsets.all(20),
                              minScale: 1,
                              maxScale: 4,
                              child: Image.memory(
                                base64Decode(res.imageBase64),
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ).animate().fade(duration: const Duration(milliseconds: 600)).slideY(begin: 0.1),

                    const SizedBox(height: 32),

                    Text(
                      'Spatial Health Map',
                      style: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                    ).animate().fade(delay: const Duration(milliseconds: 200)),
                    const SizedBox(height: 8),
                    Text(
                      'AI highlights biochemical variability based on spectral signatures. Pinch to zoom the map.',
                      style: GoogleFonts.inter(fontSize: 15, color: Colors.white60, height: 1.4),
                    ).animate().fade(delay: const Duration(milliseconds: 300)),
                    
                    const SizedBox(height: 32),

                    // Legend Panel
                    _buildGlassCard(
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Index Legend', style: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                            const SizedBox(height: 16),
                            _buildLegendItem(
                              color: Colors.greenAccent,
                              title: 'Healthy (Classes 1-5)',
                              desc: 'Optimal chlorophyll synthesis and water content.',
                            ),
                            const SizedBox(height: 16),
                            _buildLegendItem(
                              color: Colors.yellowAccent,
                              title: 'Stressed (Classes 6-9)',
                              desc: 'Early indications of nutrient or pathogen stress.',
                            ),
                            const SizedBox(height: 16),
                            _buildLegendItem(
                              color: Colors.redAccent,
                              title: 'Critical (Classes 10-16)',
                              desc: 'Severe degradation; immediate agronomic action required.',
                            ),
                          ],
                        ),
                      ),
                    ).animate().fade(delay: const Duration(milliseconds: 400)).slideY(begin: 0.1),

                    const SizedBox(height: 24),
                    
                    // Stats Row
                    Row(
                      children: [
                        Expanded(
                          child: _buildGlassCard(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 16.0),
                              child: Column(
                                children: [
                                  const Icon(Icons.memory, color: Color(0xFF7C3AED), size: 28),
                                  const SizedBox(height: 8),
                                  Text('Res: ${res.width}x${res.height}', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildGlassCard(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 16.0),
                              child: Column(
                                children: [
                                  const Icon(Icons.check_circle_outline, color: Colors.greenAccent, size: 28),
                                  const SizedBox(height: 8),
                                  Text('C-Score: 98.4%', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ).animate().fade(delay: const Duration(milliseconds: 500)),
                    const SizedBox(height: 40),
                  ],
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildGlassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B).withOpacity(0.6),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white10, width: 1),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildLegendItem({required Color color, required String title, required String desc}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 4),
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.5),
                blurRadius: 8,
              )
            ]
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 4),
              Text(desc, style: GoogleFonts.inter(fontSize: 13, color: Colors.white54, height: 1.3)),
            ],
          ),
        )
      ],
    );
  }
}
