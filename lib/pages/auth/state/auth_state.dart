import 'package:get/get.dart';

class AuthState {
  final RxBool isLoading = false.obs;
  final RxBool obscurePassword = true.obs;
  final RxnString error = RxnString();
}
