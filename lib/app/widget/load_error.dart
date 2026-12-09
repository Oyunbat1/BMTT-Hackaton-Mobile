import 'package:flutter/material.dart';

/// "Мэдээлэл ачаалж чадсангүй" with a retry button (the prototype's error box). [compact] is a
/// one-line banner for small areas; the full version is a centred card.
class LoadError extends StatelessWidget {
  const LoadError({super.key, required this.onRetry, this.compact = false, this.message});

  final VoidCallback onRetry;
  final bool compact;

  /// Optional detail under the title, e.g. the server's error text.
  final String? message;

  static const Color _red = Color(0xFFD92D20);
  static const Color _blue = Color(0xFF0955E2);

  Widget _retry({required bool small}) => FilledButton.icon(
    onPressed: onRetry,
    icon: Icon(Icons.refresh_rounded, size: small ? 14 : 16),
    label: const Text('Дахин оролдох'),
    style: FilledButton.styleFrom(
      backgroundColor: _blue,
      foregroundColor: Colors.white,
      minimumSize: Size(0, small ? 40 : 44),
      padding: EdgeInsets.symmetric(horizontal: small ? 14 : 20),
      textStyle: TextStyle(fontSize: small ? 12.5 : 13.5, fontWeight: FontWeight.w800),
      shape: const StadiumBorder(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final String? detail = message?.trim();
    if (compact) {
      return Semantics(
        liveRegion: true,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF5F4),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: const Color(0xFFFECDCA)),
          ),
          child: Row(
            children: <Widget>[
              const Icon(Icons.error_outline_rounded, color: _red, size: 18),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Мэдээлэл ачаалж чадсангүй',
                  style: TextStyle(color: Color(0xFF912018), fontSize: 13.5, fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 10),
              _retry(small: true),
            ],
          ),
        ),
      );
    }
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: const Color(0xFFDCE8FA)),
          boxShadow: const <BoxShadow>[BoxShadow(color: Color(0x0D101B40), blurRadius: 26, offset: Offset(0, 10))],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 40,
              height: 40,
              decoration: const BoxDecoration(color: Color(0xFFFFE4E2), shape: BoxShape.circle),
              child: const Icon(Icons.error_outline_rounded, color: _red, size: 20),
            ),
            const SizedBox(height: 12),
            const Text(
              'Мэдээлэл ачаалж чадсангүй',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF101B40), fontSize: 14.5, fontWeight: FontWeight.w800),
            ),
            if (detail != null && detail.isNotEmpty) ...<Widget>[
              const SizedBox(height: 4),
              Text(
                detail,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF4D5E82), fontSize: 13, height: 1.35),
              ),
            ],
            const SizedBox(height: 12),
            _retry(small: false),
          ],
        ),
      ),
    );
  }
}
