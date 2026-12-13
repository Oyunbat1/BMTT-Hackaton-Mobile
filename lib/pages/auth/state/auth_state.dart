import 'package:get/get.dart';

class AuthState {
  final RxBool isLoading = false.obs;
  final RxBool obscurePassword = true.obs;
  final RxBool rememberLogin = false.obs;
  final RxnString error = RxnString();

  // Set-password sheet
  final RxBool codeSent = false.obs;
  final RxBool resetBusy = false.obs;
  final RxnString resetError = RxnString();
}
