import 'package:get/get.dart';

class SettingsState {
  final RxString query = ''.obs;

  /// /api/me "profile": login, school, className, beg, avatarAt. Null until loaded or when offline.
  final Rxn<Map<String, dynamic>> profile = Rxn<Map<String, dynamic>>();
  final RxBool profileLoading = false.obs;

  /// Photo change time (epoch ms), null = no photo. Drives every UserAvatar of this user.
  final RxnInt avatarAt = RxnInt();
  final RxBool avatarBusy = false.obs;
}
