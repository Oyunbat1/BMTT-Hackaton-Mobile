import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/model/opportunities.dart';
import '../../../app/widget/home_card.dart';
import '../suite/opportunities_pages.dart';
import 'opportunity_widgets.dart';

/// A 1–3 minute exercise with a timer: the current step lights up as time passes. The timer only lives
/// on this screen.
class ExerciseView extends StatefulWidget {
  const ExerciseView({super.key, required this.exercise});

  final Exercise exercise;

  @override
  State<ExerciseView> createState() => _ExerciseViewState();
}

class _ExerciseViewState extends State<ExerciseView> {
  Timer? _timer;
  int _elapsed = 0;

  Exercise get _e => widget.exercise;
  bool get _running => _timer != null;
  bool get _done => _elapsed >= _e.seconds;

  int get _stepIndex {
    int i = 0;
    for (int s = 0; s < _e.steps.length; s++) {
      if (_e.steps[s].atSeconds <= _elapsed) i = s;
    }
    return i;
  }

  void _toggle() {
    if (_running) {
      _stop();
      return;
    }
    if (_done) _elapsed = 0;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _elapsed++);
      if (_done) _stop();
    });
    setState(() {});
  }

  void _stop() {
    _timer?.cancel();
    setState(() => _timer = null);
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _timer = null;
      _elapsed = 0;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _clock(int s) => '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final int left = (_e.seconds - _elapsed).clamp(0, _e.seconds);
    final int current = _stepIndex;
    final bool started = _elapsed > 0;
    return Scaffold(
      body: HomeBackdrop(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: <Widget>[
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  tooltip: 'Буцах',
                  onPressed: OpportunitiesPages.close,
                  icon: const Icon(Icons.arrow_back_rounded),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: oppLine),
                    fixedSize: const Size(44, 44),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                _e.categoryLabel,
                style: const TextStyle(color: oppBlue, fontSize: 12.5, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Semantics(
                header: true,
                child: Text(
                  _e.title,
                  style: const TextStyle(
                    color: homeTitleColor,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    height: 1.25,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(_e.summary, style: const TextStyle(color: homeBodyColor, fontSize: 14, height: 1.45)),
              const SizedBox(height: 22),
              Center(
                child: SizedBox(
                  width: 168,
                  height: 168,
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(end: _elapsed / _e.seconds),
                        duration: const Duration(milliseconds: 900),
                        builder: (BuildContext context, double v, Widget? _) => CircularProgressIndicator(
                          value: v,
                          strokeWidth: 10,
                          strokeCap: StrokeCap.round,
                          color: oppBlue,
                          backgroundColor: Colors.white,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(22),
                        child: Semantics(
                          liveRegion: _done,
                          label: _done ? 'Дасгал дууслаа' : 'Үлдсэн хугацаа ${_clock(left)}',
                          excludeSemantics: true,
                          // Shrinks rather than overflows with large system text.
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  _done ? 'Дууслаа' : _clock(left),
                                  style: const TextStyle(
                                    color: oppInk,
                                    fontSize: 34,
                                    fontWeight: FontWeight.w800,
                                    fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
                                  ),
                                ),
                                Text(_e.durationLabel, style: const TextStyle(color: oppMuted, fontSize: 12.5)),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              for (int i = 0; i < _e.steps.length; i++)
                _StepTile(
                  step: _e.steps[i],
                  active: started && !_done && i == current,
                  past: _done || (started && i < current),
                ),
              if (_done)
                const Padding(
                  padding: EdgeInsets.only(top: 6, bottom: 4),
                  child: Text(
                    'Сайн байна. Одоо биеэ, амьсгалаа ямар байгааг түр анзаараарай.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: oppInk, fontSize: 14, fontWeight: FontWeight.w700, height: 1.45),
                  ),
                ),
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  if (started) ...<Widget>[
                    TextButton(
                      onPressed: _reset,
                      style: TextButton.styleFrom(
                        foregroundColor: homeBodyColor,
                        minimumSize: const Size(88, 52),
                        backgroundColor: Colors.white.withValues(alpha: 0.75),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      ),
                      child: const Text('Дахин', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _toggle,
                      icon: Icon(_running ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 20),
                      label: Text(
                        _running
                            ? 'Түр зогсоох'
                            : _done
                            ? 'Дахин хийх'
                            : started
                            ? 'Үргэлжлүүлэх'
                            : 'Эхлэх',
                      ),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        backgroundColor: oppBlue,
                        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({required this.step, required this.active, required this.past});

  final ExerciseStep step;
  final bool active;
  final bool past;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: active ? const Color(0xFFEAF1FF) : Colors.white.withValues(alpha: past ? 0.55 : 0.85),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: active ? oppBlue : Colors.white, width: active ? 2 : 1),
      ),
      child: Semantics(
        liveRegion: active,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(
              past ? Icons.check_circle_rounded : (active ? Icons.radio_button_checked : Icons.radio_button_unchecked),
              size: 20,
              color: past || active ? oppBlue : const Color(0xFFB4C2DB),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    step.title,
                    style: const TextStyle(color: oppInk, fontSize: 14.5, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    step.instruction,
                    style: const TextStyle(color: Color(0xFF425884), fontSize: 13.5, height: 1.45),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
