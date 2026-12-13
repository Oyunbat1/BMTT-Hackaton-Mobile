import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:local_auth/local_auth.dart';

/// Face ID / fingerprint sign-in. The login and password are kept in the iOS Keychain or the
/// Android Keystore and only read back after the OS biometric check passes.
class BiometricService extends GetxService {
  static const String _key = 'biometricLogin';

  final LocalAuthentication _local = LocalAuthentication();
  final FlutterSecureStorage _store = const FlutterSecureStorage();

  /// The device has Face ID or a fingerprint set up.
  bool available = false;

  /// 'Face ID' or 'Хурууны хээ', for button and dialog text.
  String label = 'Face ID';

  /// Credentials are saved, so the login screen shows the biometric button.
  final RxBool enabled = false.obs;

  Future<BiometricService> init() async {
    try {
      final List<BiometricType> types = await _local.getAvailableBiometrics();
      available = types.isNotEmpty && await _local.isDeviceSupported();
      if (!types.contains(BiometricType.face)) label = 'Хурууны хээ';
      enabled.value = available && await _store.containsKey(key: _key);
    } on PlatformException {
      available = false;
    }
    return this;
  }

  Future<void> save(String login, String password) async {
    await _store.write(key: _key, value: jsonEncode(<String, String>{'login': login, 'password': password}));
    enabled.value = true;
  }

  Future<void> clear() async {
    await _store.delete(key: _key);
    enabled.value = false;
  }

  /// One OS check without reading anything, used when turning the feature on.
  Future<bool> confirm() async {
    try {
      return await _local.authenticate(localizedReason: '$label-аар нэвтрэхийг асаах');
    } on LocalAuthException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  /// Runs the OS check and returns the saved login, or null when cancelled or failed.
  Future<(String, String)?> unlock() async {
    try {
      final bool ok = await _local.authenticate(localizedReason: '$label-аар HeyBro!-д нэвтрэх');
      if (!ok) return null;
    } on LocalAuthException {
      return null;
    } on PlatformException {
      return null;
    }
    final String? raw = await _store.read(key: _key);
    if (raw == null) {
      enabled.value = false;
      return null;
    }
    final Map<String, dynamic> data = jsonDecode(raw) as Map<String, dynamic>;
    return (data['login'] as String, data['password'] as String);
  }
}
