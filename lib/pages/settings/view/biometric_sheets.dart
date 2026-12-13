import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/widget/form_error.dart';
import '../../auth/view/biometric_offer_sheet.dart';
import '../../auth/view/login_widgets.dart';

/// Settings → turn Face ID / fingerprint on. Needs the password, because that is what the
/// phone keeps for the one-tap sign-in. Pops true once it is on.
class BiometricOnSheet extends StatefulWidget {
  const BiometricOnSheet({super.key, required this.label, required this.onSubmit});

  /// 'Face ID' or 'Хурууны хээ'.
  final String label;

  /// Returns an error to show, or null on success.
  final Future<String?> Function(String password) onSubmit;

  @override
  State<BiometricOnSheet> createState() => _BiometricOnSheetState();
}

class _BiometricOnSheetState extends State<BiometricOnSheet> {
  final TextEditingController _password = TextEditingController();
  bool _hidden = true;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _password.addListener(() {
      if (_error != null) setState(() => _error = null);
    });
  }

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _busy = true);
    final String? error = await widget.onSubmit(_password.text);
    if (!mounted) return;
    if (error == null) {
      Get.back<bool>(result: true);
    } else {
      setState(() {
        _busy = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool face = widget.label == 'Face ID';
    return _SheetFrame(
      children: <Widget>[
        ScanBadge(icon: face ? Icons.face_rounded : Icons.fingerprint_rounded),
        const SizedBox(height: 20),
        _Title('${widget.label}-аар нэвтрэх'),
        const SizedBox(height: 8),
        _Body(
          'Асаахын тулд нууц үгээ нэг удаа оруулна уу. Дараа нь ${face ? 'нүүрээ харуулаад' : 'хуруугаа хүргээд'} шууд нэвтэрнэ.',
        ),
        const SizedBox(height: 20),
        PillField(
          controller: _password,
          hint: 'Нууц үг',
          icon: Icons.lock_outline_rounded,
          autofill: AutofillHints.password,
          action: TextInputAction.done,
          obscure: _hidden,
          invalid: _error != null,
          onSubmitted: _submit,
          suffix: IconButton(
            tooltip: _hidden ? 'Нууц үгийг харуулах' : 'Нууц үгийг нуух',
            icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: AppColors.fieldHint),
            onPressed: () => setState(() => _hidden = !_hidden),
          ),
        ),
        if (_error != null) Padding(padding: const EdgeInsets.only(top: 10), child: FormError(_error!)),
        const SizedBox(height: 20),
        GradientButton(label: '${widget.label} асаах', busy: _busy, onPressed: _submit),
        const SizedBox(height: 6),
        _CancelButton(onPressed: () => Get.back<bool>(result: false)),
      ],
    );
  }
}

/// Settings → turn Face ID / fingerprint off. Pops true to turn it off.
class BiometricOffSheet extends StatelessWidget {
  const BiometricOffSheet({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final bool face = label == 'Face ID';
    return _SheetFrame(
      children: <Widget>[
        ScanBadge(icon: face ? Icons.face_retouching_off_rounded : Icons.fingerprint_rounded),
        const SizedBox(height: 20),
        _Title('$label-г унтраах уу?'),
        const SizedBox(height: 8),
        const _Body('Энэ утсанд хадгалсан нууц үг устна. Дараа нь и-мэйл, нууц үгээрээ нэвтэрнэ.'),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            onPressed: () => Get.back<bool>(result: true),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.sosSurface,
              foregroundColor: AppColors.sosText,
              shape: const StadiumBorder(),
              side: const BorderSide(color: Color(0xFFF5B5AE)),
            ),
            child: const Text('Унтраах', style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
          ),
        ),
        const SizedBox(height: 6),
        _CancelButton(onPressed: () => Get.back<bool>(result: false)),
      ],
    );
  }
}

/// White rounded sheet with a grab handle that rides above the keyboard.
class _SheetFrame extends StatelessWidget {
  const _SheetFrame({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(height: 26),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
    ),
  );
}

class _Body extends StatelessWidget {
  const _Body(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: const TextStyle(color: AppColors.textMuted, fontSize: 14.5, height: 1.45),
  );
}

class _CancelButton extends StatelessWidget {
  const _CancelButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 48,
    child: TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(foregroundColor: AppColors.textMuted, shape: const StadiumBorder()),
      child: const Text('Болих', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
    ),
  );
}
