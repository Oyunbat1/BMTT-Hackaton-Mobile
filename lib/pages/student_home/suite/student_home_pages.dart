import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/config/app_config.dart';
import '../../../app/model/report_model.dart';
import '../../../app/routes/app_routes.dart';
import '../../../app/service/api_client.dart';
import '../../../app/service/report_service.dart';
import '../../../app/service/sos_prefs.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widget/emergency_call_bar.dart';

class StudentHomePages {
  /// "Тусламж, гомдол": one form for asking for help or reporting a problem.
  static void openHelpOrComplaint() => Get.toNamed<void>(Routes.complaint);

  static void openSupportGuide() => Get.toNamed<void>(Routes.supportGuide);
  static void openMoodCheck() => Get.toNamed<void>(Routes.moodCheck);

  /// "Аппын заавар": the intro slides again.
  /// "Аппын заавар": the PDF guide. iOS shows it in an in-app Safari sheet; Android hands it to the browser.
  static Future<void> openGuide() => launchUrl(Uri.parse(AppConfig.guideUrl), mode: LaunchMode.platformDefault);

  static void showHoldHint(int seconds) => Get.snackbar(
    'Яаралтай тусламж',
    'Товчийг $seconds секунд дарж барина уу',
    snackPosition: SnackPosition.TOP,
    margin: const EdgeInsets.all(12),
  );

  static bool _counting = false;

  /// A system trigger (iPhone shortcut / Back Tap, Android Quick Settings tile, app shortcut) cannot be held, so
  /// the hold time from Settings becomes a countdown the student can cancel (back button or "Болих"), with the
  /// same vibration as the button. "One tap" in Settings sends at once.
  static Future<void> confirmEmergency() async {
    if (_counting) return;
    final int seconds = Get.find<SosPrefs>().holdSeconds.value;
    if (seconds == 0) {
      SosPrefs.buzz(600);
      return showEmergency();
    }
    _counting = true;
    SosPrefs.buzz(40);
    final Timer ticks = Timer.periodic(const Duration(seconds: 1), (Timer t) => SosPrefs.buzz(90));
    final bool? cancelled =
        await Get.dialog<bool>(
          AlertDialog(
            backgroundColor: Colors.white,
            title: const Text(
              'Яаралтай дохио илгээх гэж байна',
              style: TextStyle(color: AppColors.sosText, fontWeight: FontWeight.w800),
            ),
            content: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: seconds.toDouble(), end: 0),
              duration: Duration(seconds: seconds),
              builder: (BuildContext context, double left, _) => Text(
                '${left.ceil()}',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.sos, fontSize: 56, fontWeight: FontWeight.w900),
              ),
            ),
            actions: <Widget>[TextButton(onPressed: () => Get.back<bool>(result: true), child: const Text('Болих'))],
          ),
          barrierDismissible: false,
        ).timeout(
          Duration(seconds: seconds),
          onTimeout: () {
            Get.back<void>();
            return false;
          },
        );
    ticks.cancel();
    _counting = false;
    if (cancelled != false) return;
    SosPrefs.buzz(600);
    await showEmergency();
  }

  /// The hold (or one tap, see Settings) sends a high-severity report to the school inbox (same API as the help form).
  /// The dialog only says "sent" after the server confirmed it; otherwise it says "not sent" and offers the call.
  static Future<void> showEmergency() async {
    Get.dialog<void>(const Center(child: CircularProgressIndicator()), barrierDismissible: false);
    CreatedReport? sent;
    String error = 'Холболт амжилтгүй боллоо.';
    final SosPrefs prefs = Get.find<SosPrefs>();
    final Position? at = await prefs.position();
    try {
      sent = await Get.find<ReportService>().create(
        latitude: at?.latitude,
        longitude: at?.longitude,
        accuracy: at?.accuracy,
        category: 'physical',
        severity: 'high',
        description: 'ЯАРАЛТАЙ ДОХИО: сурагч яаралтай тусламжийн товч дарсан.',
        targetLevel: 'SCHOOL',
        isAnonymous: false,
      );
    } on ApiException catch (e) {
      error = e.message;
    } catch (_) {}
    Get.back<void>(); // loading
    if (sent != null) {
      SosPrefs.buzz(400);
      prefs.play(prefs.sentSound.value);
    }
    await Get.dialog<void>(
      AlertDialog(
        backgroundColor: Colors.white,
        title: Text(
          sent == null ? 'Дохио илгээгдээгүй' : 'Дохио илгээгдлээ',
          style: TextStyle(
            color: sent == null ? AppColors.sosText : const Color(0xFF146C43),
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              sent == null
                  ? '$error Аюултай байвал доорх дугаар руу ШУУД залгана уу.'
                  : 'Сургуулийн захиргаанд очлоо (${sent.refCode})${at == null ? '' : ', таны байршлын хамт'}. '
                        'Аюултай байвал доорх дугаар руу ШУУД залгана уу.',
            ),
            const SizedBox(height: 16),
            const EmergencyCallBar(),
          ],
        ),
        actions: <Widget>[TextButton(onPressed: () => Get.back<void>(), child: const Text('Хаах'))],
      ),
    );
    prefs.play('none'); // dialog closed: stop the sound
  }
}
