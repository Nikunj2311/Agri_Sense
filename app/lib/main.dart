// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/app_routes.dart';
import 'core/constants/app_constants.dart';
import 'data/services/api_service.dart';
import 'data/services/history_service.dart';
import 'data/services/auth_service.dart';
import 'voice_assistant/voice_widget.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await dotenv.load(fileName: ".env");
  } catch (e) {
    debugPrint("Warning: Could not load .env file");
  }

  // Status bar style
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
  ));

  // Lock to portrait
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Register global services
  Get.put(ApiService(), permanent: true);
  Get.put(HistoryService(), permanent: true);
  Get.put(AuthService(), permanent: true);

  runApp(const AgriSenseAIApp());
}

class AgriSenseAIApp extends StatelessWidget {
  const AgriSenseAIApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      initialRoute: AppRoutes.home,
      getPages: AppRoutes.pages,
      defaultTransition: Transition.cupertino,
      // Wrap every screen with VoiceAssistantWidget so the mic FAB
      // persists across all routes automatically.
      builder: (context, child) => VoiceAssistantWidget(child: child!),
    );
  }
}

