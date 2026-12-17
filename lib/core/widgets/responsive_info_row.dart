import 'package:flutter/material.dart';

/// Permanent, responsive key-value info row that eliminates horizontal overflow
/// when displaying bilingual labels, customer names, addresses, and currency.
class ResponsiveInfoRow extends StatelessWidget {
  const ResponsiveInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.isBold = false,
    this.valueColor,
    this.icon,
    this.verticalPadding = 5.0,
    this.maxLines = 2,
  });

  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;
  final IconData? icon;
  final double verticalPadding;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: verticalPadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 15,
              color: isDark ? Colors.white60 : const Color(0xFF64748B),
            ),
            const SizedBox(width: 6),
          ],
          // Label
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 160),
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isDark ? Colors.white70 : const Color(0xFF64748B),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 12),
          // Value (Takes remaining space and wraps or aligns to end)
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: valueColor ?? (isDark ? Colors.white : const Color(0xFF0F172A)),
                fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
