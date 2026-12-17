import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

enum VoiceLocaleMode {
  englishIndia('en_IN', 'EN', 'English (India)'),
  tamilIndia('ta_IN', 'தமிழ்', 'தமிழ் (Tamil)');

  const VoiceLocaleMode(this.localeId, this.shortLabel, this.displayName);
  final String localeId;
  final String shortLabel;
  final String displayName;
}

class VoiceState {
  const VoiceState({
    this.isInitialized = false,
    this.isListening = false,
    this.activeSessionId,
    this.localeMode = VoiceLocaleMode.englishIndia,
    this.recognizedText = '',
    this.soundLevel = 0,
    this.errorMessage,
  });

  final bool isInitialized;
  final bool isListening;
  final String? activeSessionId;
  final VoiceLocaleMode localeMode;
  final String recognizedText;
  final double soundLevel;
  final String? errorMessage;

  VoiceState copyWith({
    bool? isInitialized,
    bool? isListening,
    String? activeSessionId,
    bool clearSession = false,
    VoiceLocaleMode? localeMode,
    String? recognizedText,
    double? soundLevel,
    String? errorMessage,
    bool clearError = false,
  }) {
    return VoiceState(
      isInitialized: isInitialized ?? this.isInitialized,
      isListening: isListening ?? this.isListening,
      activeSessionId:
          clearSession ? null : (activeSessionId ?? this.activeSessionId),
      localeMode: localeMode ?? this.localeMode,
      recognizedText: recognizedText ?? this.recognizedText,
      soundLevel: soundLevel ?? this.soundLevel,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

/// Manages app-wide speech-to-text voice typing for search bars.
class VoiceController extends StateNotifier<VoiceState> {
  VoiceController({SpeechToText? speech})
      : _speech = speech ?? SpeechToText(),
        super(const VoiceState());

  final SpeechToText _speech;
  ValueChanged<String>? _activeOnResult;
  List<LocaleName> _availableLocales = const [];

  Future<bool> _ensureReady() async {
    final permission = await Permission.microphone.status;
    if (permission.isDenied || permission.isRestricted) {
      final requested = await Permission.microphone.request();
      if (!requested.isGranted) {
        state = state.copyWith(
          errorMessage:
              'மைக்ரோஃபோன் அனுமதி தேவை (Microphone permission required)',
        );
        return false;
      }
    } else if (permission.isPermanentlyDenied) {
      state = state.copyWith(
        errorMessage:
            'அமைப்புகளில் மைக்ரோஃபோன் அனுமதியை இயக்கவும் (Enable mic permission in Settings)',
      );
      await openAppSettings();
      return false;
    }

    if (!state.isInitialized) {
      try {
        var ok = await _speech.initialize(
          onStatus: _handleStatus,
          onError: _handleError,
        );
        if (!ok) {
          ok = await _speech.initialize(
            onStatus: _handleStatus,
            onError: _handleError,
            options: [SpeechToText.androidIntentLookup],
          );
        }
        if (!ok) {
          state = state.copyWith(
            errorMessage:
                'குரல் தட்டச்சு இந்த சாதனத்தில் இல்லை (Voice typing unavailable)',
          );
          return false;
        }
        _availableLocales = await _speech.locales();
        state = state.copyWith(isInitialized: true, clearError: true);
      } catch (e) {
        try {
          final fallbackOk = await _speech.initialize(
            onStatus: _handleStatus,
            onError: _handleError,
            options: [SpeechToText.androidIntentLookup],
          );
          if (fallbackOk) {
            _availableLocales = await _speech.locales();
            state = state.copyWith(isInitialized: true, clearError: true);
            return true;
          }
        } catch (_) {}
        state = state.copyWith(
          errorMessage:
              'குரல் சேவை தொடங்க முடியவில்லை (Speech service error): $e',
        );
        return false;
      }
    }

    return true;
  }

  String? _resolveLocaleId(VoiceLocaleMode mode) {
    if (_availableLocales.isEmpty) return mode.localeId;

    final targetNormalized = mode.localeId.toLowerCase().replaceAll('-', '_');
    for (final loc in _availableLocales) {
      if (loc.localeId.toLowerCase().replaceAll('-', '_') == targetNormalized) {
        return loc.localeId;
      }
    }

    final prefix = mode == VoiceLocaleMode.tamilIndia ? 'ta' : 'en';
    for (final loc in _availableLocales) {
      if (loc.localeId.toLowerCase().startsWith(prefix)) {
        return loc.localeId;
      }
    }

    return null;
  }

  Future<void> toggleListening({
    required String sessionId,
    required ValueChanged<String> onResult,
  }) async {
    if (state.isListening && state.activeSessionId == sessionId) {
      await stop();
      return;
    }

    if (state.isListening) {
      await stop();
    }

    final ready = await _ensureReady();
    if (!ready) return;

    _activeOnResult = onResult;
    final localeId = _resolveLocaleId(state.localeMode);

    state = state.copyWith(
      isListening: true,
      activeSessionId: sessionId,
      recognizedText: '',
      soundLevel: 0,
      clearError: true,
    );

    try {
      await _speech.listen(
        onResult: _handleSpeechResult,
        onSoundLevelChange: (level) {
          if (mounted && state.isListening) {
            state = state.copyWith(soundLevel: level);
          }
        },
        listenOptions: SpeechListenOptions(
          listenMode: ListenMode.search,
          partialResults: true,
          cancelOnError: true,
          listenFor: const Duration(seconds: 20),
          pauseFor: const Duration(seconds: 3),
          localeId: localeId,
        ),
      );
    } catch (e) {
      state = state.copyWith(
        isListening: false,
        clearSession: true,
        errorMessage: 'கேட்க முடியவில்லை (Could not start listening)',
      );
    }
  }

  Future<void> setLocaleMode(
    VoiceLocaleMode mode, {
    String? restartSessionId,
    ValueChanged<String>? onResult,
  }) async {
    final wasListening = state.isListening;
    final currentSession = restartSessionId ?? state.activeSessionId;
    final currentCallback = onResult ?? _activeOnResult;

    if (wasListening) {
      await stop();
    }
    state = state.copyWith(localeMode: mode, clearError: true);

    if (wasListening && currentSession != null && currentCallback != null) {
      await toggleListening(
        sessionId: currentSession,
        onResult: currentCallback,
      );
    }
  }

  Future<void> stop([String? sessionId]) async {
    if (!mounted) return;
    if (sessionId != null && state.activeSessionId != sessionId) return;
    _activeOnResult = null;
    if (state.isListening || _speech.isListening) {
      try {
        await _speech.stop();
      } catch (_) {}
    }
    if (mounted) {
      state = state.copyWith(
        isListening: false,
        clearSession: true,
        soundLevel: 0,
      );
    }
  }

  void clearError() {
    if (state.errorMessage != null) {
      state = state.copyWith(clearError: true);
    }
  }

  void _handleSpeechResult(SpeechRecognitionResult result) {
    final words = result.recognizedWords.trim();
    if (!mounted) return;

    state = state.copyWith(recognizedText: words);
    if (words.isNotEmpty) {
      _activeOnResult?.call(words);
    }

    if (result.finalResult) {
      _activeOnResult = null;
      state = state.copyWith(
        isListening: false,
        clearSession: true,
        soundLevel: 0,
      );
    }
  }

  void _handleStatus(String status) {
    if (!mounted) return;
    if (status == SpeechToText.notListeningStatus ||
        status == SpeechToText.doneStatus) {
      state = state.copyWith(
        isListening: false,
        clearSession: true,
        soundLevel: 0,
      );
    }
  }

  void _handleError(SpeechRecognitionError error) {
    if (!mounted) return;
    _activeOnResult = null;

    String? friendly;
    if (error.errorMsg == 'error_no_match' ||
        error.errorMsg == 'error_speech_timeout') {
      friendly = 'பெயர் தெளிவாகக் கேட்கவில்லை, மீண்டும் முயற்சிக்கவும் (Try again)';
    } else if (error.errorMsg == 'error_permission') {
      friendly = 'மைக்ரோஃபோன் அனுமதி இல்லை (Microphone permission denied)';
    } else if (error.errorMsg == 'error_language_not_supported' ||
        error.errorMsg == 'error_language_unavailable') {
      friendly = 'தேர்ந்தெடுத்த மொழி இந்த சாதனத்தில் இல்லை (Language unavailable)';
    } else {
      friendly = 'குரல் உள்ளீடு பிழை (${error.errorMsg})';
    }

    state = state.copyWith(
      isListening: false,
      clearSession: true,
      soundLevel: 0,
      errorMessage: friendly,
    );
  }

  @override
  void dispose() {
    _activeOnResult = null;
    if (_speech.isListening) {
      _speech.cancel();
    }
    super.dispose();
  }
}

final voiceControllerProvider =
    StateNotifierProvider<VoiceController, VoiceState>((ref) {
  return VoiceController();
});
