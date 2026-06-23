// lib/voice_assistant/voice_widget.dart

import 'package:flutter/material.dart';
import 'voice_overlay.dart';
import 'voice_service.dart';
import 'groq_service.dart';
import 'voice_constants.dart';

class VoiceAssistantWidget extends StatefulWidget {
  final Widget child;

  const VoiceAssistantWidget({super.key, required this.child});

  @override
  State<VoiceAssistantWidget> createState() => _VoiceAssistantWidgetState();
}

class _VoiceAssistantWidgetState extends State<VoiceAssistantWidget> {
  final VoiceService _voiceService = VoiceService();
  final GroqService _groqService = GroqService();

  bool _isOpen = false;
  String _transcript = '';
  String _response = '';
  AssistantState _state = AssistantState.idle;
  String _selectedLocale = 'hi-IN';

  @override
  void initState() {
    super.initState();
    _setupVoiceCallbacks();
  }

  void _setupVoiceCallbacks() {
    _voiceService.onTranscript = (text, isFinal) {
      if (mounted) setState(() => _transcript = text);
      if (isFinal && text.isNotEmpty) {
        _handleFinalTranscript(text);
      }
    };

    _voiceService.onListeningStarted = () {
      if (mounted) setState(() => _state = AssistantState.listening);
    };

    _voiceService.onSpeakingStarted = () {
      if (mounted) setState(() => _state = AssistantState.speaking);
    };

    _voiceService.onSpeakingFinished = () {
      // Auto-listen again after speaking
      if (_isOpen && mounted) {
        setState(() => _state = AssistantState.idle);
        Future.delayed(
          const Duration(milliseconds: 500),
          () {
            if (_isOpen && mounted) _startListening();
          },
        );
      }
    };
  }

  Future<void> _startListening() async {
    if (mounted) {
      setState(() {
        _transcript = '';
        _response = '';
      });
    }
    await _voiceService.startListening(_selectedLocale);
  }

  Future<void> _handleFinalTranscript(String text) async {
    await _voiceService.stopListening();
    if (mounted) setState(() => _state = AssistantState.thinking);

    final langName = kSupportedLanguages
        .firstWhere((l) => l['code'] == _selectedLocale)['name']!;

    final reply = await _groqService.getResponse(text, langName);

    if (mounted) setState(() => _response = reply);

    await _voiceService.speak(reply, _selectedLocale);
  }

  void _openOverlay() {
    if (mounted) {
      setState(() {
        _isOpen = true;
        _transcript = '';
        _response = '';
        _state = AssistantState.idle;
      });
    }
    Future.delayed(const Duration(milliseconds: 300), _startListening);
  }

  void _closeOverlay() {
    _voiceService.stopListening();
    _voiceService.stopSpeaking();
    if (mounted) {
      setState(() {
        _isOpen = false;
        _transcript = '';
        _response = '';
        _state = AssistantState.idle;
      });
    }
  }

  void _onMicTap() {
    if (_state == AssistantState.listening) {
      _voiceService.stopListening();
    } else {
      _startListening();
    }
  }

  @override
  void dispose() {
    _voiceService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // The actual app
        widget.child,

        // Overlay popup — appears above FAB
        if (_isOpen)
          Positioned(
            bottom: 90,
            right: 16,
            child: SizedBox(
              width: 300,
              child: VoiceOverlay(
                transcript: _transcript,
                response: _response,
                state: _state,
                selectedLocale: _selectedLocale,
                onLocaleChanged: (code) {
                  setState(() => _selectedLocale = code);
                  if (_state == AssistantState.listening) _startListening();
                },
                onMicTap: _onMicTap,
                onClose: _closeOverlay,
              ),
            ),
          ),

        // Floating mic trigger button
        Positioned(
          bottom: 20,
          right: 20,
          child: GestureDetector(
            onTap: _isOpen ? _closeOverlay : _openOverlay,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isOpen ? const Color(0xFFFF6584) : kPrimaryColor,
                boxShadow: [
                  BoxShadow(
                    color: (_isOpen
                            ? const Color(0xFFFF6584)
                            : kPrimaryColor)
                        .withValues(alpha: 0.45),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Icon(
                _isOpen ? Icons.close : Icons.mic,
                color: Colors.white,
                size: 26,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
