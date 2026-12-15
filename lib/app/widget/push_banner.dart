import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../service/sos_prefs.dart';
import '../theme/app_theme.dart';

/// Banner for a push that arrives while the app is open (Android shows nothing by itself then).
/// Urgent ones (an SOS) are red, vibrate, play the chosen sound and stay longer.
abstract class PushBanner {
  static void show({required String title, String? refCode, bool urgent = false, VoidCallback? onOpen}) {
    if (urgent) {
      SosPrefs.buzz(600);
      final SosPrefs prefs = Get.find<SosPrefs>();
      prefs.play(prefs.alertSound.value);
    }
    Get.closeAllSnackbars();
    final Color accent = urgent ? AppColors.sos : AppColors.primary;
    void open() {
      Get.closeCurrentSnackbar();
      onOpen?.call();
    }

    Get.snackbar(
      title,
      '',
      titleText: Text(
        title,
        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: urgent ? AppColors.sosText : AppColors.text),
      ),
      messageText: Padding(
        padding: const EdgeInsets.only(top: 2),
        child: Text(
          refCode == null ? 'Дарж нээнэ үү' : '$refCode · Дарж нээнэ үү',
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AppColors.textMuted),
        ),
      ),
      icon: Padding(
        padding: const EdgeInsets.only(left: 8),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: urgent ? AppColors.sosSurface : AppColors.helpSurface,
            shape: BoxShape.circle,
          ),
          child: Icon(urgent ? Icons.sos_rounded : Icons.notifications_active_rounded, color: accent, size: 22),
        ),
      ),
      shouldIconPulse: false,
      mainButton: onOpen == null
          ? null
          : TextButton(
              onPressed: open,
              child: Text(
                'Нээх',
                style: TextStyle(color: accent, fontWeight: FontWeight.w800),
              ),
            ),
      onTap: onOpen == null ? null : (_) => open(),
      backgroundColor: Colors.white,
      borderColor: urgent ? AppColors.sosSurface : AppColors.border,
      borderWidth: 1,
      borderRadius: 20,
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.fromLTRB(22, 14, 8, 14),
      boxShadows: <BoxShadow>[
        BoxShadow(color: accent.withValues(alpha: 0.18), blurRadius: 24, offset: const Offset(0, 8)),
      ],
      snackPosition: SnackPosition.TOP,
      dismissDirection: DismissDirection.up,
      duration: Duration(seconds: urgent ? 10 : 6),
    );
  }
}
