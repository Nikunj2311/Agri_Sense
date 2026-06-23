// lib/voice_assistant/voice_constants.dart

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

String get kGroqApiKey => dotenv.env['GROQ_API_KEY'] ?? '';
const String kGroqModel = "llama-3.3-70b-versatile";
const String kGroqEndpoint = "https://api.groq.com/openai/v1/chat/completions";

const Color kPrimaryColor = Color(0xFF6C63FF);
const Color kDarkBg = Color(0xFF1A1A2E);
const Color kCardBg = Color(0xFF16213E);

const List<Map<String, String>> kSupportedLanguages = [
  {'code': 'hi-IN', 'name': 'हिंदी'},
  {'code': 'en-IN', 'name': 'English'},
  {'code': 'gu-IN', 'name': 'ગુજરાતી'},
  {'code': 'mr-IN', 'name': 'मराठी'},
  {'code': 'ta-IN', 'name': 'தமிழ்'},
  {'code': 'te-IN', 'name': 'తెలుగు'},
  {'code': 'bn-IN', 'name': 'বাংলা'},
];
