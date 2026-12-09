import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// One flake of the header snow, values copied from the prototype (left/top are fractions of the area).
class _Flake {
  const _Flake(this.left, this.staticTop, this.size, this.opacity, this.durationSec, this.delaySec, this.drift);

  final double left;
  final double staticTop;
  final double size;
  final double opacity;
  final double durationSec;
  final double delaySec;
  final double drift;
}

const List<_Flake> _flakes = <_Flake>[
  _Flake(.07, .18, 4, .68, 6.4, -1.2, 6),
  _Flake(.16, .48, 5.5, .56, 8.2, -4.1, -5),
  _Flake(.25, .26, 3.5, .72, 5.6, -2.4, 5),
  _Flake(.34, .62, 5, .52, 9.1, -5.3, -7),
  _Flake(.43, .22, 4, .65, 7, -0.9, 4),
  _Flake(.53, .54, 6, .5, 9.8, -6.2, -6),
  _Flake(.62, .30, 3.5, .7, 5.9, -3, 5),
  _Flake(.72, .66, 4.5, .58, 7.8, -4.8, -4),
  _Flake(.81, .20, 5, .64, 8.5, -1.8, 6),
  _Flake(.90, .44, 4, .6, 6.7, -3.7, -5),
  _Flake(.48, .76, 3.5, .48, 7.4, -2.1, 4),
  _Flake(.94, .72, 4.5, .52, 8.9, -5.9, -6),
];

/// Light winter snow drifting down behind a header. Fills its parent and is hidden from screen
/// readers. With "reduce motion" on, the flakes stand still.
class Snowfall extends StatefulWidget {
  const Snowfall({super.key});

  @override
  State<Snowfall> createState() => _SnowfallState();
}

class _SnowfallState extends State<Snowfall> with SingleTickerProviderStateMixin {
  // A long-running clock; each flake loops on its own period.
  late final AnimationController _clock = AnimationController(vsync: this, duration: const Duration(hours: 1))
    ..repeat();

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool still = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: IgnorePointer(
        child: ClipRect(
          child: CustomPaint(painter: _SnowPainter(still ? null : _clock), size: Size.infinite),
        ),
      ),
    );
  }
}

class _SnowPainter extends CustomPainter {
  _SnowPainter(this.clock) : super(repaint: clock);

  final AnimationController? clock;

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  @override
  void paint(Canvas canvas, Size size) {
    final double seconds = (clock?.value ?? 0) * 3600;
    final Paint glow = Paint()..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
    final Paint flakePaint = Paint();
    for (final _Flake f in _flakes) {
      double dx = 0, dy, scale = 1, opacity;
      if (clock == null) {
        dy = f.staticTop * size.height;
        opacity = f.opacity * 0.85;
      } else {
        // Keyframes of `hearme-snow-fall`: fade in by 15 %, fall 146 px with a sideways drift, fade out after 85 %.
        final double p = (((seconds - f.delaySec) / f.durationSec) % 1 + 1) % 1;
        if (p < 0.5) {
          final double k = p / 0.5;
          dy = _lerp(-14, 66, k);
          dx = _lerp(0, f.drift, k);
          scale = _lerp(0.92, 1, k);
        } else {
          final double k = (p - 0.5) / 0.5;
          dy = _lerp(66, 146, k);
          dx = _lerp(f.drift, -0.6 * f.drift, k);
          scale = _lerp(1, 0.95, k);
        }
        opacity = p < 0.15
            ? _lerp(0, f.opacity, p / 0.15)
            : p > 0.85
            ? _lerp(f.opacity, 0, (p - 0.85) / 0.15)
            : f.opacity;
      }
      final double radius = f.size * scale / 2;
      final Offset centre = Offset(f.left * size.width + dx + f.size / 2, dy + f.size / 2);
      glow.color = const Color(0xFF93C5FD).withValues(alpha: 0.52 * opacity);
      canvas.drawCircle(centre, radius + 1.5, glow);
      flakePaint.color = Colors.white.withValues(alpha: math.min(1, 0.95 * opacity));
      canvas.drawCircle(centre, radius, flakePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SnowPainter oldDelegate) => oldDelegate.clock != clock;
}

/// A cap of snow along the top edge of a card (the prototype's `winter-card-snow-edge`).
class SnowEdge extends StatelessWidget {
  const SnowEdge({super.key});

  static const String _svg =
      '<svg viewBox="0 0 400 24" xmlns="http://www.w3.org/2000/svg" preserveAspectRatio="none">'
      '<path d="M0 0 L155 0 C138 0, 126 7, 102 8 C78 9, 64 14, 38 14 C16 14, 6 19, 0 22 Z" '
      'fill="#FFFFFF" fill-opacity="0.94" stroke="#BFDBFE" stroke-opacity="0.5" stroke-width="0.9"/>'
      '<path d="M400 0 L248 0 C266 0, 278 6, 304 8 C328 9, 342 13, 366 13 C384 13, 394 18, 400 21 Z" '
      'fill="#FFFFFF" fill-opacity="0.94" stroke="#BFDBFE" stroke-opacity="0.5" stroke-width="0.9"/></svg>';

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: IgnorePointer(
        child: SizedBox(
          height: 24,
          width: double.infinity,
          child: Stack(
            children: <Widget>[
              Container(
                height: 10,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: <Color>[Color(0xEBFFFFFF), Color(0x73FFFFFF), Color(0x00FFFFFF)],
                    stops: <double>[0, 0.62, 1],
                  ),
                ),
              ),
              SvgPicture.string(_svg, width: double.infinity, height: 24, fit: BoxFit.fill, excludeFromSemantics: true),
            ],
          ),
        ),
      ),
    );
  }
}
