import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Small rounded label, e.g. a report's status or who currently has it.
///
/// Colour is never the only signal: the chip always shows its text, and status chips also get
/// an icon, so people who cannot tell red, amber and green apart still read the status.
class StatusChip extends StatelessWidget {
  const StatusChip(this.text, this.color, {super.key, this.icon});

  /// Chip for a report status code (NEW, SEEN, IN_PROGRESS, RESOLVED, CLOSED).
  StatusChip.status(this.text, String status, {super.key}) : color = statusColor(status), icon = statusIcon(status);

  final String text;
  final Color color;
  final IconData? icon;

  /// Colour for a report status: red = waiting, amber = being handled, green = done.
  static Color statusColor(String status) => switch (status) {
    'NEW' => AppColors.sosText,
    'SEEN' || 'IN_PROGRESS' => const Color(0xFF8B5E00),
    'RESOLVED' || 'CLOSED' => const Color(0xFF146C43),
    _ => AppColors.textMuted,
  };

  /// Icon that carries the same meaning as [statusColor]: clock = waiting, hourglass = being
  /// handled, check = done.
  static IconData? statusIcon(String status) => switch (status) {
    'NEW' => Icons.schedule_rounded,
    'SEEN' || 'IN_PROGRESS' => Icons.hourglass_top_rounded,
    'RESOLVED' || 'CLOSED' => Icons.check_circle_rounded,
    _ => null,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
      child: chipLabel(text, color, icon, FontWeight.w700),
    );
  }
}

/// Text with an optional leading icon, sized for a chip. The icon is hidden from screen readers
/// because the text already says the same thing.
Widget chipLabel(String text, Color color, IconData? icon, FontWeight weight) {
  final Widget label = Text(
    text,
    style: TextStyle(color: color, fontSize: 11.5, fontWeight: weight),
  );
  if (icon == null) return label;
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      ExcludeSemantics(child: Icon(icon, size: 13, color: color)),
      const SizedBox(width: 4),
      Flexible(child: label),
    ],
  );
}
