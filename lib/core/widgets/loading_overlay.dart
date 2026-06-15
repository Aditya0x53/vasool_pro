import 'package:flutter/material.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';

/// Full-screen loading overlay with optional message.
class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({
    super.key,
    this.message,
    this.isVisible = true,
    this.dismissible = false,
    this.onDismiss,
  });

  final String? message;
  final bool isVisible;
  final bool dismissible;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    if (!isVisible) return const SizedBox.shrink();

    return Material(
      color: Colors.black.withValues(alpha: 0.35),
      child: GestureDetector(
        onTap: dismissible ? onDismiss : null,
        behavior: HitTestBehavior.opaque,
        child: Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 32),
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: AppColors.primary,
                  ),
                ),
                if (message != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    message!,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Wraps [child] with a [Stack] that shows [LoadingOverlay] when loading.
class LoadingScope extends StatelessWidget {
  const LoadingScope({
    super.key,
    required this.isLoading,
    required this.child,
    this.message,
    this.dismissible = false,
    this.onDismiss,
  });

  final bool isLoading;
  final Widget child;
  final String? message;
  final bool dismissible;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        LoadingOverlay(
          isVisible: isLoading,
          message: message,
          dismissible: dismissible,
          onDismiss: onDismiss,
        ),
      ],
    );
  }
}
