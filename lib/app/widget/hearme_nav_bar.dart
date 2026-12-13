import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class NavItem {
  const NavItem(this.label, this.icon, this.activeIcon);

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// White rounded bottom bar. [center] (the emergency button) sits in the middle when given.
class HearMeNavBar extends StatelessWidget {
  const HearMeNavBar({super.key, required this.items, required this.index, required this.onSelect, this.center});

  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onSelect;
  final Widget? center;

  /// How far the emergency button rises above the white bar: its 78 pt circle plus two label lines,
  /// minus one tab's height. The bar itself stays as tall as the tabs.
  static const double _lift = 56;

  @override
  Widget build(BuildContext context) {
    final List<Widget> children = <Widget>[
      for (int i = 0; i < items.length; i++)
        Expanded(
          child: _NavButton(item: items[i], selected: i == index, onTap: () => onSelect(i)),
        ),
    ];
    // Keep the centre slot empty in the bar; the button is drawn over it below.
    if (center != null) children.insert(items.length ~/ 2, const SizedBox(width: 110));

    final Widget bar = Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        boxShadow: <BoxShadow>[BoxShadow(color: Color(0x140F172A), blurRadius: 18, offset: Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: children),
        ),
      ),
    );
    if (center == null) return bar;

    // The Stack is tall enough to contain the raised button, so all of it stays tappable.
    // Pages behind it use Scaffold.extendBody, so the screen shows through above the bar.
    return Stack(
      alignment: Alignment.bottomCenter,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: _lift),
          child: bar,
        ),
        Positioned(
          bottom: MediaQuery.paddingOf(context).bottom + 8,
          child: SizedBox(width: 110, child: center),
        ),
      ],
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({required this.item, required this.selected, required this.onTap});

  final NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color color = selected ? AppColors.primary : AppColors.textMuted;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      onTap: onTap,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(selected ? item.activeIcon : item.icon, color: color, size: 23),
              const SizedBox(height: 3),
              FittedBox(
                child: Text(
                  item.label,
                  style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
