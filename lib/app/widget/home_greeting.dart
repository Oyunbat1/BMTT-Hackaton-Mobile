import 'package:flutter/material.dart';

import 'home_card.dart';
import 'notification_button.dart';
import 'shimmer_box.dart';
import 'snowfall.dart';

/// "Өглөөний мэнд" etc. by the phone's clock, same hours as the prototype.
String timeOfDayGreeting([DateTime? now]) {
  final int h = (now ?? DateTime.now()).hour;
  if (h >= 5 && h < 12) return 'Өглөөний мэнд';
  if (h >= 12 && h < 18) return 'Өдрийн мэнд';
  if (h >= 18 && h < 22) return 'Оройн мэнд';
  return 'Үдшийн мэнд';
}

/// Top of the new home screens: a small line, a big welcome, a sentence and the bell, over two soft
/// colour glows with light snow. While [loading] it shows shimmering bars and no snow.
class HomeGreeting extends StatelessWidget {
  const HomeGreeting({
    super.key,
    required this.kicker,
    required this.title,
    required this.subtitle,
    required this.loading,
  });

  final String kicker;
  final String title;
  final String subtitle;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        const Positioned.fill(child: _HeaderGlow()),
        if (!loading) const Positioned.fill(child: Snowfall()),
        SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: loading ? const _GreetingSkeleton() : _content(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _content() {
    return Column(
      key: const ValueKey<String>('greeting'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Semantics(
                header: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      kicker,
                      style: const TextStyle(color: homeBodyColor, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      style: const TextStyle(
                        color: homeTitleColor,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                        letterSpacing: -0.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            const NotificationButton(round: true),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          subtitle,
          style: const TextStyle(color: homeBodyColor, fontSize: 13.5, fontWeight: FontWeight.w500, height: 1.4),
        ),
      ],
    );
  }
}

class _GreetingSkeleton extends StatelessWidget {
  const _GreetingSkeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      key: const ValueKey<String>('skeleton'),
      label: 'Мэндчилгээ ачаалж байна',
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    ShimmerBox(width: 96, height: 19, radius: 10),
                    SizedBox(height: 4),
                    ShimmerBox(width: 176, height: 29),
                  ],
                ),
              ),
              ShimmerBox(width: 44, height: 44, radius: 22),
            ],
          ),
          SizedBox(height: 10),
          ShimmerBox(width: 256, height: 19, radius: 8, soft: true),
        ],
      ),
    );
  }
}

/// Two soft glows behind the greeting (blue top-left, lilac top-right).
class _HeaderGlow extends StatelessWidget {
  const _HeaderGlow();

  @override
  Widget build(BuildContext context) {
    return const Stack(
      children: <Widget>[
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(-0.84, -1),
                radius: 1.2,
                colors: <Color>[Color(0xC7DAEBFF), Color(0x00DAEBFF)],
                stops: <double>[0, 0.64],
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0.9, -0.84),
                radius: 1.2,
                colors: <Color>[Color(0xB8E8DFFF), Color(0x00E8DFFF)],
                stops: <double>[0, 0.66],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
