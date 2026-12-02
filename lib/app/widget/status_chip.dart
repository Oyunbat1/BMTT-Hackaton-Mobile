import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Small rounded label, e.g. a report's status or who currently has it.
class StatusChip extends StatelessWidget {
  const StatusChip(this.text, this.color, {super.key});

  final String text;
  final Color color;

  /// Colour for a report status: red = waiting, amber = being handled, green = done.
  static Color statusColor(String status) => switch (status) {
    'NEW' => AppColors.sosText,
    'SEEN' || 'IN_PROGRESS' => const Color(0xFF8B5E00),
    'RESOLVED' || 'CLOSED' => const Color(0xFF146C43),
    _ => AppColors.textMuted,
  };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.w700),
      ),
    );
  }
}
