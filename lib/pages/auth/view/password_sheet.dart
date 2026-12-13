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
          return SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Нууц үг тохируулах',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  sent
                      ? '${_emailCtrl.text.trim()} хаяг руу 6 оронтой код илгээлээ. Ирсэн и-мэйлээ шалгаад кодоо оруулна уу.'
                      : 'Анх удаа нэвтэрч байгаа эсвэл нууц үгээ мартсан бол @moes.edu.mn и-мэйлээ оруулна уу. '
                            'Бид баталгаажуулах код илгээнэ.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textMuted, fontSize: 13.5, height: 1.4),
                ),
                const SizedBox(height: 18),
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
          );
        }),
      ),
    );
  }
}
