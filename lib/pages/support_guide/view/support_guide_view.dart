import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/model/support_content.dart';
import '../../../app/service/support_guide.dart';
import '../../../app/widget/app_feedback.dart';
import '../../../app/widget/emergency_call_bar.dart';
import '../../../app/widget/home_card.dart';
import '../logic/support_guide_logic.dart';
import '../suite/support_guide_pages.dart';

const Color _ink = Color(0xFF0B1736);
const Color _blue = Color(0xFF2563EB);
const Color _line = Color(0xFFE2ECFA);
const Color _dark = Color(0xFF071430);

class SupportGuideView extends GetView<SupportGuideLogic> {
  const SupportGuideView({super.key});

  static BoxDecoration get _card => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(24),
    border: Border.all(color: _line),
    boxShadow: const <BoxShadow>[BoxShadow(color: Color(0x0D0E2A66), blurRadius: 24, offset: Offset(0, 8))],
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: HomeBackdrop(
        child: SafeArea(
          child: AppFeedback.frame(
            ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              children: <Widget>[
                Row(
                  children: <Widget>[
                    IconButton(
                      tooltip: 'Буцах',
                      onPressed: SupportGuidePages.back,
                      icon: const Icon(Icons.arrow_back_rounded),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white,
                        side: const BorderSide(color: _line),
                        fixedSize: const Size(44, 44),
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Text(
                        'Сурагчийн дэмжлэг чиглүүлэгч',
                        style: TextStyle(color: _blue, fontSize: 13.5, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Row(
                  children: <Widget>[
                    Icon(Icons.explore_outlined, size: 16, color: _blue),
                    SizedBox(width: 6),
                    Text(
                      'Танд тохирох дэмжлэг',
                      style: TextStyle(color: _blue, fontSize: 12.5, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Semantics(
                  header: true,
                  child: const Text(
                    'Асуудлаа шууд бичих',
                    style: TextStyle(color: _ink, fontSize: 24, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Юу болсныг бичээд, тохирох маягт, зөвлөмж эсвэл сэтгэл зүйчийн санал аваарай.',
                  style: TextStyle(color: homeBodyColor, fontSize: 13.5, height: 1.4),
                ),
                const SizedBox(height: 16),
                _inputCard(),
                Obx(_results),
                const SizedBox(height: 18),
                const Text(
                  'Энэ цонх зөвхөн санал гаргана. Бичвэр утаснаас гарахгүй, гаднын AI үйлчилгээ рүү дамжихгүй. '
                  'Маягт илгээх эсэхийг та өөрөө шийднэ.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: homeBodyColor, fontSize: 12, height: 1.4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _inputCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _card,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            'Юу тохиолдсон, эсвэл ямар дэмжлэг хэрэгтэй байгаагаа товч бичээрэй',
            style: TextStyle(color: _ink, fontSize: 14.5, fontWeight: FontWeight.w800, height: 1.35),
          ),
          const SizedBox(height: 12),
          Semantics(
            textField: true,
            label: 'Юу тохиолдсон, эсвэл ямар дэмжлэг хэрэгтэй байгаагаа товч бичээрэй',
            child: TextField(
              controller: controller.text,
              minLines: 4,
              maxLines: 8,
              maxLength: 2000,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: 'Жишээ: Ангийн хүүхдүүд намайг шоолоод, сургууль явахаас айж байна…',
                hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
                counterText: '',
                filled: true,
                fillColor: const Color(0xFFF6F8FC),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: _line),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: _blue, width: 1.5),
                ),
              ),
            ),
          ),
          Obx(() {
            final String? error = controller.state.error.value;
            if (error == null) return const SizedBox(height: 12);
            return Semantics(
              liveRegion: true,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  error,
                  style: const TextStyle(color: Color(0xFFB42318), fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            );
          }),
          FilledButton(
            onPressed: () {
              FocusManager.instance.primaryFocus?.unfocus();
              controller.analyse();
            },
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: _dark,
              textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            ),
            child: const Text('Санал авах'),
          ),
        ],
      ),
    );
  }

  Widget _results() {
    final GuideResult? r = controller.state.result.value;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: r == null
          ? const SizedBox.shrink()
          : Column(
              key: ValueKey<GuideResult>(r),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SizedBox(height: 16),
                if (r.isEmergency) ...<Widget>[_EmergencyCard(), const SizedBox(height: 14)],
                Semantics(
                  liveRegion: true,
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: _card,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text(
                          'Санал болгож буй дараагийн алхам',
                          style: TextStyle(color: _ink, fontSize: 18, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 6),
                        Text(r.summary, style: const TextStyle(color: homeBodyColor, fontSize: 13.5, height: 1.45)),
                        const SizedBox(height: 10),
                        Text.rich(
                          TextSpan(
                            text: 'Тодорхойлсон сэдэв: ',
                            children: <InlineSpan>[
                              TextSpan(
                                text: r.topicLabels.join(' · '),
                                style: const TextStyle(color: _blue, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                          style: const TextStyle(color: homeBodyColor, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ..._formChoices(r),
                if (r.videos.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 18),
                  const _SectionTitle('Тохирох зөвлөмж'),
                  for (final ({SupportVideo video, String reason}) v in r.videos)
                    _TipCard(video: v.video, reason: v.reason),
                ],
                if (r.psychologist != null) ...<Widget>[
                  const SizedBox(height: 18),
                  const _SectionTitle('Сэтгэл зүйчтэй уулзах'),
                  _PsychologistCard(psychologist: r.psychologist!.psychologist, reason: r.psychologist!.reason),
                ],
              ],
            ),
    );
  }

  List<Widget> _formChoices(GuideResult r) {
    final Widget help = _FormChoice(
      title: 'Ярилцах, зөвлөгөө авах',
      subtitle: 'Бичсэн тайлбарыг «Тусламж хүсэх» маягтад бэлдэж нээх',
      reason: r.helpReason,
      preferred: r.kind == RequestKind.help,
      icon: Icons.forum_outlined,
      onTap: controller.openHelpForm,
    );
    final Widget report = _FormChoice(
      title: 'Болсон явдлыг мэдэгдэх',
      subtitle: 'Бичсэн тайлбарыг «Гомдол гаргах» маягтад бэлдэж нээх',
      reason: r.reportReason,
      preferred: r.kind == RequestKind.report,
      icon: Icons.flag_outlined,
      onTap: controller.openReportForm,
    );
    final List<Widget> ordered = r.kind == RequestKind.report ? <Widget>[report, help] : <Widget>[help, report];
    return <Widget>[ordered[0], const SizedBox(height: 10), ordered[1]];
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: const TextStyle(color: _ink, fontSize: 16, fontWeight: FontWeight.w800),
      ),
    ),
  );
}

/// Danger words found: point straight to the phone numbers. The app's own alert is not connected yet,
/// so it must not suggest that pressing anything here sends help.
class _EmergencyCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF1F0),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFFECDCA)),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(Icons.warning_amber_rounded, color: Color(0xFFB42318)),
                SizedBox(width: 8),
                Text(
                  'Яаралтай тусламж',
                  style: TextStyle(color: Color(0xFFB42318), fontSize: 16, fontWeight: FontWeight.w800),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              'Хэрэв яг одоо аюултай нөхцөлд байгаа бол доорх дугаар руу ШУУД залгаарай.',
              style: TextStyle(color: Color(0xFF912018), fontSize: 13.5, height: 1.4, fontWeight: FontWeight.w600),
            ),
            SizedBox(height: 12),
            EmergencyCallBar(),
          ],
        ),
      ),
    );
  }
}

class _FormChoice extends StatelessWidget {
  const _FormChoice({
    required this.title,
    required this.subtitle,
    required this.reason,
    required this.preferred,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String reason;
  final bool preferred;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$title. $subtitle. $reason${preferred ? '. Илүү тохиромжтой' : ''}',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: preferred ? _blue : _line, width: preferred ? 1.6 : 1),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(color: Color(0xFFEAF1FF), shape: BoxShape.circle),
                  child: Icon(icon, color: _blue, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (preferred)
                        Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEAF1FF),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text(
                            'Илүү тохиромжтой',
                            style: TextStyle(color: _blue, fontSize: 11.5, fontWeight: FontWeight.w800),
                          ),
                        ),
                      Text(
                        title,
                        style: const TextStyle(color: _ink, fontSize: 15.5, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(color: _blue, fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 6),
                      Text(reason, style: const TextStyle(color: homeBodyColor, fontSize: 13, height: 1.4)),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: Color(0xFF94A3B8)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One tip (the prototype's "video"). Opens the steps in a sheet; there is no video file yet.
class _TipCard extends StatelessWidget {
  const _TipCard({required this.video, required this.reason});

  final SupportVideo video;
  final String reason;

  void _open(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    showDragHandle: true,
    builder: (BuildContext context) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: <Widget>[
            Text(
              video.topicLabel,
              style: const TextStyle(color: _blue, fontSize: 12.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              video.title,
              style: const TextStyle(color: _ink, fontSize: 19, fontWeight: FontWeight.w800, height: 1.3),
            ),
            const SizedBox(height: 8),
            Text(video.description, style: const TextStyle(color: homeBodyColor, fontSize: 14, height: 1.45)),
            const SizedBox(height: 16),
            for (final ({String heading, String line}) s in video.steps) ...<Widget>[
              Text(
                s.heading,
                style: const TextStyle(color: _ink, fontSize: 14.5, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 2),
              Text(s.line, style: const TextStyle(color: homeBodyColor, fontSize: 13.5, height: 1.45)),
              const SizedBox(height: 12),
            ],
            const Divider(height: 24, color: _line),
            const Text(
              'Санаж явах',
              style: TextStyle(color: _ink, fontSize: 14.5, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            for (final String t in video.takeaways)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Padding(
                      padding: EdgeInsets.only(top: 3),
                      child: Icon(Icons.check_circle_outline_rounded, size: 16, color: Color(0xFF146C43)),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(t, style: const TextStyle(color: homeBodyColor, fontSize: 13.5, height: 1.45)),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        label: '${video.title}. $reason',
        onTap: () => _open(context),
        excludeSemantics: true,
        child: Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
            side: const BorderSide(color: _line),
          ),
          child: InkWell(
            onTap: () => _open(context),
            borderRadius: BorderRadius.circular(22),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    video.topicLabel,
                    style: const TextStyle(color: _blue, fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    video.title,
                    style: const TextStyle(color: _ink, fontSize: 15, fontWeight: FontWeight.w800, height: 1.35),
                  ),
                  const SizedBox(height: 6),
                  Text(reason, style: const TextStyle(color: homeBodyColor, fontSize: 13, height: 1.4)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A sample psychologist. The phone is shown as text only: the sample numbers are not real contacts.
class _PsychologistCard extends StatelessWidget {
  const _PsychologistCard({required this.psychologist, required this.reason});

  final Psychologist psychologist;
  final String reason;

  @override
  Widget build(BuildContext context) {
    final Psychologist p = psychologist;
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: _line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              p.name,
              style: const TextStyle(color: _ink, fontSize: 16, fontWeight: FontWeight.w800),
            ),
            Text(p.title, style: const TextStyle(color: homeBodyColor, fontSize: 13)),
            const SizedBox(height: 6),
            Text(
              '${p.audienceLabel} · ${p.formatLabel} · ${p.feeLabel}',
              style: const TextStyle(color: _blue, fontSize: 12.5, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(p.specialization, style: const TextStyle(color: _ink, fontSize: 13.5, height: 1.4)),
            const SizedBox(height: 6),
            Text(reason, style: const TextStyle(color: homeBodyColor, fontSize: 13, height: 1.4)),
            const SizedBox(height: 8),
            Text(p.organization, style: const TextStyle(color: homeBodyColor, fontSize: 12.5)),
            if (p.workPhone != null) Text(p.workPhone!, style: const TextStyle(color: homeBodyColor, fontSize: 12.5)),
          ],
        ),
      ),
    );
  }
}
