import 'package:flutter/material.dart';

/// A placeholder block with a light sweep across it, shown while real content loads.
/// Same colours and 1.45 s timing as the prototype's `.hearme-shimmer`. With "reduce motion"
/// on, it is a plain block.
class ShimmerBox extends StatefulWidget {
  const ShimmerBox({super.key, this.width, required this.height, this.radius = 12, this.soft = false});

  final double? width;
  final double height;
  final double radius;

  /// Lighter tone for secondary lines (the prototype's `tone="soft"`).
  final bool soft;

  static const List<Color> _strong = <Color>[
    Color(0xFFDCEBFF),
    Color(0xFFEEF5FF),
    Color(0xFFFAFDFF),
    Color(0xFFEEF5FF),
    Color(0xFFDCEBFF),
  ];
  static const List<Color> _soft = <Color>[
    Color(0xFFE4EFFF),
    Color(0xFFF2F8FF),
    Color(0xFFFFFFFF),
    Color(0xFFF2F8FF),
    Color(0xFFE4EFFF),
  ];

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox> with SingleTickerProviderStateMixin {
  late final AnimationController _sweep = AnimationController(vsync: this, duration: const Duration(milliseconds: 1450))
    ..repeat();

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Color> colors = widget.soft ? ShimmerBox._soft : ShimmerBox._strong;
    final BorderRadius radius = BorderRadius.circular(widget.radius);
    final Widget box = MediaQuery.disableAnimationsOf(context)
        ? Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(color: colors.first, borderRadius: radius),
          )
        : AnimatedBuilder(
            animation: _sweep,
            builder: (BuildContext context, Widget? _) => Container(
              width: widget.width,
              height: widget.height,
              decoration: BoxDecoration(
                borderRadius: radius,
                gradient: LinearGradient(
                  colors: colors,
                  stops: const <double>[0, 0.4, 0.5, 0.6, 1],
                  // One gradient tile is twice the box wide and repeats, like CSS background-size: 200%.
                  begin: Alignment.centerLeft,
                  end: const Alignment(3, 0),
                  tileMode: TileMode.repeated,
                  transform: _Sweep(Curves.easeInOut.transform(_sweep.value)),
                ),
              ),
            ),
          );
    return ExcludeSemantics(child: box);
  }
}

/// Moves the gradient from two widths left to two widths right (CSS background-position 200% → -200%).
class _Sweep extends GradientTransform {
  const _Sweep(this.t);

  final double t;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * (-2 + 4 * t), 0, 0);
}
