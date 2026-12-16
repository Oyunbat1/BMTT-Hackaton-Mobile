import 'package:flutter/material.dart';
import '../service/sos_prefs.dart';
import '../theme/app_theme.dart';

/// Press and hold for [seconds] to trigger. Releasing early cancels. With 0 seconds one tap triggers.
class EmergencyButton extends StatefulWidget {
  const EmergencyButton({super.key, required this.onTriggered, required this.onShortPress, this.seconds = 5});

  final VoidCallback onTriggered;
  final VoidCallback onShortPress;
  final int seconds;

  @override
  State<EmergencyButton> createState() => _EmergencyButtonState();
}

class _EmergencyButtonState extends State<EmergencyButton> with SingleTickerProviderStateMixin {
  late final AnimationController _hold =
      AnimationController(
          vsync: this,
          duration: Duration(seconds: widget.seconds),
        )
        ..addStatusListener((AnimationStatus status) {
          if (status == AnimationStatus.completed) {
            SosPrefs.buzz(600); // long buzz: alert going out
            _hold.reset();
            widget.onTriggered();
          }
        })
        ..addListener(_tick);

  int _lastSecond = 0;

  /// One firm tap per second held, so the child feels the countdown without looking at the screen.
  void _tick() {
    if (!_hold.isAnimating) return;
    final int second = (_hold.value * widget.seconds).floor();
    if (second > _lastSecond) SosPrefs.buzz(90);
    _lastSecond = second;
  }

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  void _release() {
    if (!_hold.isAnimating) return;
    final bool short = _hold.value * widget.seconds < 0.5;
    _hold.reset();
    if (short) widget.onShortPress();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Яаралтай тусламж',
      hint: 'Давхар товшвол яаралтай залгах дугаарууд харагдана. Дарж барих шаардлагагүй',
      onTap: widget.onTriggered,
      excludeSemantics: true,
      child: Listener(
        onPointerDown: (_) {
          if (widget.seconds == 0) {
            SosPrefs.buzz(600);
            widget.onTriggered();
            return;
          }
          SosPrefs.buzz(40); // touch registered
          _lastSecond = 0;
          _hold.forward(from: 0);
        },
        onPointerUp: (_) => _release(),
        onPointerCancel: (_) => _hold.reset(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            AnimatedBuilder(
              animation: _hold,
              builder: (BuildContext context, _) {
                final int left = (widget.seconds * (1 - _hold.value)).ceil();
                return Container(
                  width: 78,
                  height: 78,
                  padding: const EdgeInsets.all(5),
                  decoration: const BoxDecoration(color: AppColors.sosSurface, shape: BoxShape.circle),
                  // Stays the alarm red in dark mode.
                  child: DarkMode.photo(
                    Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        Container(
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(color: AppColors.sos, shape: BoxShape.circle),
                          child: _hold.isAnimating
                              ? Text(
                                  '$left',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 26,
                                    fontWeight: FontWeight.w900,
                                  ),
                                )
                              : const Icon(Icons.gpp_maybe_outlined, color: Colors.white, size: 34),
                        ),
                        if (_hold.isAnimating)
                          CircularProgressIndicator(value: _hold.value, color: AppColors.sosText, strokeWidth: 4),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 3),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6),
              child: FittedBox(
                child: Text(
                  'Яаралтай тусламж',
                  style: TextStyle(color: AppColors.sosText, fontSize: 12, fontWeight: FontWeight.w800),
                ),
              ),
            ),
            Text(
              widget.seconds == 0 ? 'Нэг товш' : '${widget.seconds} секунд дар',
              style: const TextStyle(color: AppColors.textMuted, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
