import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../../app/model/user_model.dart';
import '../../../app/service/api_client.dart';
import '../../../app/service/auth_service.dart';
import '../../../app/service/biometric_service.dart';
import '../../auth/logic/auth_logic.dart';
import '../state/settings_state.dart';

class SettingsLogic extends GetxController {
  final SettingsState state = SettingsState();
  final AuthService _auth = Get.find<AuthService>();

  final BiometricService bio = Get.find<BiometricService>();

  AppUser? get user => _auth.user.value;

  void search(String text) => state.query.value = text.trim().toLowerCase();

  Future<void> logout() => _auth.logout();

  /// Email, school, class and education office for "Миний бүртгэл"; null when offline.
  Future<Map<String, dynamic>?> profile() async {
    try {
      final Map<String, dynamic> data = await Get.find<ApiClient>().get('/me');
      return data['profile'] as Map<String, dynamic>?;
    } on ApiException {
      return null;
    }
  }

  /// Off: forget the saved login. On: needs the password, so the app asks at the next sign-in.
  Future<void> toggleBiometric() async {
    if (bio.enabled.value) {
      await bio.clear();
      Get.snackbar(
        bio.label,
        'Унтраалаа. Дараа нь и-мэйл, нууц үгээрээ нэвтэрнэ.',
        snackPosition: SnackPosition.BOTTOM,
      );
    } else {
      await GetStorage().remove(AuthLogic.biometricDeclinedKey);
      Get.snackbar(
        bio.label,
        'Дараа нууц үгээрээ нэвтрэхэд асаах эсэхийг асууна.',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
