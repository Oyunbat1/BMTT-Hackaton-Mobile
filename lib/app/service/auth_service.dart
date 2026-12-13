import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../model/user_model.dart';
import '../routes/app_routes.dart';
import 'api_client.dart';

/// Holds the logged-in user + token and keeps them across app restarts.
class AuthService extends GetxService {
  final ApiClient _api = Get.find<ApiClient>();
  final GetStorage _box = GetStorage();

  final Rxn<AppUser> user = Rxn<AppUser>();

  bool get isLoggedIn => user.value != null;

  @override
  void onInit() {
    super.onInit();
    _api.onUnauthorized = _onSessionExpired;
    _restore();
  }

  void _restore() {
    final String? token = _box.read<String>('token');
    final Map<dynamic, dynamic>? json = _box.read<Map<dynamic, dynamic>>('user');
    if (token == null || json == null) return;
    _api.token = token;
    user.value = AppUser.fromJson(Map<String, dynamic>.from(json));
  }

  Future<AppUser> login(String login, String password) async {
    final Map<String, dynamic> data = await _api.post('/auth/login', <String, dynamic>{
      'login': login,
      'password': password,
    });
    final AppUser me = AppUser.fromJson(data['user'] as Map<String, dynamic>);
    _api.token = data['token'] as String;
    user.value = me;
    await _box.write('token', _api.token);
    await _box.write('user', me.toJson());
    return me;
  }

  /// Emails a 6-digit code for setting a password: first sign-in and "forgot password" are one flow.
  Future<void> requestPasswordCode(String email) =>
      _api.post('/auth/password/request', <String, dynamic>{'email': email});

  Future<void> resetPassword(String email, String code, String password) =>
      _api.post('/auth/password/reset', <String, dynamic>{'email': email, 'code': code, 'password': password});

  /// Confirms the saved token still works. Throws ApiException on network errors.
  Future<void> verify() => _api.get('/me');

  Future<void> logout() async {
    _api.token = null;
    user.value = null;
    await _box.remove('token');
    await _box.remove('user');
  }

  Future<void> _onSessionExpired() async {
    await logout();
    Get.offAllNamed<void>(Routes.login);
    Get.snackbar('Холболт дууссан', 'Дахин нэвтэрнэ үү.', snackPosition: SnackPosition.BOTTOM);
  }
}
