import 'package:flutter/material.dart';

import '../../../app/theme/app_theme.dart';

/// White rounded section of the form.
class FormPanel extends StatelessWidget {
  const FormPanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

/// Section title. A required field gets a red star that the screen reader says as a word.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key, this.required = false});

  final String text;
  final bool required;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      label: required ? '$text. Заавал бөглөнө' : text,
      excludeSemantics: true,
      child: Text.rich(
        TextSpan(
          text: text,
          children: <InlineSpan>[
            if (required)
              const TextSpan(
                text: ' *',
                style: TextStyle(color: AppColors.sosText),
              ),
          ],
        ),
        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
      ),
    );
  }
}

/// A coloured card the child picks with one tap (one choice in a group).
class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
    super.key,
    required this.title,
    required this.hint,
    required this.selected,
    required this.onTap,
    required this.surface,
    required this.titleColor,
    required this.bodyColor,
    required this.leading,
  });

  final String title;
  final String hint;
  final bool selected;
  final VoidCallback onTap;
  final Color surface;
  final Color titleColor;
  final Color bodyColor;
  final Widget leading;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      label: '$title. $hint',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: selected ? titleColor : Colors.transparent, width: 2),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: <Widget>[
                SizedBox(width: 48, height: 48, child: Center(child: leading)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: TextStyle(color: titleColor, fontSize: 15, fontWeight: FontWeight.w800, height: 1.3),
                      ),
                      const SizedBox(height: 3),
                      Text(hint, style: TextStyle(color: bodyColor, fontSize: 12.5, height: 1.35)),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                _RadioDot(selected: selected, color: titleColor),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RadioDot extends StatelessWidget {
  const _RadioDot({required this.selected, required this.color});

  final bool selected;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: selected ? color : Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: selected ? color : AppColors.border, width: 2),
      ),
      child: selected ? const Icon(Icons.check_rounded, color: Colors.white, size: 16) : null,
    );
  }
}
