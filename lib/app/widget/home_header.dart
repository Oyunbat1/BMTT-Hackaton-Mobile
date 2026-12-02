import 'package:flutter/material.dart';

import 'hearme_art.dart';
import 'notification_button.dart';

/// Blue gradient header with logo, bell, avatar and greeting.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.name, required this.onNotifications, this.subtitle});

  final String name;
  final String? subtitle;
  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context) {
    final String initial = name.isEmpty ? '?' : name.characters.first.toUpperCase();
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFF3F5FC4), Color(0xFF6388F5), Color(0xFF8670F7)],
        ),
      ),
      child: Column(
        children: <Widget>[
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
              child: Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const BrandLogo(size: 38, background: Color(0x33FFFFFF)),
                      const SizedBox(width: 10),
                      const Text(
                        'HearMe',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
                      ),
                      const Spacer(),
                      NotificationButton(onPressed: onNotifications, onGradient: true),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Container(
                        width: 52,
                        height: 52,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0x40315FC7),
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white38, width: 2),
                        ),
                        child: ExcludeSemantics(
                          child: Text(
                            initial,
                            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            const Text(
                              'Тавтай морилно уу',
                              style: TextStyle(color: Colors.white, fontSize: 12.5, fontWeight: FontWeight.w600),
                            ),
                            Text(
                              name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                height: 1.25,
                              ),
                            ),
                            if (subtitle != null)
                              Text(subtitle!, style: const TextStyle(color: Colors.white, fontSize: 12.5)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const HeaderWave(),
        ],
      ),
    );
  }
}
