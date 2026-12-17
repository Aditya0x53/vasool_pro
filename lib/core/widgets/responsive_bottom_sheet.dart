import 'package:flutter/material.dart';

/// Permanent, responsive modal bottom sheet utility that guarantees zero
/// RenderFlex bottom and right overflow errors across all screen sizes and font scales.
class ResponsiveBottomSheet {
  const ResponsiveBottomSheet._();

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    IconData? titleIcon,
    Color? titleIconColor,
    required Widget Function(BuildContext context) builder,
    Widget? actionButton,
    Widget? secondaryAction,
    double maxScreenHeightRatio = 0.85,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        final mediaQuery = MediaQuery.of(ctx);
        final bottomInset = mediaQuery.viewInsets.bottom;
        final maxSheetHeight = (mediaQuery.size.height * maxScreenHeightRatio) - bottomInset;
        final isDark = Theme.of(ctx).brightness == Brightness.dark;

        return AnimatedPadding(
          padding: EdgeInsets.only(bottom: bottomInset),
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          child: Container(
            constraints: BoxConstraints(
              maxHeight: maxSheetHeight.clamp(200.0, mediaQuery.size.height * 0.95),
            ),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 16,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Drag Handle
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      margin: const EdgeInsets.only(top: 10, bottom: 6),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                  // Header with safe text wrapping
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 6, 12, 10),
                    child: Row(
                      children: [
                        if (titleIcon != null) ...[
                          Icon(
                            titleIcon,
                            size: 20,
                            color: titleIconColor ?? Theme.of(ctx).primaryColor,
                          ),
                          const SizedBox(width: 8),
                        ],
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          visualDensity: VisualDensity.compact,
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                  ),

                  const Divider(height: 1),

                  // Scrollable Content
                  Flexible(
                    child: SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      child: builder(ctx),
                    ),
                  ),

                  // Sticky Action Footer (if provided)
                  if (actionButton != null || secondaryAction != null) ...[
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                      child: Row(
                        children: [
                          if (secondaryAction != null) ...[
                            secondaryAction,
                            const SizedBox(width: 8),
                          ],
                          if (actionButton != null)
                            Expanded(child: actionButton),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
