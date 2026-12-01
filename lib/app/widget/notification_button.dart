import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class NotificationButton extends StatelessWidget {
  const NotificationButton({super.key, required this.onPressed, this.onGradient = false});

  final VoidCallback onPressed;
  final bool onGradient;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: 'Мэдэгдэл',
      icon: const Icon(Icons.notifications_none_rounded, size: 22),
      style: IconButton.styleFrom(
        foregroundColor: onGradient ? Colors.white : AppColors.text,
        backgroundColor: onGradient ? Colors.white24 : Colors.white,
        side: BorderSide(color: onGradient ? Colors.white30 : AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
