import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_theme.dart';
import 'login_widgets.dart';

/// Asked once after a typed sign-in: turn on Face ID / fingerprint for next time.
/// Pops true for "turn on", false for "not now".
class BiometricOfferSheet extends StatelessWidget {
  const BiometricOfferSheet({super.key, required this.label});

  /// 'Face ID' or 'Хурууны хээ'.
  final String label;

  bool get _face => label == 'Face ID';

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(height: 28),
              ScanBadge(icon: _face ? Icons.face_rounded : Icons.fingerprint_rounded),
              const SizedBox(height: 22),
              Text(
                '$label-аар нэвтрэх',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              Text(
                'Дараагийн удаа и-мэйл, нууц үг бичилгүй ${_face ? 'нүүрээ харуулаад' : 'хуруугаа хүргээд'} шууд нэвтэрнэ.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 14.5, height: 1.45),
              ),
              const SizedBox(height: 22),
              const _Point(Icons.lock_outline_rounded, 'Нууц үг тань зөвхөн энэ утасны нууц санд хадгалагдана'),
              const _Point(Icons.tune_rounded, 'Тохиргоо хэсгээс хүссэн үедээ унтрааж болно'),
              const SizedBox(height: 26),
              GradientButton(label: '$label асаах', onPressed: () => Get.back<bool>(result: true)),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: TextButton(
                  onPressed: () => Get.back<bool>(result: false),
                  style: TextButton.styleFrom(foregroundColor: AppColors.textMuted, shape: const StadiumBorder()),
                  child: const Text('Одоо биш', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Soft blue tile with Face ID-style corner brackets around the icon.
class ScanBadge extends StatelessWidget {
  const ScanBadge({super.key, required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 104,
      height: 104,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[Color(0xFFE6EEFF), AppColors.helpSurface],
        ),
        borderRadius: BorderRadius.circular(32),
      ),
      child: CustomPaint(
        painter: _CornersPainter(),
        child: Icon(icon, size: 48, color: AppColors.primary),
      ),
    );
  }
}

class _CornersPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint p = Paint()
      ..color = AppColors.primaryLight
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const double inset = 22, arm = 14, r = 8;
    final double l = inset, t = inset, rgt = size.width - inset, b = size.height - inset;
    final List<Path> corners = <Path>[
      Path()
        ..moveTo(l, t + arm)
        ..lineTo(l, t + r)
        ..quadraticBezierTo(l, t, l + r, t)
        ..lineTo(l + arm, t),
      Path()
        ..moveTo(rgt - arm, t)
        ..lineTo(rgt - r, t)
        ..quadraticBezierTo(rgt, t, rgt, t + r)
        ..lineTo(rgt, t + arm),
      Path()
        ..moveTo(rgt, b - arm)
        ..lineTo(rgt, b - r)
        ..quadraticBezierTo(rgt, b, rgt - r, b)
        ..lineTo(rgt - arm, b),
      Path()
        ..moveTo(l + arm, b)
        ..lineTo(l + r, b)
        ..quadraticBezierTo(l, b, l, b - r)
        ..lineTo(l, b - arm),
    ];
    for (final Path c in corners) {
      canvas.drawPath(c, p);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Point extends StatelessWidget {
  const _Point(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(color: const Color(0xFFF1F4FA), borderRadius: BorderRadius.circular(11)),
            child: Icon(icon, size: 18, color: AppColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: const TextStyle(fontSize: 13.5, height: 1.35, color: AppColors.text)),
          ),
        ],
      ),
    );
  }
}
