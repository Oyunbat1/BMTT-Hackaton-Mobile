import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/model/user_model.dart';
import '../../../app/theme/app_theme.dart';
import '../logic/auth_logic.dart';
import 'login_widgets.dart';

/// First sign-in and "forgot password": email, then the emailed code and a new password.
/// Pops with the signed-in user on success.
class PasswordSheet extends StatefulWidget {
  const PasswordSheet({super.key, required this.email});

  final String email;

  @override
  State<PasswordSheet> createState() => _PasswordSheetState();
}

class _PasswordSheetState extends State<PasswordSheet> {
  final AuthLogic controller = Get.find<AuthLogic>();
  late final TextEditingController _emailCtrl = TextEditingController(text: widget.email);
  final TextEditingController _codeCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();

  @override
  void dispose() {
    _emailCtrl.dispose();
    _codeCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _requestCode() {
    FocusScope.of(context).unfocus();
    controller.requestCode(_emailCtrl.text);
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final AppUser? user = await controller.setPassword(_emailCtrl.text, _codeCtrl.text, _passCtrl.text);
    if (user != null) Get.back<AppUser>(result: user);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(24, 12, 24, 24 + MediaQuery.viewInsetsOf(context).bottom),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Obx(() {
          final bool sent = controller.state.codeSent.value;
          final bool busy = controller.state.resetBusy.value;
          final String? error = controller.state.resetError.value;
          // Scrolls when the keyboard leaves too little room (small phones, second step).
          // Tall enough that the fields sit in the middle of the sheet, not pressed to the top.
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: MediaQuery.sizeOf(context).height * 0.55),
              child: IntrinsicHeight(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Center(
                      child: Container(
                        width: 64,
                        height: 64,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.helpSurface,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          sent ? Icons.mark_email_read_outlined : Icons.lock_reset_rounded,
                          color: AppColors.primary,
                          size: 30,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      sent ? 'Кодоо оруулна уу' : 'Нууц үг мартсан',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      sent
                          ? '6 оронтой кодыг дараах хаяг руу илгээлээ'
                          : 'Анх нэвтэрч байгаа эсвэл нууц үгээ мартсан уу?',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.textMuted, fontSize: 14, height: 1.4),
                    ),
                    const SizedBox(height: 8),
                    if (sent)
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Text(
                            _emailCtrl.text.trim(),
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      )
                    else
                      const Text(
                        '@moes.edu.mn и-мэйлээ оруулбал баталгаажуулах код илгээнэ.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.4),
                      ),
                    const SizedBox(height: 20),
                    if (!sent)
                      PillField(
                        controller: _emailCtrl,
                        hint: 'И-мэйл хаяг',
                        icon: Icons.mail_outline_rounded,
                        autofill: AutofillHints.email,
                        keyboard: TextInputType.emailAddress,
                        action: TextInputAction.done,
                        onSubmitted: _requestCode,
                      )
                    else ...<Widget>[
                      PillField(
                        controller: _codeCtrl,
                        hint: '6 оронтой код',
                        icon: Icons.pin_outlined,
                        autofill: AutofillHints.oneTimeCode,
                        keyboard: TextInputType.number,
                        action: TextInputAction.next,
                      ),
                      const SizedBox(height: 10),
                      PillField(
                        controller: _passCtrl,
                        hint: 'Шинэ нууц үг (8+ тэмдэгт)',
                        icon: Icons.lock_outline_rounded,
                        autofill: AutofillHints.newPassword,
                        obscure: true,
                        action: TextInputAction.done,
                        onSubmitted: _save,
                      ),
                    ],
                    if (error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          error,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.sosText, fontWeight: FontWeight.w600),
                        ),
                      ),
                    const SizedBox(height: 16),
                    GradientButton(
                      label: sent ? 'Нууц үг хадгалах' : 'Код авах',
                      busy: busy,
                      onPressed: sent ? _save : _requestCode,
                    ),
                    if (sent)
                      TextButton(
                        onPressed: busy ? null : controller.openPasswordSheet,
                        child: const Text('И-мэйл солих / код дахин авах'),
                      ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
