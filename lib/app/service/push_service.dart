import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../model/user_model.dart';
import '../routes/app_routes.dart';
import '../widget/push_banner.dart';
import 'auth_service.dart';
import 'notification_service.dart';

/// Push (Firebase Cloud Messaging). Staff phones subscribe to their inbox's topic, students
/// to their own. The backend sends when a report arrives or moves up, and on every chat message
/// (back-end/src/lib/push.js).
///
/// Android reads android/app/google-services.json. iOS gets the same values at build time
/// (`--dart-define-from-file=env/firebase-ios.json`, see [_iosOptions]) and Firebase needs the team's APNs key.
/// Without them Firebase does not start, and the app works as before without push.
class PushService extends GetxService {
  final GetStorage _box = GetStorage();
  bool _ready = false;

  /// Why push is not working, in words, for [status]. Empty when the last attempt went through.
  String lastError = '';

  /// Staff get their inbox's topic, a student their own (for staff replies).
  static String? topicFor(AppUser? user) => switch (user?.role) {
    UserRole.student => 'student_${user!.id}',
    UserRole.school when user!.schoolId != null => 'school_${user.schoolId}',
    UserRole.beg when user!.begId != null => 'beg_${user.begId}',
    UserRole.ministry => 'ministry',
    _ => null,
  };

  static bool get _ios => defaultTargetPlatform == TargetPlatform.iOS;

  /// The values of Firebase's GoogleService-Info.plist. Empty in a build made without the env file.
  static const FirebaseOptions _iosOptions = FirebaseOptions(
    apiKey: String.fromEnvironment('FIREBASE_IOS_API_KEY'),
    appId: String.fromEnvironment('FIREBASE_IOS_APP_ID'),
    messagingSenderId: String.fromEnvironment('FIREBASE_SENDER_ID'),
    projectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
  );

  Future<void> init(Rxn<AppUser> user) async {
    if (kIsWeb || (!_ios && defaultTargetPlatform != TargetPlatform.android)) return;
    if (_ios && _iosOptions.appId.isEmpty) {
      lastError = 'This build has no Firebase iOS config (env/firebase-ios.json)';
      return;
    }
    try {
      await Firebase.initializeApp(options: _ios ? _iosOptions : null);
    } catch (e) {
      debugPrint('Push off (no Firebase config?): $e');
      lastError = 'Firebase did not start: $e';
      return;
    }
    _ready = true;

    // In the foreground neither Android nor iOS shows anything by itself, so show it in the app.
    FirebaseMessaging.onMessage.listen((RemoteMessage m) {
      Get.find<NotificationService>().refresh();
      final String? route = _routeFor(m);
      if (route != null && Get.currentRoute == route) return; // that chat is open and updates itself
      PushBanner.show(
        title: m.notification?.title ?? 'Шинэ мэдэгдэл ирлээ',
        refCode: m.data['refCode']?.toString(),
        urgent: m.data['urgent'] == '1',
        onOpen: () => _open(m),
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
        await FirebaseMessaging.instance.requestPermission(); // Android 13+ and iOS ask once
        if (_ios && !await _apnsReady()) {
          lastError = 'Apple gave no push token within 5 s';
          return; // not saved as subscribed: tried again at next start
        }
        await FirebaseMessaging.instance.subscribeToTopic(topic);
      }
      await _box.write('pushTopic', topic);
      lastError = '';
    } catch (e) {
      debugPrint('Push topic sync failed: $e'); // offline: tried again at next start
      lastError = 'Subscribe failed: $e';
    }
  }

  /// What this phone knows about its own push setup, for the "Push төлөв" tile in Settings. Subscribes
  /// again first, so the answer is current. The FCM token lets Firebase's console send a test to this phone alone.
  // ponytail: plain English text for testers. Remove the tile before a store release.
  Future<String> status() async {
    final AppUser? user = Get.find<AuthService>().user.value;
    if (!_ready) return 'Firebase: NOT started\nReason: ${lastError.isEmpty ? 'platform without push' : lastError}';
    await sync(user);
    final FirebaseMessaging fm = FirebaseMessaging.instance;
    final List<String> out = <String>['Firebase: started'];
    Future<void> line(String label, Future<String> Function() read) async {
      try {
        out.add('$label: ${await read().timeout(const Duration(seconds: 10))}');
      } catch (e) {
        out.add('$label: ERROR $e');
      }
    }

    await line('Permission', () async => (await fm.getNotificationSettings()).authorizationStatus.name);
    if (_ios) await line('APNs token', () async => await fm.getAPNSToken() == null ? 'NONE' : 'received');
    // ignore: deprecated_member_use (the replacement is an event stream; one read is enough here)
    await line('FCM token', () async => await fm.getToken() ?? 'NONE');
    out.add('Topic wanted: ${topicFor(user) ?? '-'}');
    out.add('Topic subscribed: ${_box.read<String>('pushTopic') ?? '-'}');
    out.add('Last error: ${lastError.isEmpty ? '-' : lastError}');
    return out.join('\n');
  }

  /// iOS can subscribe to a topic only once Apple has given the phone its push token, which takes a moment
  /// after the permission prompt. False on the simulator, or when the student refused notifications.
  static Future<bool> _apnsReady() async {
    for (int i = 0; i < 10; i++) {
      if (await FirebaseMessaging.instance.getAPNSToken() != null) return true;
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    return false;
  }

  /// The report (and its chat) a push is about, as the logged-in user opens it.
  static String? _routeFor(RemoteMessage m) {
    final int? id = int.tryParse(m.data['reportId']?.toString() ?? '');
    final AppUser? user = Get.find<AuthService>().user.value;
    if (id == null || user == null) return null;
    return user.role == UserRole.student ? Routes.report(id) : Routes.staffReport(id);
  }

  void _open(RemoteMessage m) {
    final String? route = _routeFor(m);
    if (route != null && Get.currentRoute != route) Get.toNamed<void>(route);
  }
}
