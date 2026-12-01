import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/model/user_model.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widget/emergency_call_bar.dart';
import '../logic/auth_logic.dart';
import '../suite/auth_pages.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final AuthLogic controller = Get.find<AuthLogic>();
  final TextEditingController _loginCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();

  @override
  void dispose() {
    _loginCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final AppUser? user = await controller.login(_loginCtrl.text, _passCtrl.text);
    if (user != null) AuthPages.goHome(user);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(24),
              children: <Widget>[
                const Icon(Icons.shield_outlined, size: 64, color: AppColors.sos),
                const SizedBox(height: 12),
                Text(
                  'Чи ганцаараа биш',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(
                  'Дээрэлхэлтийн тухай нууцаар мэдэгдээрэй',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 32),
                TextField(
                  controller: _loginCtrl,
                  textInputAction: TextInputAction.next,
                  autofillHints: const <String>[AutofillHints.username],
                  decoration: const InputDecoration(labelText: 'Нэвтрэх нэр'),
                ),
                const SizedBox(height: 16),
                Obx(
                  () => TextField(
                    controller: _passCtrl,
                    obscureText: controller.state.obscurePassword.value,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    autofillHints: const <String>[AutofillHints.password],
                    decoration: InputDecoration(
                      labelText: 'Нууц үг',
                      suffixIcon: IconButton(
                        onPressed: controller.togglePassword,
                        icon: Icon(
                          controller.state.obscurePassword.value ? Icons.visibility : Icons.visibility_off,
                        ),
                      ),
                    ),
                  ),
                ),
                Obx(() {
                  final String? error = controller.state.error.value;
                  if (error == null) return const SizedBox(height: 24);
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text(error, style: const TextStyle(color: AppColors.sos)),
                  );
                }),
                Obx(() {
                  final bool busy = controller.state.isLoading.value;
                  return FilledButton(
                    onPressed: busy ? null : _submit,
                    child: busy
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Text('Нэвтрэх'),
                  );
                }),
                const SizedBox(height: 32),
                Text(
                  'Яаралтай аюултай байвал шууд залга:',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                const EmergencyCallBar(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
