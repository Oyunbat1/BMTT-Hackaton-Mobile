import 'package:flutter/material.dart';

/// First screen, from the HeyBro! prototype: sky gradient, logo and name, three pulsing dots and
/// three characters peeking in from the edges. It follows the native launch screen (#DCF0FF + logo).
class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  static const Color _ink = Color(0xFF0B1736);
  static const List<String> _images = <String>['logo', 'splash_char_blue', 'splash_char_purple', 'splash_char_yellow'];

  /// Art of the next screens, loaded while the splash shows so they don't appear blank at first.
  static const List<String> _next = <String>['onboarding_1', 'onboarding_2', 'onboarding_3', 'login_characters'];
  bool _ready = false;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    Future<void> load(String n) => precacheImage(AssetImage('assets/images/$n.png'), context);
    // Decode the splash art first, so the screen appears whole instead of filling in piece by piece.
    Future.wait(_images.map(load)).then((_) {
      if (mounted) setState(() => _ready = true);
      if (mounted) _next.forEach(load);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) return const ColoredBox(color: Color(0xFFDCF0FF)); // same as the native launch screen
    final double h = MediaQuery.sizeOf(context).height;
    final double charH = (h * 0.21).clamp(108, 200).toDouble();
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Color(0xFFBCE6FF), Color(0xFFDCF0FF), Color(0xFFF5FAFF), Colors.white],
            stops: <double>[0, 0.28, 0.54, 0.74],
          ),
        ),
        child: Stack(
          children: <Widget>[
            Positioned(left: 0, bottom: h * 0.13, child: _char('splash_char_blue', charH, fadeBottom: true)),
            Positioned(right: 0, bottom: h * 0.09, child: _char('splash_char_purple', charH, fadeBottom: true)),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Center(child: _char('splash_char_yellow', (h * 0.145).clamp(72, 138).toDouble())),
            ),
            Align(
              alignment: const Alignment(0, -0.22),
              child: Semantics(
                label: 'HeyBro! ачаалж байна',
                liveRegion: true,
                child: ExcludeSemantics(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: const <BoxShadow>[
                                BoxShadow(color: Color(0x330955E2), blurRadius: 20, offset: Offset(0, 8)),
                              ],
                            ),
                            child: Image.asset('assets/images/logo.png', width: 56, height: 56),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'HeyBro!',
                            style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, letterSpacing: -1, color: _ink),
                          ),
                        ],
                      ),
                      const SizedBox(height: 36),
                      const _Dots(),
                      const SizedBox(height: 14),
                      const Text(
                        'Ачаалж байна…',
                        style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: Color(0xFF132248)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// [fadeBottom]: the art is cut off mid-glow at the bottom, so fade that edge out instead of
  /// leaving a hard line.
  static Widget _char(String name, double height, {bool fadeBottom = false}) {
    final Widget image = Image.asset('assets/images/$name.png', height: height, excludeFromSemantics: true);
    if (!fadeBottom) return image;
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (Rect r) => const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[Colors.white, Colors.white, Colors.transparent],
        stops: <double>[0, 0.82, 1],
      ).createShader(r),
      child: image,
    );
  }
}

/// Three dots pulsing in turn (still when the phone asks for less motion).
class _Dots extends StatefulWidget {
  const _Dots();

  @override
  State<_Dots> createState() => _DotsState();
}

class _DotsState extends State<_Dots> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1050));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.of(context).disableAnimations ? _c.stop() : _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (BuildContext context, Widget? _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: List<Widget>.generate(3, (int i) {
          // Each dot peaks 0.17 of a cycle after the previous one (180 ms of 1050 ms).
          final double t = _c.isAnimating ? (_c.value - i * 0.17) % 1 : (i == 1 ? 0.4 : 0);
          final double k = t < 0.4 ? t / 0.4 : (t < 0.8 ? (0.8 - t) / 0.4 : 0);
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 5),
            width: 12,
            height: 12,
            transform: Matrix4.diagonal3Values(0.86 + 0.28 * k, 0.86 + 0.28 * k, 1),
            transformAlignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xFF0955E2).withValues(alpha: 0.32 + 0.68 * k),
              shape: BoxShape.circle,
            ),
          );
        }),
      ),
    );
  }
}
