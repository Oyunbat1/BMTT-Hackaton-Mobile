import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/model/user_model.dart';
import '../../../app/service/auth_service.dart';
import '../../../app/service/notification_service.dart';
import '../../my_reports/logic/my_reports_logic.dart';
import '../state/student_home_state.dart';
import '../suite/student_home_pages.dart';

class StudentHomeLogic extends GetxController {
  /// The skeleton never flashes for less than this, and never hides the home for longer than [maxSkeleton].
  static const Duration minSkeleton = Duration(milliseconds: 600);
  static const Duration maxSkeleton = Duration(milliseconds: 1500);

  final StudentHomeState state = StudentHomeState();
  final AuthService _auth = Get.find<AuthService>();

  AppUser? get user => _auth.user.value;

  /// Native side (AppDelegate.swift, MainActivity.kt) holds an SOS asked for from outside the app.
  static const MethodChannel _sos = MethodChannel('heybro/sos');

  @override
  void onReady() {
    super.onReady();
    _firstLoad();
    _sos.setMethodCallHandler((_) => _takeSystemSos());
    _takeSystemSos(); // the trigger may have started the app
  }

  @override
  void onClose() {
    _sos.setMethodCallHandler(null);
    super.onClose();
  }

  Future<void> _takeSystemSos() async {
    try {
      if (await _sos.invokeMethod<bool>('take') ?? false) await StudentHomePages.confirmEmergency();
    } on MissingPluginException {
      // Web and tests have no native side.
    }
  }

  /// The home shows a skeleton while the notification count arrives, like the prototype. The cards and
  /// the emergency button are never held back longer than [maxSkeleton], even on a slow network.
  Future<void> _firstLoad() async {
    final NotificationService notifications = Get.find<NotificationService>();
    final Future<void> loaded = notifications.isLoading.value
        ? notifications.isLoading.stream.firstWhere((bool busy) => !busy)
        : notifications.refresh();
    await Future.any(<Future<void>>[
      Future.wait(<Future<void>>[loaded, Future<void>.delayed(minSkeleton)]),
      Future<void>.delayed(maxSkeleton),
    ]);
    state.ready.value = true;
  }

  void selectTab(int index) {
    // Every visit to "Миний хүсэлт" shows fresh statuses (a report may have been answered meanwhile).
    if (index == 1) Get.find<MyReportsLogic>().load();
    state.tab.value = index;
  }
}
