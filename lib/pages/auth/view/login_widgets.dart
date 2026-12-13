import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/theme/app_theme.dart';

class PillField extends StatelessWidget {
  const PillField({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    required this.autofill,
    required this.action,
    this.obscure = false,
    this.suffix,
    this.onSubmitted,
    this.keyboard,
    this.invalid = false,
    this.code = false,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final String autofill;
  final TextInputAction action;
  final bool obscure;
  final Widget? suffix;
  final VoidCallback? onSubmitted;
  final TextInputType? keyboard;

  /// Red outline while the form shows an error about this field (paired with the error text, never colour alone).
  final bool invalid;

  /// One-time code: digits only, centred and spaced, no icon.
  final bool code;

  OutlineInputBorder _border(Color color, [double width = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(22),
    borderSide: BorderSide(color: color, width: width),
  );

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: hint,
      textField: true,
      child: TextField(
        controller: controller,
        obscureText: obscure,
        keyboardType: keyboard,
        autocorrect: false,
        textInputAction: action,
        autofillHints: <String>[autofill],
        onSubmitted: onSubmitted == null ? null : (_) => onSubmitted!(),
        // A tap anywhere outside the field closes the keyboard.
        onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
        textAlign: code ? TextAlign.center : TextAlign.start,
        maxLength: code ? 6 : null,
        inputFormatters: code ? <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly] : null,
        style: code
            ? const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, letterSpacing: 10)
            : const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: AppColors.fieldHint, fontSize: 14.5, letterSpacing: 0),
          prefixIcon: code ? null : Icon(icon, size: 19, color: invalid ? AppColors.sosText : AppColors.fieldHint),
          suffixIcon: suffix,
          counterText: '',
          filled: true,
          fillColor: Colors.white,
          contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: code ? 16 : 0),
          enabledBorder: invalid ? _border(AppColors.sosText, 1.5) : _border(AppColors.fieldBorder),
          focusedBorder: _border(invalid ? AppColors.sosText : AppColors.primary, 2),
        ),
      ),
    );
  }
}

class RememberRow extends StatelessWidget {
  const RememberRow({super.key, required this.value, required this.onTap});

  final bool value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Row(
        children: <Widget>[
          Checkbox(value: value, onChanged: (_) => onTap()),
          GestureDetector(
            onTap: onTap,
            child: const Text(
              'И-мэйл санах',
              style: TextStyle(color: Color(0xFF475569), fontSize: 13.5, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

class GradientButton extends StatelessWidget {
  const GradientButton({super.key, required this.label, required this.onPressed, this.busy = false});

  final String label;
  final VoidCallback onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: !busy,
      label: label,
      onTap: busy ? null : onPressed,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AppColors.button,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const <BoxShadow>[BoxShadow(color: Color(0x40315FC7), blurRadius: 14, offset: Offset(0, 6))],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: busy ? null : onPressed,
            borderRadius: BorderRadius.circular(24),
            child: SizedBox(
              height: 50,
              child: Center(
                child: busy
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            label,
                            style: const TextStyle(color: Colors.white, fontSize: 15.5, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Try it" buttons from the prototype, mapped to the seeded demo accounts.
class DemoLoginCard extends StatelessWidget {
  const DemoLoginCard({super.key, required this.onSelect});

  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: <Widget>[
          const Text(
            'Туршилтаар нэвтрэх',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _role(
                  Icons.person_outline_rounded,
                  'Сурагч',
                  const Color(0xFFF1F4FF),
                  const Color(0xFF274EA8),
                  'student1',
                ),
                const SizedBox(width: 8),
                _role(Icons.school_outlined, 'Багш', const Color(0xFFEEFCF4), const Color(0xFF0C3B26), 'school1'),
                const SizedBox(width: 8),
                _role(
                  Icons.verified_user_outlined,
                  'Удирдлагын хяналт',
                  const Color(0xFFF2EFFF),
                  const Color(0xFF281A59),
                  'ministry1',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _role(IconData icon, String label, Color surface, Color color, String account) {
    return Expanded(
      child: Semantics(
        button: true,
        label: 'Туршилтаар нэвтрэх: $label',
        onTap: () => onSelect(account),
        excludeSemantics: true,
        child: Material(
          color: surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: color.withValues(alpha: 0.15)),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onSelect(account),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(icon, color: color, size: 18),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.w700, height: 1.2),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
