import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';
import 'package:vasool_pro/core/services/voice_service.dart';

/// Reusable search input with integrated voice typing, clear button,
/// live listening banner, and EN / Tamil voice language toggle.
class VoiceSearchField extends ConsumerStatefulWidget {
  const VoiceSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.hintText,
    this.autofocus = false,
    this.sessionKey,
    this.fillColor,
    this.borderColor,
    this.height = 46,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String hintText;
  final bool autofocus;
  final String? sessionKey;
  final Color? fillColor;
  final Color? borderColor;
  final double height;

  @override
  ConsumerState<VoiceSearchField> createState() => _VoiceSearchFieldState();
}

class _VoiceSearchFieldState extends ConsumerState<VoiceSearchField> {
  late final String _sessionId;
  late final VoiceController _voiceNotifier;

  @override
  void initState() {
    super.initState();
    _sessionId =
        widget.sessionKey ?? 'voice_search_${identityHashCode(this)}';
    _voiceNotifier = ref.read(voiceControllerProvider.notifier);
  }

  @override
  void dispose() {
    Future.microtask(() => _voiceNotifier.stop(_sessionId));
    super.dispose();
  }

  void _applySpokenText(String text) {
    if (!mounted) return;
    widget.controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    widget.onChanged(text);
  }

  Future<void> _onMicPressed() async {
    FocusScope.of(context).unfocus();
    await ref.read(voiceControllerProvider.notifier).toggleListening(
          sessionId: _sessionId,
          onResult: _applySpokenText,
        );
  }

  @override
  Widget build(BuildContext context) {
    final voiceState = ref.watch(voiceControllerProvider);
    final isThisListening =
        voiceState.isListening && voiceState.activeSessionId == _sessionId;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    ref.listen<VoiceState>(voiceControllerProvider, (prev, next) {
      if (next.errorMessage != null &&
          next.errorMessage != prev?.errorMessage &&
          mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(next.errorMessage!),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 3),
            ),
          );
        ref.read(voiceControllerProvider.notifier).clearError();
      }
    });

    final bgColor = widget.fillColor ??
        (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9));
    final strokeColor = isThisListening
        ? const Color(0xFFDC2626)
        : (widget.borderColor ??
            (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)));

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: widget.height,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: strokeColor,
              width: isThisListening ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              const SizedBox(width: 12),
              Icon(
                Icons.search,
                size: 20,
                color: isDark
                    ? const Color(0xFF94A3B8)
                    : const Color(0xFF64748B),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  autofocus: widget.autofocus,
                  onChanged: widget.onChanged,
                  style: const TextStyle(fontSize: 14),
                  decoration: InputDecoration(
                    hintText: widget.hintText,
                    hintStyle: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF94A3B8),
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: widget.controller,
                builder: (_, value, __) {
                  if (value.text.isEmpty) return const SizedBox.shrink();
                  return IconButton(
                    tooltip: 'Clear',
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints(minWidth: 34, minHeight: 34),
                    icon: const Icon(
                      Icons.clear,
                      size: 18,
                      color: Color(0xFF64748B),
                    ),
                    onPressed: () {
                      widget.controller.clear();
                      widget.onChanged('');
                    },
                  );
                },
              ),
              _AnimatedMicIconButton(
                isListening: isThisListening,
                onPressed: _onMicPressed,
              ),
              const SizedBox(width: 4),
            ],
          ),
        ),
        if (isThisListening)
          Container(
            margin: const EdgeInsets.only(top: 6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFFEF2F2),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFFECACA)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.graphic_eq,
                  size: 16,
                  color: Color(0xFFDC2626),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    voiceState.recognizedText.isEmpty
                        ? 'பெயரைச் சொல்லுங்கள்... (Speak name...)'
                        : voiceState.recognizedText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF991B1B),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: () {
                    final next =
                        voiceState.localeMode == VoiceLocaleMode.englishIndia
                            ? VoiceLocaleMode.tamilIndia
                            : VoiceLocaleMode.englishIndia;
                    ref.read(voiceControllerProvider.notifier).setLocaleMode(
                          next,
                          restartSessionId: _sessionId,
                          onResult: _applySpokenText,
                        );
                  },
                  borderRadius: BorderRadius.circular(6),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFFCA5A5)),
                    ),
                    child: Text(
                      voiceState.localeMode.shortLabel,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  onTap: () =>
                      ref.read(voiceControllerProvider.notifier).stop(_sessionId),
                  borderRadius: BorderRadius.circular(6),
                  child: const Padding(
                    padding: EdgeInsets.all(2),
                    child: Icon(
                      Icons.stop_circle,
                      size: 18,
                      color: Color(0xFFDC2626),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _AnimatedMicIconButton extends StatefulWidget {
  const _AnimatedMicIconButton({
    required this.isListening,
    required this.onPressed,
  });

  final bool isListening;
  final VoidCallback onPressed;

  @override
  State<_AnimatedMicIconButton> createState() => _AnimatedMicIconButtonState();
}

class _AnimatedMicIconButtonState extends State<_AnimatedMicIconButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
      lowerBound: 0.9,
      upperBound: 1.15,
    );
    if (widget.isListening) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant _AnimatedMicIconButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isListening && !_pulseController.isAnimating) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.isListening && _pulseController.isAnimating) {
      _pulseController.stop();
      _pulseController.value = 1.0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: widget.isListening
          ? _pulseController
          : const AlwaysStoppedAnimation(1.0),
      child: IconButton(
        tooltip: 'குரல் தேடல் (Voice Search)',
        visualDensity: VisualDensity.compact,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
        icon: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: widget.isListening
                ? const Color(0xFFDC2626)
                : AppColors.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            widget.isListening ? Icons.mic : Icons.mic_none_rounded,
            size: 18,
            color: widget.isListening ? Colors.white : AppColors.primary,
          ),
        ),
        onPressed: widget.onPressed,
      ),
    );
  }
}
