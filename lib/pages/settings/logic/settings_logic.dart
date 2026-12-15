import 'dart:typed_data';

import 'package:flutter/material.dart' show Colors;
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

import '../../../app/model/user_model.dart';
import '../../../app/service/api_client.dart';
import '../../../app/service/auth_service.dart';
import '../../../app/service/biometric_service.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widget/app_feedback.dart';
import '../../auth/logic/auth_logic.dart';
import '../state/settings_state.dart';
import '../view/biometric_sheets.dart';

class SettingsLogic extends GetxController {
  final SettingsState state = SettingsState();
  final AuthService _auth = Get.find<AuthService>();
  final ApiClient _api = Get.find<ApiClient>();

  final BiometricService bio = Get.find<BiometricService>();

  AppUser? get user => _auth.user.value;

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  void search(String text) => state.query.value = text.trim().toLowerCase();

  Future<void> logout() => _auth.logout();

  /// Email, school, class, education office and photo time for "Миний бүртгэл"; stays null when offline.
  Future<void> loadProfile() async {
    state.profileLoading.value = true;
    try {
      final Map<String, dynamic> data = await _api.get('/me');
      final Map<String, dynamic>? p = data['profile'] as Map<String, dynamic>?;
      state.profile.value = p;
      state.avatarAt.value = (p?['avatarAt'] as num?)?.toInt();
    } on ApiException {
      // Offline: the sheet shows dashes and the avatar falls back to initials.
    } finally {
      state.profileLoading.value = false;
    }
  }

  /// Students only. Pick, then crop to a square (shown as a circle); the cropper shrinks it to 512 px.
  Future<void> pickAvatar(ImageSource source) async {
    final CroppedFile? file;
    try {
      final XFile? picked = await ImagePicker().pickImage(source: source, maxWidth: 1600, maxHeight: 1600);
      if (picked == null) return; // cancelled
      file = await ImageCropper().cropImage(
        sourcePath: picked.path,
        aspectRatio: const CropAspectRatio(ratioX: 1, ratioY: 1),
        maxWidth: 512,
        maxHeight: 512,
        compressQuality: 82,
        uiSettings: <PlatformUiSettings>[
          AndroidUiSettings(
            toolbarTitle: 'Зураг тайрах',
            toolbarColor: AppColors.primary,
            toolbarWidgetColor: Colors.white,
            activeControlsWidgetColor: AppColors.primary,
            cropStyle: CropStyle.circle,
            lockAspectRatio: true,
            hideBottomControls: true,
          ),
          IOSUiSettings(
            title: 'Зураг тайрах',
            doneButtonTitle: 'Болсон',
            cancelButtonTitle: 'Болих',
            cropStyle: CropStyle.circle,
            aspectRatioLockEnabled: true,
            resetAspectRatioEnabled: false,
            aspectRatioPickerButtonHidden: true,
          ),
        ],
      );
    } catch (_) {
      AppFeedback.error('Зураг нээж чадсангүй. Тохиргоонд камер, зургийн сангийн зөвшөөрлөө шалгана уу.');
      return;
    }
    if (file == null) return; // cancelled in the cropper
    final Uint8List bytes = await file.readAsBytes();
    final String type = bytes.isNotEmpty && bytes[0] == 0x89 ? 'image/png' : 'image/jpeg';
    state.avatarBusy.value = true;
    try {
      final Map<String, dynamic> res = await _api.postBytes('/me/avatar', bytes, type);
      state.avatarAt.value = (res['avatarAt'] as num?)?.toInt() ?? DateTime.now().millisecondsSinceEpoch;
      AppFeedback.success('Профайл зураг шинэчлэгдлээ');
    } on ApiException catch (e) {
      AppFeedback.error(e.message);
    } finally {
      state.avatarBusy.value = false;
    }
  }

  /// Saves the phone number or the contact email ("" clears it). Returns an error to show, or null.
  Future<String?> saveContact(String key, String value) async {
    final String v = value.trim();
    if (key == 'phone' && !RegExp(r'^(\+?\d{8,15})?$').hasMatch(v)) return 'Утасны дугаараа зөв оруулна уу (8 орон)';
    if (key == 'contactEmail' && v.isNotEmpty && !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v)) {
      return 'И-мэйл хаягаа зөв оруулна уу';
    }
    try {
      await _api.patch('/me', <String, dynamic>{key: v});
    } on ApiException catch (e) {
      return e.message;
    }
    state.profile.value = <String, dynamic>{...?state.profile.value, key: v.isEmpty ? null : v};
    return null;
  }

  Future<void> removeAvatar() async {
    state.avatarBusy.value = true;
    try {
      await _api.delete('/me/avatar');
      state.avatarAt.value = null;
      AppFeedback.success('Профайл зураг устгагдлаа');
    } on ApiException catch (e) {
      AppFeedback.error(e.message);
    } finally {
      state.avatarBusy.value = false;
    }
  }

  /// On: asks for the password here (it is what the phone stores) and checks it with Face ID.
  /// Off: confirms, then forgets the saved login.
  Future<void> toggleBiometric() async {
    if (bio.enabled.value) {
      final bool? off = await Get.bottomSheet<bool>(BiometricOffSheet(label: bio.label), isScrollControlled: true);
      if (off != true) return;
      await bio.clear();
      AppFeedback.success('${bio.label} унтарлаа', 'Дараа нь и-мэйл, нууц үгээрээ нэвтэрнэ.');
    } else {
      final bool? on = await Get.bottomSheet<bool>(
        BiometricOnSheet(label: bio.label, onSubmit: enableBiometric),
        isScrollControlled: true,
      );
      if (on == true) AppFeedback.success('${bio.label} асаалттай', 'Дараагийн удаа нэг товшилтоор нэвтэрнэ.');
    }
  }

  /// Checks [password] against the server, then Face ID, then saves both. Returns an error to show, or null.
  Future<String?> enableBiometric(String password) async {
    if (password.isEmpty) return 'Нууц үгээ оруулна уу';
    if (state.profile.value == null) await loadProfile();
    final String? login = state.profile.value?['login'] as String?;
    if (login == null) return 'Сервертэй холбогдож чадсангүй. Интернэтээ шалгана уу.';
    try {
      await _auth.login(login, password);
    } on ApiException catch (e) {
      return e.status == 401 ? 'Нууц үг буруу байна' : e.message;
    }
    if (!await bio.confirm()) return '${bio.label} баталгаажсангүй. Дахин оролдоно уу.';
    await bio.save(login, password);
    await GetStorage().remove(AuthLogic.biometricDeclinedKey);
    return null;
  }
}
