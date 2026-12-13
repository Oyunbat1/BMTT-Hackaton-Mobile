import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/config/app_config.dart';
import '../../../app/model/user_model.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widget/app_feedback.dart';
import '../../../app/widget/emergency_call_bar.dart';
import '../../../app/widget/form_error.dart';
import '../../../app/widget/hearme_art.dart';
import '../logic/auth_logic.dart';
import '../suite/auth_pages.dart';
import 'biometric_offer_sheet.dart';
import 'login_widgets.dart';
import 'password_sheet.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final AuthLogic controller = Get.find<AuthLogic>();
  late final TextEditingController _loginCtrl = TextEditingController(text: controller.rememberedLogin);
  final TextEditingController _passCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    // The error and red outline go away as soon as the user starts fixing the input.
    void clear() => controller.state.error.value = null;
    _loginCtrl.addListener(clear);
    _passCtrl.addListener(clear);
  }

  @override
  void dispose() {
    _loginCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _go(Future<AppUser?> attempt) async {
    FocusScope.of(context).unfocus();
    final AppUser? user = await attempt;
    if (user != null) await _home(user);
  }

  Future<void> _home(AppUser user) async {
    if (controller.shouldOfferBiometric) {
      final bool? yes = await Get.bottomSheet<bool>(
        BiometricOfferSheet(label: controller.bio.label),
        isScrollControlled: true,
        isDismissible: false,
        enableDrag: false,
      );
      await controller.answerBiometric(yes ?? false);
    }
    AuthPages.goHome(user);
  }

  Future<void> _openPasswordSheet() async {
    controller.openPasswordSheet();
    final AppUser? user = await Get.bottomSheet<AppUser>(
      PasswordSheet(email: _loginCtrl.text.trim()),
      isScrollControlled: true,
    );
    if (user != null) await _home(user);
  }

  void _submit() => _go(controller.login(_loginCtrl.text, _passCtrl.text));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppFeedback.frame(
        Stack(
          children: <Widget>[
            const Positioned(left: 0, bottom: 0, child: LoginBottomBlob()),
            const Positioned(left: 0, right: 0, top: 0, child: LoginTopWave()),
            SafeArea(
              child: ListView(
                // No bounce: the screen stays put when everything fits; it only scrolls if it doesn't
                // (small phone, keyboard open).
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(32, 48, 32, 16),
                children: <Widget>[
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      BrandLogo(),
                      SizedBox(width: 10),
                      Text('HeyBro!', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Image.asset('assets/images/login_characters.png', height: 110, excludeFromSemantics: true),
                  const SizedBox(height: 6),
                  const _Greeting(),
                  const SizedBox(height: 14),
                  Obx(
                    () => PillField(
                      controller: _loginCtrl,
                      invalid: controller.state.error.value != null && _loginCtrl.text.trim().isEmpty,
                      hint: 'И-мэйл хаяг',
                      keyboard: TextInputType.emailAddress,
                      icon: Icons.mail_outline_rounded,
                      autofill: AutofillHints.username,
                      action: TextInputAction.next,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Obx(
                    () => PillField(
                      controller: _passCtrl,
                      // An empty email is the email's fault; anything else is about the password.
                      invalid:
                          controller.state.error.value != null &&
                          (_loginCtrl.text.trim().isNotEmpty || _passCtrl.text.isEmpty),
                      hint: 'Нууц үг',
                      icon: Icons.lock_outline_rounded,
                      autofill: AutofillHints.password,
                      obscure: controller.state.obscurePassword.value,
                      action: TextInputAction.done,
                      onSubmitted: _submit,
                      suffix: IconButton(
                        onPressed: controller.togglePassword,
                        tooltip: controller.state.obscurePassword.value ? 'Нууц үг харуулах' : 'Нууц үг нуух',
                        color: AppColors.fieldHint,
                        icon: Icon(
                          controller.state.obscurePassword.value
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          size: 19,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Obx(
                          () => RememberRow(
                            value: controller.state.rememberLogin.value,
                            onTap: controller.toggleRemember,
                          ),
                        ),
                      ),
                      TextButton(onPressed: _openPasswordSheet, child: const Text('Нууц үг мартсан')),
                    ],
                  ),
                  Obx(() {
                    final String? error = controller.state.error.value;
                    if (error == null) return const SizedBox(height: 12);
                    return Padding(padding: const EdgeInsets.fromLTRB(0, 4, 0, 14), child: FormError(error));
                  }),
                  Obx(
                    () => GradientButton(label: 'Нэвтрэх', busy: controller.state.isLoading.value, onPressed: _submit),
                  ),
                  Obx(() {
                    if (!controller.bio.enabled.value) return const SizedBox.shrink();
                    final bool face = controller.bio.label == 'Face ID';
                    return Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: OutlinedButton.icon(
                        onPressed: controller.state.isLoading.value ? null : () => _go(controller.biometricLogin()),
                        icon: Icon(face ? Icons.face_rounded : Icons.fingerprint_rounded, size: 22),
                        label: Text('${controller.bio.label}-аар нэвтрэх'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(50),
                          shape: const StadiumBorder(),
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.fieldBorder),
                          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                      ),
                    );
                  }),
                  if (AppConfig.demoLogin) ...<Widget>[
                    const SizedBox(height: 12),
                    DemoLoginCard(onSelect: (String account) => _go(controller.demoLogin(account))),
                  ],
                  const SizedBox(height: 18),
                  const Text(
                    'Хүүхдийн утас, цагдаа руу залгах бол доорхи товчыг дарна уу.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.35),
                  ),
                  const SizedBox(height: 10),
                  const EmergencyCallBar(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Hey Өглөөний мэнд Bro!" — the greeting follows the time of day. One line, shrinks on narrow phones.
class _Greeting extends StatelessWidget {
  const _Greeting();

  static String get _part {
    final int h = DateTime.now().hour;
    if (h >= 5 && h < 12) return 'Өглөөний мэнд';
    if (h >= 12 && h < 18) return 'Өдрийн мэнд';
    return 'Оройн мэнд';
  }

  @override
  Widget build(BuildContext context) {
    const TextStyle brand = TextStyle(color: AppColors.primary);
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text.rich(
        TextSpan(
          children: <TextSpan>[
            const TextSpan(text: 'Hey ', style: brand),
            TextSpan(text: _part),
            const TextSpan(text: ' Bro!', style: brand),
          ],
        ),
        maxLines: 1,
        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
      ),
    );
  }
}
