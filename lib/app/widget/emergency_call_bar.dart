import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../theme/app_theme.dart';

/// 108 / 102 call buttons. Works without login or internet — shown on login and student home.
class EmergencyCallBar extends StatelessWidget {
  const EmergencyCallBar({super.key});

  static Future<void> call(String number) => launchUrl(Uri(scheme: 'tel', path: number));

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => call(AppConfig.childHelpline),
            icon: const Icon(Icons.child_care),
            label: const FittedBox(fit: BoxFit.scaleDown, child: Text('108 Хүүхэд', maxLines: 1)),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.sos,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => call(AppConfig.policeHelpline),
            icon: const Icon(Icons.local_police_outlined),
            label: const FittedBox(fit: BoxFit.scaleDown, child: Text('102 Цагдаа', maxLines: 1)),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.sos,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
          ),
        ),
      ],
    );
  }
}
