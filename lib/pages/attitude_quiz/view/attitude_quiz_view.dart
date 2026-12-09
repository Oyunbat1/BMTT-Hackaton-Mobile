import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/model/opportunities.dart';
import '../../../app/widget/app_feedback.dart';
import '../../../app/widget/home_card.dart';
import '../logic/attitude_quiz_logic.dart';
import '../logic/quiz_result.dart';
import '../suite/attitude_quiz_pages.dart';

const Color _ink = Color(0xFF0B1736);
const Color _blue = Color(0xFF2563EB);
const Color _line = Color(0xFFDCE7F9);
const Color _muted = Color(0xFF4B5F88);
const Color _darkButton = Color(0xFF071430);

/// Ten scenarios with a progress bar, then which approaches were picked most, as in the prototype.
class AttitudeQuizView extends GetView<AttitudeQuizLogic> {
  const AttitudeQuizView({super.key});

  void _back() {
    if (!controller.back()) AttitudeQuizPages.close();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: HomeBackdrop(
        child: SafeArea(
          child: AppFeedback.frame(
            Obx(() {
              final QuizSet? set = controller.state.set.value;
              final bool done = controller.state.finished.value;
              final int index = controller.state.index.value;
              final int total = controller.total;
              // Read here so Obx rebuilds when an answer is picked.
              final String? selected = controller.selected;
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      IconButton(
                        tooltip: done
                            ? 'Сүүлийн асуулт руу буцах'
                            : index == 0
                            ? 'Боломж руу буцах'
                            : 'Өмнөх асуулт',
                        onPressed: _back,
                        icon: const Icon(Icons.arrow_back_rounded),
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: _line),
                          fixedSize: const Size(44, 44),
                        ),
                      ),
                      const Expanded(
                        child: Text(
                          'Quiz асуулт',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: _blue, fontSize: 13.5, fontWeight: FontWeight.w800),
                        ),
                      ),
                      SizedBox(
                        width: 44,
                        child: Text(
                          '${done ? total : index + 1}/$total',
                          textAlign: TextAlign.right,
                          style: const TextStyle(color: _muted, fontSize: 12.5, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ExcludeSemantics(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(end: done ? 1 : (index + 1) / total),
                        duration: const Duration(milliseconds: 200),
                        builder: (BuildContext context, double v, Widget? _) =>
                            LinearProgressIndicator(value: v, minHeight: 6, color: _blue, backgroundColor: _line),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  if (set == null)
                    const Padding(
                      padding: EdgeInsets.only(top: 60),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 160),
                      transitionBuilder: (Widget child, Animation<double> a) => FadeTransition(
                        opacity: a,
                        child: SlideTransition(
                          position: Tween<Offset>(begin: const Offset(0, 0.02), end: Offset.zero).animate(a),
                          child: child,
                        ),
                      ),
                      child: done
                          ? _Result(key: const ValueKey<String>('result'), controller: controller, set: set)
                          : _Question(
                              key: ValueKey<int>(index),
                              controller: controller,
                              question: set.questions[index],
                              selected: selected,
                              last: index == total - 1,
                            ),
                    ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _Question extends StatelessWidget {
  const _Question({
    super.key,
    required this.controller,
    required this.question,
    required this.selected,
    required this.last,
  });

  final AttitudeQuizLogic controller;
  final QuizQuestion question;
  final String? selected;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          '${question.number}-р нөхцөл',
          style: const TextStyle(color: _blue, fontSize: 12.5, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Semantics(
          header: true,
          child: Text(
            question.scenario,
            style: const TextStyle(color: _ink, fontSize: 19, fontWeight: FontWeight.w800, height: 1.35),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          controller.isTeacher ? 'Танд хамгийн ойр сонголтыг дарна уу.' : 'Чамд хамгийн ойр сонголтыг дарна уу.',
          style: const TextStyle(color: homeBodyColor, fontSize: 13.5),
        ),
        const SizedBox(height: 16),
        for (final QuizOption o in question.options)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _OptionTile(option: o, selected: selected == o.letter, onTap: () => controller.choose(o.letter)),
          ),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: selected != null ? controller.next : null,
          icon: Icon(last ? Icons.check_rounded : Icons.arrow_forward_rounded, size: 18),
          iconAlignment: IconAlignment.end,
          label: Text(last ? 'Үр дүн харах' : 'Дараах'),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            backgroundColor: _blue,
            disabledBackgroundColor: _blue.withValues(alpha: 0.35),
            disabledForegroundColor: Colors.white,
            textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          ),
        ),
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.option, required this.selected, required this.onTap});

  final QuizOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      label: '${option.letter}. ${option.text}',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: selected ? const Color(0xFFEAF1FF) : Colors.white.withValues(alpha: 0.8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: selected ? _blue : Colors.white, width: selected ? 2 : 1),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: selected ? _blue : const Color(0xFFEFF4FD)),
                  child: Text(
                    option.letter,
                    style: TextStyle(color: selected ? Colors.white : _blue, fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      option.text,
                      style: TextStyle(
                        color: _ink,
                        fontSize: 14.5,
                        height: 1.4,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({super.key, required this.controller, required this.set});

  final AttitudeQuizLogic controller;
  final QuizSet set;

  @override
  Widget build(BuildContext context) {
    final bool teacher = controller.isTeacher;
    final QuizResult r = controller.result!;
    final int total = set.questions.length;
    final QuizExample? example = r.example;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          liveRegion: true,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: const Color(0xFFE2ECFA)),
              boxShadow: const <BoxShadow>[BoxShadow(color: Color(0x0F0E2A66), blurRadius: 28, offset: Offset(0, 10))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  teacher ? 'Таны сонгосон хандлага' : 'Чиний сонгосон хандлага',
                  style: const TextStyle(color: _ink, fontSize: 22, fontWeight: FontWeight.w800, height: 1.25),
                ),
                const SizedBox(height: 8),
                Text(
                  r.summary(set, teacher: teacher),
                  style: const TextStyle(color: Color(0xFF425884), fontSize: 14, height: 1.55),
                ),
                const SizedBox(height: 16),
                for (final String tag in r.topTags) ...<Widget>[
                  _Box(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                set.meta[tag]!.title,
                                style: const TextStyle(color: _ink, fontSize: 15, fontWeight: FontWeight.w800),
                              ),
                            ),
                            Text(
                              '${r.counts[tag]}/$total',
                              style: const TextStyle(color: _blue, fontSize: 12.5, fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          set.meta[tag]!.description,
                          style: const TextStyle(color: Color(0xFF475D82), fontSize: 13, height: 1.4),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                if (example != null) ...<Widget>[
                  _Box(
                    tint: const Color(0xFFEEF4FF),
                    border: const Color(0xFFC7DAFF),
                    title: 'Сонгосон жишээ (${example.questionNumber}-р нөхцөл)',
                    child: Text(
                      '«${example.scenario}» нөхцөлд ${teacher ? 'Та' : 'чи'} «${example.optionText}» гэж сонгосон байна.',
                      style: const TextStyle(color: Color(0xFF101B40), fontSize: 13, height: 1.5),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                if (teacher) ...<Widget>[
                  _Box(
                    tint: const Color(0xFFF8FAFF),
                    title: 'Өөр өнцгөөс бодох асуулт',
                    child: Text(
                      r.teacherReflection(set),
                      style: const TextStyle(color: Color(0xFF101B40), fontSize: 13, height: 1.5),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 6),
                const Text(
                  'Нийт сонголтын хуваарилалт',
                  style: TextStyle(color: _muted, fontSize: 13, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 10),
                for (final String tag in set.tags) _Bar(meta: set.meta[tag]!, count: r.counts[tag] ?? 0, total: total),
                const SizedBox(height: 8),
                Text(
                  teacher
                      ? 'Энэ нь зөвхөн эдгээр нөхцөлд сонгосон үйлдлийн хураангуй бөгөөд сэтгэлзүйн онош, зан төлөвийн шошго эсвэл багшийн гүйцэтгэлийн үнэлгээ биш. Хариулт, үр дүн нь зөвхөн энэ дэлгэцэд харагдаж, удирдлагад дамжуулагдахгүй.'
                      : 'Энэ нь онош, сэтгэлзүйн эрсдэлийн үнэлгээ эсвэл зан төлөвийн байнгын ангилал биш бөгөөд зөвхөн эдгээр нөхцөлд ямар хандлага илүү ойр байсныг анзаарахад зориулагдсан.',
                  style: const TextStyle(color: Color(0xFF6B7A99), fontSize: 12, height: 1.5),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: AttitudeQuizPages.close,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
            backgroundColor: _darkButton,
            textStyle: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          child: const Text('Боломж руу буцах'),
        ),
        const SizedBox(height: 6),
        TextButton.icon(
          onPressed: controller.restart,
          icon: const Icon(Icons.refresh_rounded, size: 16),
          label: const Text('Дахин бөглөх'),
          style: TextButton.styleFrom(
            foregroundColor: _muted,
            minimumSize: const Size.fromHeight(44),
            textStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _Box extends StatelessWidget {
  const _Box({required this.child, this.title, this.tint = const Color(0xFFF5F8FF), this.border = _line});

  final Widget child;
  final String? title;
  final Color tint;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (title != null) ...<Widget>[
            Text(
              title!,
              style: const TextStyle(color: _blue, fontSize: 13, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
          ],
          child,
        ],
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.meta, required this.count, required this.total});

  final QuizTag meta;
  final int count;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '${meta.title}: $count/$total',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    meta.title,
                    style: const TextStyle(color: _ink, fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  '$count/$total',
                  style: const TextStyle(color: _muted, fontSize: 12.5, fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 5),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: count / total),
                duration: const Duration(milliseconds: 500),
                curve: Curves.easeOutCubic,
                builder: (BuildContext context, double v, Widget? _) => LinearProgressIndicator(
                  value: v,
                  minHeight: 8,
                  color: Color(meta.barColor),
                  backgroundColor: const Color(0xFFE8EEF9),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
