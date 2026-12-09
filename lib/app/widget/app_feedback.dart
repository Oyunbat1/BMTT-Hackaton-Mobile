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

  static Widget frame(Widget child) => Center(
    child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 480), child: child),
  );
}
