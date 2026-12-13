import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/app_config.dart';
import '../theme/app_theme.dart';

/// 108 / 102 call buttons. Works without login or internet — shown on login and student home.
///
/// WCAG 2.2: 64 pt tall targets (2.5.8), red text on pale red at 5.46:1 (1.4.3), the number and who
/// answers are both written out, and a screen reader hears the whole action ("… руу залгах").
class EmergencyCallBar extends StatelessWidget {
  const EmergencyCallBar({super.key});

  static Future<void> call(String number) => launchUrl(Uri(scheme: 'tel', path: number));

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: _CallButton(
            number: AppConfig.childHelpline,
            who: 'Хүүхдийн утас',
            spoken: 'Хүүхдийн тусламжийн утас',
            icon: Icons.child_care_rounded,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _CallButton(
            number: AppConfig.policeHelpline,
            who: 'Цагдаа',
            spoken: 'Цагдаа',
            icon: Icons.local_police_rounded,
          ),
        ),
      ],
    );
  }
}

class _CallButton extends StatelessWidget {
  const _CallButton({required this.number, required this.who, required this.spoken, required this.icon});

  final String number;
  final String who;
  final String spoken;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$number, $spoken руу залгах',
      excludeSemantics: true,
      child: Material(
        color: AppColors.sosSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: Color(0xFFF5B5AE)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => EmergencyCallBar.call(number),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: Icon(icon, size: 21, color: AppColors.sosText),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Text(
                              number,
                              style: const TextStyle(
                                color: AppColors.sosText,
                                fontSize: 19,
                                fontWeight: FontWeight.w800,
                                height: 1.1,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.call_rounded, size: 15, color: AppColors.sosText),
                          ],
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            who,
                            maxLines: 1,
                            style: const TextStyle(color: AppColors.sosText, fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
