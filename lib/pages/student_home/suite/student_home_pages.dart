import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widget/app_feedback.dart';
import '../../../app/widget/emergency_call_bar.dart';

class StudentHomePages {
  /// "Тусламж, гомдол": one form for asking for help or reporting a problem.
  static void openHelpOrComplaint() => Get.toNamed<void>(Routes.complaint);

  // TODO: replace with real routes as each flow is built.
  static void openSupportGuide() => AppFeedback.soon('Асуудлаа шууд бичих');
  static void openMoodCheck() => AppFeedback.soon('Сэтгэл санаагаа таних');
  static void openGuide() => AppFeedback.soon('Аппын заавар');

  static void showHoldHint(int seconds) => Get.snackbar(
    'Яаралтай тусламж',
    'Товчийг $seconds секунд дарж барина уу',
    snackPosition: SnackPosition.TOP,
    margin: const EdgeInsets.all(12),
  );

  /// Sending an alert is NOT connected yet — say so plainly and offer a phone call.
  static void showEmergency() => Get.dialog<void>(
    AlertDialog(
      backgroundColor: Colors.white,
      title: const Text(
        'Дохио илгээгдээгүй',
        style: TextStyle(color: AppColors.sosText, fontWeight: FontWeight.w800),
      ),
      content: const Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            'Апп-аар дохио илгээх хэсэг хараахан холбогдоогүй байна. '
            'Аюултай байвал доорх дугаар руу ШУУД залгана уу.',
          ),
          SizedBox(height: 16),
          EmergencyCallBar(),
        ],
      ),
      actions: <Widget>[TextButton(onPressed: () => Get.back<void>(), child: const Text('Хаах'))],
    ),
  );
}
