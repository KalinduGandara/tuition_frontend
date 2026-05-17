import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Status families - drive both color and default iconography.
enum StatusKind { success, danger, warning, info, neutral }

/// Compact, themed status pill. Use for Present/Absent, Paid/Overdue, etc.
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    required this.kind,
    this.icon,
    this.dense = false,
  });

  final String label;
  final StatusKind kind;
  final IconData? icon;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _palette(context);
    final padding = dense
        ? const EdgeInsets.symmetric(horizontal: 8, vertical: 2)
        : const EdgeInsets.symmetric(horizontal: 10, vertical: 4);

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: dense ? 12 : 14, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontWeight: FontWeight.w600,
              fontSize: dense ? 11 : 12,
            ),
          ),
        ],
      ),
    );
  }

  (Color background, Color foreground) _palette(BuildContext context) {
    switch (kind) {
      case StatusKind.success:
        return (AppTheme.successSurface, AppTheme.success);
      case StatusKind.danger:
        return (AppTheme.dangerSurface, AppTheme.danger);
      case StatusKind.warning:
        return (AppTheme.warningSurface, AppTheme.warning);
      case StatusKind.info:
        return (AppTheme.infoSurface, AppTheme.info);
      case StatusKind.neutral:
        final scheme = Theme.of(context).colorScheme;
        return (scheme.surfaceContainerHighest, scheme.onSurfaceVariant);
    }
  }
}
