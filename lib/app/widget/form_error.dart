import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Error message under a form (WCAG 2.2): icon + text, not colour alone (1.4.1); 5.46:1 contrast
/// (1.4.3); a live region so screen readers announce it the moment it appears (4.1.3).
class FormError extends StatelessWidget {
  const FormError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      container: true,
      label: 'Алдаа: $message',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
        decoration: BoxDecoration(
          color: AppColors.sosSurface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFF5B5AE)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Padding(
              padding: EdgeInsets.only(top: 1),
              child: Icon(Icons.error_outline_rounded, size: 20, color: AppColors.sosText),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: AppColors.sosText,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
