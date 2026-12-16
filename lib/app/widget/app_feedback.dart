import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

abstract class AppFeedback {
  /// For design elements whose feature is not built yet.
  static void soon(String what) {
    Get.closeAllSnackbars();
    Get.snackbar(
      what,
      'Энэ хэсэг удахгүй нэмэгдэнэ',
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(12),
    );
  }

  /// Error toast at the top. "Title. Body." server messages are split at the first full stop.
  static void error(String message) {
    final int dot = message.indexOf('. ');
    Get.closeAllSnackbars();
    Get.snackbar(
      dot < 0 ? message : message.substring(0, dot),
      dot < 0 ? '' : message.substring(dot + 2),
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(12),
      messageText: dot < 0 ? const SizedBox.shrink() : null,
      backgroundColor: const Color(0xFFFFE4E2),
      colorText: const Color(0xFFB42318),
      icon: const Icon(Icons.error_outline_rounded, color: Color(0xFFB42318)),
      duration: const Duration(seconds: 4),
    );
  }

  /// Success toast at the top, same shape as [error].
  static void success(String title, [String message = '']) {
    Get.closeAllSnackbars();
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(12),
      messageText: message.isEmpty ? const SizedBox.shrink() : null,
      backgroundColor: const Color(0xFFDFF3E7),
      colorText: const Color(0xFF14532D),
      icon: const Icon(Icons.check_circle_outline_rounded, color: Color(0xFF15803D)),
      duration: const Duration(seconds: 3),
    );
  }

  /// The 480 column is for a browser window only; phones and tablets use the whole screen.
  static Widget frame(Widget child) => !kIsWeb
      ? child
      : Center(
          child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 480), child: child),
        );
}
