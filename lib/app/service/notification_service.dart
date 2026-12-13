import 'dart:async';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../model/notification_model.dart';
import '../model/user_model.dart';
import 'api_client.dart';
import 'auth_service.dart';

/// The notification list for the logged-in user, which of them were seen, and the unread count
/// shown on the bell. Refreshed on login, when a screen asks, and every [pollEvery] while the app
/// is open. "Seen" is stored on this device, per user.
class NotificationService extends GetxService {
  static const Duration pollEvery = Duration(seconds: 45);
  static const int _maxStoredKeys = 500;

  final ApiClient _api = Get.find<ApiClient>();
  final AuthService _auth = Get.find<AuthService>();
  final GetStorage _box = GetStorage();

  final RxList<AppNotification> items = <AppNotification>[].obs;
  final RxSet<String> readKeys = <String>{}.obs;
  final RxBool isLoading = false.obs;
  final RxnString error = RxnString();

  Timer? _timer;

  /// Reads observables, so call it inside Obx to keep the bell badge live.
  int get unread => items.where((AppNotification n) => !readKeys.contains(n.key)).length;

  bool isRead(AppNotification n) => readKeys.contains(n.key);

  String get _storageKey => 'readNotifications_${_auth.user.value?.id}';

  @override
  void onInit() {
    super.onInit();
    ever<AppUser?>(_auth.user, (AppUser? user) => _onUser(user, fetchNow: true));
    // A session restored at startup: the splash screen checks the token first, then calls refresh().
    _onUser(_auth.user.value, fetchNow: false);
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  void _onUser(AppUser? user, {required bool fetchNow}) {
    _timer?.cancel();
    _timer = null;
    items.clear();
    readKeys.clear();
    error.value = null;
    if (user == null) return;
    readKeys.addAll((_box.read<List<dynamic>>(_storageKey) ?? <dynamic>[]).cast<String>());
    _timer = Timer.periodic(pollEvery, (Timer _) => refresh());
    if (fetchNow) refresh();
  }

  /// Safe to call often: a fetch already running is not repeated.
  Future<void> refresh() async {
    final int? forUser = _auth.user.value?.id;
    if (forUser == null || isLoading.value) return;
    isLoading.value = true;
    try {
      final Map<String, dynamic> data = await _api.get('/notifications');
      if (_auth.user.value?.id != forUser) return; // logged out or switched account meanwhile
      items.assignAll(
        (data['notifications'] as List<dynamic>)
            .map((dynamic n) => AppNotification.fromJson(n as Map<String, dynamic>))
            .toList(),
      );
      error.value = null;
    } on ApiException catch (e) {
      error.value = e.message;
    } on TypeError {
      error.value = unreadable; // a field the app did not expect: show it, do not crash
    } finally {
      isLoading.value = false;
    }
  }

  static const String unreadable = 'Мэдээллийг уншиж чадсангүй. Аппаа шинэчилнэ үү.';

  void markRead(AppNotification n) => _markKeys(<String>[n.key]);

  void markAllRead() => _markKeys(items.map((AppNotification n) => n.key));

  /// Opening a report counts as seeing everything about it.
  void markReportRead(int reportId) =>
      _markKeys(items.where((AppNotification n) => n.reportId == reportId).map((AppNotification n) => n.key));

  void _markKeys(Iterable<String> keys) {
    final List<String> fresh = keys.where((String k) => !readKeys.contains(k)).toList();
    if (fresh.isEmpty) return;
    readKeys.addAll(fresh);
    final List<String> all = readKeys.toList();
    _box.write(_storageKey, all.length > _maxStoredKeys ? all.sublist(all.length - _maxStoredKeys) : all);
  }
}
