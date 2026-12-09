import 'package:flutter/material.dart';

/// Three dots that pulse in turn (the prototype's `hearme-dot-pulse`, 1.05 s, 180 ms apart).
class LoadingDots extends StatefulWidget {
  const LoadingDots({super.key, this.color = const Color(0xFF0955E2), this.size = 12, this.gap = 10});

  final Color color;
  final double size;
  final double gap;

  @override
  State<LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<LoadingDots> with SingleTickerProviderStateMixin {
  static const int _periodMs = 1050;
  static const List<int> _delaysMs = <int>[0, 180, 360];

  late final AnimationController _beat = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: _periodMs),
  )..repeat();

  @override
  void dispose() {
    _beat.dispose();
    super.dispose();
  }

  /// Opacity and scale for one dot: rise until 40 %, fall until 80 %, rest until the end.
  (double, double) _pulse(double phase) {
    const Curve curve = Curves.fastOutSlowIn; // cubic-bezier(.4, 0, .2, 1)
    if (phase < 0.4) {
      final double k = curve.transform(phase / 0.4);
      return (0.32 + 0.68 * k, 0.86 + 0.28 * k);
    }
    if (phase < 0.8) {
      final double k = curve.transform((phase - 0.4) / 0.4);
      return (1 - 0.68 * k, 1.14 - 0.28 * k);
    }
    return (0.32, 0.86);
  }

  Widget _dot(double opacity, double scale) => Opacity(
    opacity: opacity,
    child: Transform.scale(
      scale: scale,
      child: Container(
        width: widget.size,
        height: widget.size,
        decoration: BoxDecoration(color: widget.color, shape: BoxShape.circle),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final bool still = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: AnimatedBuilder(
        animation: _beat,
        builder: (BuildContext context, Widget? _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (int i = 0; i < 3; i++) ...<Widget>[
              if (i > 0) SizedBox(width: widget.gap),
              if (still)
                _dot(i == 1 ? 1 : 0.45, 1)
              else
                () {
                  final double ms = (_beat.value * _periodMs - _delaysMs[i]) % _periodMs;
                  final (double opacity, double scale) = _pulse(ms / _periodMs);
                  return _dot(opacity, scale);
                }(),
            ],
          ],
        ),
      ),
    );
  }
}
