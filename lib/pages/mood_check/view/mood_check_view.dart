import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/widget/app_feedback.dart';
import '../../../app/widget/home_card.dart';
import '../../../app/model/support_content.dart';
import '../../../app/service/support_guide.dart';
import '../logic/mood_check_logic.dart';
import '../state/mood_check_state.dart';
import '../suite/mood_check_pages.dart';

const Color _ink = Color(0xFF0B1736);
const Color _blue = Color(0xFF2563EB);
const Color _line = Color(0xFFDCE7F9);
const Color _darkButton = Color(0xFF071430);

/// Three short questions with a progress bar, then a summary. Each step slides in like the prototype.
class MoodCheckView extends GetView<MoodCheckLogic> {
  const MoodCheckView({super.key});

  void _back() {
    if (!controller.back()) MoodCheckPages.close();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: HomeBackdrop(
        child: SafeArea(
          child: AppFeedback.frame(
            Obx(() {
              final int step = controller.state.step.value;
              final bool summary = step > 3;
              // Read here so Obx rebuilds when an answer is picked.
              final String? selected = controller.selected;
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      IconButton(
                        tooltip: step == 1 ? 'Нүүр рүү буцах' : 'Өмнөх асуулт',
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
                          'Сэтгэл санаагаа таних',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: _blue, fontSize: 13.5, fontWeight: FontWeight.w800),
                        ),
                      ),
                      SizedBox(
                        width: 44,
                        child: Text(
                          '${summary ? 3 : step}/3',
                          textAlign: TextAlign.right,
                          style: const TextStyle(color: Color(0xFF4B5F88), fontSize: 12.5, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ExcludeSemantics(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(end: summary ? 1 : step / 3),
                        duration: const Duration(milliseconds: 200),
                        builder: (BuildContext context, double v, Widget? _) =>
                            LinearProgressIndicator(value: v, minHeight: 6, color: _blue, backgroundColor: _line),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 160),
                    transitionBuilder: (Widget child, Animation<double> a) => FadeTransition(
                      opacity: a,
                      child: SlideTransition(
                        position: Tween<Offset>(begin: const Offset(0, 0.02), end: Offset.zero).animate(a),
                        child: child,
                      ),
                    ),
                    child: summary
                        ? _Summary(key: const ValueKey<String>('summary'), controller: controller)
                        : _Question(key: ValueKey<int>(step), controller: controller, selected: selected),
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
  const _Question({super.key, required this.controller, required this.selected});

  final MoodCheckLogic controller;
  final String? selected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            controller.question,
            style: const TextStyle(color: _ink, fontSize: 21, fontWeight: FontWeight.w800, height: 1.3),
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Өөрт хамгийн ойр санагдсан нэг сонголтыг дарна уу.',
          style: TextStyle(color: homeBodyColor, fontSize: 13.5),
        ),
        const SizedBox(height: 16),
        for (final MoodOption o in controller.options)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _OptionTile(label: o.label, selected: selected == o.id, onTap: () => controller.choose(o.id)),
          ),
        const SizedBox(height: 8),
        Row(
          children: <Widget>[
            TextButton(
              onPressed: MoodCheckPages.close,
              style: TextButton.styleFrom(
                foregroundColor: homeBodyColor,
                minimumSize: const Size(88, 52),
                backgroundColor: Colors.white.withValues(alpha: 0.7),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              ),
              child: const Text('Хаах', style: TextStyle(fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: selected != null ? controller.next : null,
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                iconAlignment: IconAlignment.end,
                label: const Text('Дараах'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  backgroundColor: _blue,
                  disabledBackgroundColor: _blue.withValues(alpha: 0.35),
                  disabledForegroundColor: Colors.white,
                  textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: selected ? const Color(0xFFEAF1FF) : Colors.white.withValues(alpha: 0.75),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: selected ? _blue : Colors.white, width: selected ? 2 : 1),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: _ink,
                      fontSize: 15,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    ),
                  ),
                ),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 22,
                  height: 22,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: selected ? _blue : Colors.transparent,
                    border: Border.all(color: selected ? _blue : const Color(0xFFCBD5E1), width: 2),
                  ),
                  child: selected ? const Icon(Icons.check_rounded, size: 14, color: Colors.white) : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({super.key, required this.controller});

  final MoodCheckLogic controller;

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    child: Row(
      children: <Widget>[
        Text(
          label,
          style: const TextStyle(color: Color(0xFF5A6B8C), fontSize: 12.5, fontWeight: FontWeight.w600),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(color: _ink, fontSize: 14, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final ({String before, String bold, String after}) s = controller.summary;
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'Өнөөдрийн мэдрэмж',
                  style: TextStyle(color: _ink, fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Obx(() {
                  final GuideResult? advice = controller.state.advice.value;
                  if (controller.state.isAsking.value) return const LinearProgressIndicator(minHeight: 3);
                  return Text.rich(
                    advice != null
                        ? TextSpan(text: advice.summary)
                        : TextSpan(
                            text: s.before,
                            children: <InlineSpan>[
                              TextSpan(
                                text: s.bold,
                                style: const TextStyle(color: _ink, fontWeight: FontWeight.w800),
                              ),
                              TextSpan(text: s.after),
                            ],
                          ),
                    style: const TextStyle(color: Color(0xFF425884), fontSize: 14, height: 1.55),
                  );
                }),
                const SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F8FF),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _line),
                  ),
                  child: Column(
                    children: <Widget>[
                      _row('Мэдрэмж', controller.moodLabel),
                      const Divider(height: 1, color: Color(0xFFE2ECFA)),
                      _row('Нөлөөлсөн зүйл', controller.factorLabel),
                      const Divider(height: 1, color: Color(0xFFE2ECFA)),
                      _row('Одоо хэрэгтэй зүйл', controller.needLabel),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Obx(() {
          final GuideResult? advice = controller.state.advice.value;
          if (advice == null || controller.feelsFine || (advice.videos.isEmpty && advice.psychologist == null)) {
            return const SizedBox.shrink();
          }
          return Container(
            margin: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: _line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Padding(
                  padding: EdgeInsets.fromLTRB(16, 14, 16, 2),
                  child: Text(
                    'Танд тохирох',
                    style: TextStyle(color: _ink, fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                ),
                for (final ({SupportVideo video, String reason}) v in advice.videos)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.lightbulb_outline_rounded, color: _blue),
                    title: Text(
                      v.video.title,
                      style: const TextStyle(color: _ink, fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(v.video.description),
                  ),
                if (advice.psychologist != null)
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.support_agent_rounded, color: _blue),
                    title: Text(
                      advice.psychologist!.psychologist.name,
                      style: const TextStyle(color: _ink, fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(advice.psychologist!.psychologist.specialization),
                  ),
              ],
            ),
          );
        }),
        const SizedBox(height: 16),
        if (controller.offersHelpForm) ...<Widget>[
          FilledButton.icon(
            onPressed: MoodCheckPages.openHelpForm,
            icon: const Icon(Icons.forum_outlined, size: 20),
            label: const Text('Тусламж хүсэх маягт нээх'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: _darkButton,
              textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            ),
          ),
          const SizedBox(height: 10),
        ],
        FilledButton(
          onPressed: MoodCheckPages.close,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            backgroundColor: controller.offersHelpForm ? Colors.white : _darkButton,
            foregroundColor: controller.offersHelpForm ? _ink : Colors.white,
            side: controller.offersHelpForm ? const BorderSide(color: _line) : null,
            textStyle: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          child: const Text('Нүүр рүү буцах'),
        ),
        const SizedBox(height: 6),
        TextButton.icon(
          onPressed: controller.restart,
          icon: const Icon(Icons.refresh_rounded, size: 16),
          label: const Text('Дахин бөглөх'),
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFF4B5F88),
            minimumSize: const Size.fromHeight(44),
            textStyle: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}
