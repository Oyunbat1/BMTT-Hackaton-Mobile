import 'package:flutter/material.dart';

import 'hearme_art.dart';

/// Large colored card with a mascot and an arrow ("Тусламж хүсэх" / "Гомдол гаргах").
class ActionCard extends StatelessWidget {
  const ActionCard({
    super.key,
    required this.title,
    required this.surface,
    required this.titleColor,
    required this.arrowColor,
    required this.mood,
    required this.halo,
    required this.onTap,
    this.description,
    this.descriptionColor,
  });

  final String title;
  final String? description;
  final Color surface;
  final Color titleColor;
  final Color? descriptionColor;
  final Color arrowColor;
  final Mascot mood;
  final Color halo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: description == null ? title : '$title. $description',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: surface,
        borderRadius: BorderRadius.circular(26),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: TextStyle(color: titleColor, fontSize: 20, fontWeight: FontWeight.w800, height: 1.35),
                      ),
                      if (description != null) ...<Widget>[
                        const SizedBox(height: 6),
                        Text(
                          description!,
                          style: TextStyle(color: descriptionColor ?? titleColor, fontSize: 13.5, height: 1.35),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    MascotFace(mood: mood, halo: halo),
                    const SizedBox(height: 4),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: Icon(Icons.north_east_rounded, color: arrowColor, size: 20),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
