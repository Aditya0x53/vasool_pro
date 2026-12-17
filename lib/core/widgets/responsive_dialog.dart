import 'package:flutter/material.dart';

/// Permanent, responsive dialog wrapper that prevents RenderFlex bottom overflow
/// on small mobile screens or when the virtual keyboard is open.
class ResponsiveDialog extends StatelessWidget {
  const ResponsiveDialog({
    super.key,
    required this.title,
    this.titleIcon,
    this.titleIconColor,
    required this.content,
    this.actions,
    this.maxWidth = 440,
  });

  final String title;
  final IconData? titleIcon;
  final Color? titleIconColor;
  final Widget content;
  final List<Widget>? actions;
  final double maxWidth;

  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    IconData? titleIcon,
    Color? titleIconColor,
    required Widget content,
    List<Widget>? actions,
    bool barrierDismissible = true,
  }) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (ctx) => ResponsiveDialog(
        title: title,
        titleIcon: titleIcon,
        titleIconColor: titleIconColor,
        content: content,
        actions: actions,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final maxDialogHeight = mediaQuery.size.height * 0.85;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: maxWidth,
          maxHeight: maxDialogHeight,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Title Row
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
              child: Row(
                children: [
                  if (titleIcon != null) ...[
                    Icon(
                      titleIcon,
                      size: 20,
                      color: titleIconColor ?? Theme.of(context).primaryColor,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 1),

            // Scrollable Content to eliminate keyboard/screen height overflow
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: content,
              ),
            ),

            // Actions (Wrap ensures zero right overflow on any screen or font scale)
            if (actions != null && actions!.isNotEmpty) ...[
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Wrap(
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 6,
                  children: actions!,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
