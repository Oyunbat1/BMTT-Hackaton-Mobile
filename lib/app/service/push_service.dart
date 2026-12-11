import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../model/user_model.dart';
import '../routes/app_routes.dart';
import 'auth_service.dart';
import 'notification_service.dart';

/// Android push (Firebase Cloud Messaging). Staff phones subscribe to their inbox's topic, and the
/// backend sends to that topic when a report arrives or is moved up (back-end/src/lib/push.js).
///
/// Android only: iOS needs an Apple developer account. Without android/app/google-services.json
/// Firebase does not start, and the app works as before without push.
class PushService extends GetxService {
  final GetStorage _box = GetStorage();
  bool _ready = false;

  /// Inbox topic for a staff user; students get none.
  static String? topicFor(AppUser? user) => switch (user?.role) {
    UserRole.school when user!.schoolId != null => 'school_${user.schoolId}',
    UserRole.beg when user!.begId != null => 'beg_${user.begId}',
    UserRole.ministry => 'ministry',
    _ => null,
  };

  Future<void> init(Rxn<AppUser> user) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await Firebase.initializeApp();
    } catch (e) {
      debugPrint('Push off (no google-services.json?): $e');
      return;
    }
    _ready = true;

    // In the foreground Android shows nothing by itself, so show it in the app.
    FirebaseMessaging.onMessage.listen((RemoteMessage m) {
      Get.find<NotificationService>().refresh();
      Get.snackbar(
        m.notification?.title ?? 'Шинэ мэдэгдэл',
        m.notification?.body ?? '',
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 6),
        onTap: (_) => _open(m),
      );
    });
    FirebaseMessaging.onMessageOpenedApp.listen(_open);
    final RemoteMessage? launch = await FirebaseMessaging.instance.getInitialMessage();
    if (launch != null) Future<void>.delayed(const Duration(seconds: 2), () => _open(launch)); // after splash

    await sync(user.value);
    ever<AppUser?>(user, sync);
  }

  /// Subscribes to the current user's topic and drops the previous one (logout, other account).
  Future<void> sync(AppUser? user) async {
    if (!_ready) return;
    final String? topic = topicFor(user);
    final String? old = _box.read<String>('pushTopic');
    try {
      if (old != null && old != topic) await FirebaseMessaging.instance.unsubscribeFromTopic(old);
      if (topic != null) {
        await FirebaseMessaging.instance.requestPermission(); // Android 13+ asks once
        await FirebaseMessaging.instance.subscribeToTopic(topic);
      }
      await _box.write('pushTopic', topic);
    } catch (e) {
      debugPrint('Push topic sync failed: $e'); // offline: tried again at next start
    }
  }

  void _open(RemoteMessage m) {
    final int? id = int.tryParse(m.data['reportId']?.toString() ?? '');
    if (id != null && topicFor(Get.find<AuthService>().user.value) != null) {
      Get.toNamed<void>(Routes.staffReport(id));
    }
  }
}
