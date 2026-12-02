import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Vector art copied from the HearMe prototype: logo, mascot faces and waves.
const String _bubble96 =
    'M48 15C66.8 15 82 29.3 82 47C82 64.7 66.8 79 48 79C42.5 79 37.3 77.8 32.7 75.6C27.2 78.6 20.6 80.2 18.6 78.8'
    'C16.8 77.5 19.6 71.8 21.8 66.8C16.9 61.3 14 54.4 14 47C14 29.3 29.2 15 48 15Z';
const String _bubble72 =
    'M36 9C50.9 9 63 20.4 63 34.5C63 48.6 50.9 60 36 60C31.6 60 27.5 59 23.8 57.3C19.5 59.7 14.3 61 12.7 59.9'
    'C11.2 58.8 13.5 54.2 15.2 50.3C11.3 45.9 9 40.4 9 34.5C9 20.4 21.1 9 36 9Z';

/// Rounded blue square with the smiling speech bubble.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 42, this.background = const Color(0xFF3556B8)});

  final double size;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.06),
      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(size * 0.3)),
      child: SvgPicture.string(
        '<svg viewBox="0 0 96 96" xmlns="http://www.w3.org/2000/svg"><path d="$_bubble96" fill="#FFFFFF"/>'
        '<circle cx="37.5" cy="43.5" r="5.3" fill="#0C1E4D"/><circle cx="58.5" cy="43.5" r="5.3" fill="#0C1E4D"/>'
        '<path d="M38.5 55.5C41.8 60.5 54.2 60.5 57.5 55.5" fill="none" stroke="#0C1E4D" stroke-width="4.4" stroke-linecap="round"/></svg>',
        excludeFromSemantics: true,
      ),
    );
  }
}

enum Mascot { happy, concerned }

class MascotFace extends StatelessWidget {
  const MascotFace({super.key, required this.mood, required this.halo, this.size = 64});

  final Mascot mood;
  final Color halo;
  final double size;

  String get _face => switch (mood) {
    Mascot.happy =>
      '<circle cx="28" cy="32" r="4" fill="#0C1E4D"/><circle cx="44" cy="32" r="4" fill="#0C1E4D"/>'
          '<path d="M28.5 42C31.5 46.5 40.5 46.5 43.5 42" fill="none" stroke="#0C1E4D" stroke-width="3.2" stroke-linecap="round"/>',
    Mascot.concerned =>
      '<path d="M22.5 25.5C25.2 24.8 28 23.8 30.2 22.8M49.5 25.5C46.8 24.8 44 23.8 41.8 22.8" fill="none" stroke="#0C1E4D" stroke-width="2.3" stroke-linecap="round"/>'
          '<circle cx="28" cy="33.5" r="4" fill="#0C1E4D"/><circle cx="44" cy="33.5" r="4" fill="#0C1E4D"/>'
          '<path d="M30.5 45H41.5" fill="none" stroke="#0C1E4D" stroke-width="3.2" stroke-linecap="round"/>',
  };

  @override
  Widget build(BuildContext context) {
    final String hex = '#${(halo.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    return SvgPicture.string(
      '<svg viewBox="0 0 72 72" xmlns="http://www.w3.org/2000/svg"><circle cx="36" cy="36" r="34" fill="$hex" fill-opacity="0.16"/>'
      '<path d="$_bubble72" fill="#FFFFFF"/>$_face</svg>',
      width: size,
      height: size,
      excludeFromSemantics: true,
    );
  }
}

/// Gradient wave at the top of the login screen.
class LoginTopWave extends StatelessWidget {
  const LoginTopWave({super.key});

  @override
  Widget build(BuildContext context) {
    return SvgPicture.string(
      '<svg viewBox="0 0 430 148" xmlns="http://www.w3.org/2000/svg" preserveAspectRatio="none">'
      '<defs><linearGradient id="g" x1="0" y1="0" x2="430" y2="130" gradientUnits="userSpaceOnUse">'
      '<stop offset="0" stop-color="#315FC7"/><stop offset="0.55" stop-color="#5B87FF"/><stop offset="1" stop-color="#8B6EFF"/></linearGradient></defs>'
      '<path d="M0 0H430V68C392 94 342 108 294 94C244 79 208 118 152 132C96 146 44 106 0 112V0Z" fill="url(#g)"/>'
      '<path d="M0 0H340C295 42 238 66 184 52C128 38 72 78 0 66V0Z" fill="#FFFFFF" fill-opacity="0.16"/></svg>',
      width: double.infinity,
      height: 112,
      fit: BoxFit.fill,
      excludeFromSemantics: true,
    );
  }
}

/// Soft blob in the bottom-left corner of the login screen.
class LoginBottomBlob extends StatelessWidget {
  const LoginBottomBlob({super.key});

  @override
  Widget build(BuildContext context) {
    return SvgPicture.string(
      '<svg viewBox="0 0 140 160" xmlns="http://www.w3.org/2000/svg">'
      '<defs><linearGradient id="b" x1="0" y1="20" x2="130" y2="160" gradientUnits="userSpaceOnUse">'
      '<stop offset="0" stop-color="#7CA3FF"/><stop offset="1" stop-color="#5B87FF"/></linearGradient></defs>'
      '<path d="M0 24C34 42 48 82 78 106C108 130 128 142 136 160H0V24Z" fill="url(#b)" opacity="0.35"/></svg>',
      width: 112,
      height: 128,
      excludeFromSemantics: true,
    );
  }
}

/// Two-layer wave that closes the home header (430x42 design box, stretched to any width).
class HeaderWave extends StatelessWidget {
  const HeaderWave({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: double.infinity,
    height: 30,
    child: CustomPaint(painter: _HeaderWavePainter()),
  );
}

class _HeaderWavePainter extends CustomPainter {
  const _HeaderWavePainter();

  Path _back() => Path()
    ..moveTo(0, 24)
    ..cubicTo(62, 18, 106, 28, 148, 16)
    ..cubicTo(188, 4, 228, 22, 278, 13)
    ..cubicTo(330, 4, 382, 20, 430, 8)
    ..lineTo(430, 42)
    ..lineTo(0, 42)
    ..close();

  Path _front() => Path()
    ..moveTo(0, 30)
    ..cubicTo(62, 24, 106, 34, 148, 22)
    ..cubicTo(188, 10, 228, 28, 278, 19)
    ..cubicTo(330, 10, 382, 26, 430, 14)
    ..lineTo(430, 42)
    ..lineTo(0, 42)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 430, size.height / 42);
    canvas.drawPath(_back(), Paint()..color = const Color(0xFFD5E2FF));
    canvas.drawPath(_front(), Paint()..color = const Color(0xFFFAF9F6));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
