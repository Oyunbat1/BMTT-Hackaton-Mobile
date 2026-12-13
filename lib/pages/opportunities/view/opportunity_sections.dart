import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/model/opportunities.dart';
import '../../../app/model/support_content.dart';
import '../logic/opportunities_logic.dart';
import '../suite/opportunities_pages.dart';
import 'opportunity_widgets.dart';

OpportunitiesLogic get _logic => Get.find<OpportunitiesLogic>();

/// "Зөвлөгөө, видео": short guided tips (shown as steps until the videos exist) and timed exercises.
class TipsPage extends StatelessWidget {
  const TipsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final OpportunitiesLogic c = _logic;
    return OppSubPage(
      title: 'Зөвлөгөө, видео',
      subtitle: c.isTeacher
          ? 'Сурагчийг дэмжих богино зөвлөгөө, 1–3 минутын дасгалууд.'
          : 'Богино зөвлөгөө ба 1–3 минутын тайван дасгалууд.',
      children: <Widget>[
        const OppSectionTitle('Богино дасгал', top: 0),
        for (final Exercise e in c.exercises)
          OppCard(
            kicker: e.categoryLabel,
            title: e.title,
            body: e.summary,
            badge: e.durationLabel,
            meta: const <Widget>[OppMeta(Icons.timer_outlined, 'Дарж эхлүүлээд, алхам бүрийг дагаарай')],
            onTap: () => OpportunitiesPages.openExercise(e),
          ),
        const OppSectionTitle('Зөвлөгөө'),
        for (final SupportVideo v in c.videos)
          OppCard(
            kicker: v.topicLabel,
            title: v.title,
            body: v.description,
            meta: <Widget>[OppMeta(Icons.format_list_numbered_rounded, '${v.steps.length} алхам')],
            onTap: () => showOppDetails(
              context,
              kicker: v.topicLabel,
              title: v.title,
              summary: v.description,
              lists: <OppDetailList>[
                (
                  title: 'Алхамууд',
                  items: v.steps.map((({String heading, String line}) s) => '${s.heading}: ${s.line}').toList(),
                  numbered: false,
                ),
                (title: 'Санаж явах зүйл', items: v.takeaways, numbered: false),
              ],
            ),
          ),
      ],
    );
  }
}

/// "Очих газрууд" (students): places by category, and upcoming events.
class PlacesPage extends StatelessWidget {
  const PlacesPage({super.key});

  void _openPlace(BuildContext context, Place p) {
    showOppDetails(
      context,
      kicker: p.categoryLabel,
      title: p.name,
      summary: p.summary,
      badges: <Widget>[
        OppBadge(p.feeLabel, free: p.isFree),
        OppBadge(p.audienceLabel),
      ],
      rows: <(String, String)>[
        ('Үйлчилгээ', p.serviceName),
        ('Юу хийх вэ', p.whatToDo),
        if (p.route != null) ('Эхлэх цэг', p.route!.start),
        if (p.route != null) ('Зам', '${p.route!.distance} · ${p.route!.duration} · ${p.route!.difficulty}'),
        if (p.ageLimit != null) ('Нас', p.ageLimit!),
        ('Цагийн хуваарь', p.workingHours),
        ('Хаяг', p.fullAddress),
        if (p.phoneLabel != null) ('Утас', p.phoneLabel!),
      ],
      lists: <OppDetailList>[(title: 'Үйлчилгээнүүд', items: p.services, numbered: false)],
    );
  }

  void _openEvent(BuildContext context, LocalEvent e) {
    showOppDetails(
      context,
      kicker: e.categoryLabel,
      title: e.title,
      summary: e.summary,
      badges: <Widget>[
        OppBadge(e.feeLabel, free: e.isFree),
        if (e.ageLimit != null) OppBadge(e.ageLimit!),
      ],
      rows: <(String, String)>[
        ('Хэзээ', '${e.dateLabel} · ${e.timeLabel}'),
        ('Хаана', e.fullAddress),
        ('Зохион байгуулагч', e.organizer),
      ],
      note: e.registrationNote,
      noteTitle: 'Бүртгэл',
    );
  }

  @override
  Widget build(BuildContext context) {
    final OpportunitiesLogic c = _logic;
    final List<LocalEvent> events = c.upcomingEvents();
    return OppSubPage(
      title: 'Очих газрууд',
      subtitle: 'Ууланд алхах, найзуудтайгаа хөгжилдөх, спорт ба дэмжлэгийн газрууд.',
      children: <Widget>[
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Obx(() {
            final String picked = c.state.placeCategory.value;
            return Row(
              children: <Widget>[
                for (final ({String id, String label}) cat in c.placeCategories)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(cat.label),
                      selected: picked == cat.id,
                      onSelected: (_) => c.pickPlaceCategory(cat.id),
                      showCheckmark: false,
                      backgroundColor: Colors.white,
                      selectedColor: oppBlue,
                      side: BorderSide(color: picked == cat.id ? oppBlue : oppLine),
                      labelStyle: TextStyle(
                        color: picked == cat.id ? Colors.white : oppInk,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                    ),
                  ),
              ],
            );
          }),
        ),
        const SizedBox(height: 14),
        Obx(() {
          final List<Place> places = c.places;
          if (places.isEmpty) return const OppEmpty('Энэ ангилалд газар алга.');
          return Column(
            children: <Widget>[
              for (final Place p in places)
                OppCard(
                  kicker: p.categoryLabel,
                  title: p.name,
                  body: p.summary,
                  badge: p.isFree ? 'Төлбөргүй' : 'Төлбөртэй',
                  badgeFree: p.isFree,
                  meta: <Widget>[
                    OppMeta(Icons.place_outlined, p.generalLocation),
                    OppMeta(Icons.schedule_rounded, p.workingHours),
                  ],
                  onTap: () => _openPlace(context, p),
                ),
            ],
          );
        }),
        if (events.isNotEmpty) ...<Widget>[
          const OppSectionTitle('Ойрын арга хэмжээ'),
          for (final LocalEvent e in events)
            OppCard(
              kicker: '${e.dateLabel} · ${e.timeLabel}',
              title: e.title,
              body: e.summary,
              badge: e.isFree ? 'Төлбөргүй' : 'Төлбөртэй',
              badgeFree: e.isFree,
              meta: <Widget>[OppMeta(Icons.place_outlined, e.locationLabel)],
              onTap: () => _openEvent(context, e),
            ),
        ],
      ],
    );
  }
}

/// "Зөвлөгөө": psychologists who serve this role, and their short articles.
class AdvicePage extends StatelessWidget {
  const AdvicePage({super.key});

  @override
  Widget build(BuildContext context) {
    final OpportunitiesLogic c = _logic;
    return OppSubPage(
      title: 'Сэтгэл зүйчийн зөвлөгөө',
      subtitle: 'Сэтгэл зүйчдийн богино зөвлөгөө, нийтлэлүүд.',
      children: <Widget>[for (final Psychologist p in c.psychologists) _PsychologistCard(p)],
    );
  }
}

class _PsychologistCard extends StatelessWidget {
  const _PsychologistCard(this.p);

  final Psychologist p;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE2ECFA)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              CircleAvatar(
                radius: 22,
                backgroundColor: const Color(0xFFEAF1FF),
                child: Text(
                  p.name.split(' ').last.characters.first,
                  style: const TextStyle(color: oppBlue, fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      p.name,
                      style: const TextStyle(color: oppInk, fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    Text(p.title, style: const TextStyle(color: oppMuted, fontSize: 12.5)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(p.shortBio, style: const TextStyle(color: Color(0xFF425884), fontSize: 13.5, height: 1.45)),
          OppMeta(Icons.apartment_rounded, p.organization),
          OppMeta(Icons.psychology_outlined, p.specialization),
          OppMeta(Icons.devices_rounded, '${p.formatLabel} · ${p.feeLabel}'),
          // Sample number, shown as text only.
          if (p.workPhone != null) OppMeta(Icons.phone_outlined, p.workPhone!),
          if (p.advicePosts.isNotEmpty) ...<Widget>[
            const SizedBox(height: 12),
            for (final AdvicePost a in p.advicePosts)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Material(
                  color: const Color(0xFFF5F8FF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: oppLine),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => showOppDetails(
                      context,
                      kicker: '${a.topicTag} · ${a.readTimeLabel}',
                      title: a.title,
                      summary: a.summary,
                      lists: <OppDetailList>[(title: p.name, items: a.content, numbered: false)],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: <Widget>[
                          const Icon(Icons.article_outlined, size: 20, color: oppBlue),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  a.title,
                                  style: const TextStyle(color: oppInk, fontSize: 13.5, fontWeight: FontWeight.w700),
                                ),
                                Text(
                                  '${a.topicTag} · ${a.readTimeLabel}',
                                  style: const TextStyle(color: oppMuted, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded, color: oppMuted),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// "Сайн дурын ажил": organiser, age, time and how to join.
class VolunteeringPage extends StatelessWidget {
  const VolunteeringPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Volunteering> list = _logic.volunteering;
    return OppSubPage(
      title: 'Сайн дурын ажил',
      subtitle: 'Олон нийт, байгаль, номын сан болон үе тэнгийнхэндээ туслах сайн дурын ажлууд.',
      children: <Widget>[
        OppSectionTitle('Нийт ${list.length} сайн дурын ажил', top: 0),
        for (final Volunteering v in list)
          OppCard(
            kicker: v.focusLabel,
            kickerColor: oppGold,
            title: v.title,
            meta: <Widget>[
              OppMeta(Icons.groups_outlined, 'Зохион байгуулагч: ${v.organizer}'),
              OppMeta(Icons.event_outlined, '${v.durationLabel} · ${v.scheduleLabel}'),
              OppMeta(Icons.place_outlined, v.locationLabel),
              OppMeta(Icons.person_outline_rounded, 'Оролцох нас: ${v.ageLimit}'),
            ],
            onTap: () => showOppDetails(
              context,
              kicker: v.focusLabel,
              title: v.title,
              summary: v.summary,
              rows: <(String, String)>[
                ('Зохион байгуулагч', v.organizer),
                ('Оролцох нас', v.ageLimit),
                ('Хугацаа', v.durationLabel),
                ('Хуваарь', v.scheduleLabel),
                ('Хаяг', v.fullAddress),
              ],
              lists: <OppDetailList>[
                (title: 'Хийх ажил', items: v.tasks, numbered: false),
                (title: 'Хэрхэн бүртгүүлэх вэ', items: v.howToJoin, numbered: true),
              ],
              note: v.contactHint,
            ),
          ),
      ],
    );
  }
}

/// "Сургалт, хөтөлбөрүүд": clubs, short courses and development programs for this role.
class ProgramsPage extends StatelessWidget {
  const ProgramsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final OpportunitiesLogic c = _logic;
    final List<Program> list = c.programs;
    return OppSubPage(
      title: 'Сургалт, хөтөлбөрүүд',
      subtitle: c.isTeacher
          ? 'Багш, ажилтанд зориулсан сургалт ба хөгжлийн хөтөлбөрүүд.'
          : 'Сонирхлын дугуйлан, богино сургалт, хөгжлийн хөтөлбөрүүд.',
      children: <Widget>[
        if (list.isEmpty) const OppEmpty('Одоогоор сургалт алга.'),
        for (final Program p in list)
          OppCard(
            kicker: p.kindLabel,
            title: p.title,
            body: p.summary,
            badge: p.isFree ? 'Төлбөргүй' : 'Төлбөртэй',
            badgeFree: p.isFree,
            meta: <Widget>[
              OppMeta(Icons.event_outlined, p.daysLabel),
              OppMeta(Icons.devices_rounded, p.formatLabel),
              OppMeta(Icons.hourglass_bottom_rounded, 'Бүртгэл: ${p.deadline}'),
            ],
            onTap: () => showOppDetails(
              context,
              kicker: p.kindLabel,
              title: p.title,
              summary: p.summary,
              badges: <Widget>[
                OppBadge(p.feeLabel, free: p.isFree),
                OppBadge(p.formatLabel),
              ],
              rows: <(String, String)>[
                ('Хэнд', p.targetAudience),
                ('Өдөр', p.daysLabel),
                ('Цаг', p.scheduleLabel),
                ('Хаана', p.location),
                ('Зохион байгуулагч', p.organizer),
                ('Бүртгэлийн хугацаа', p.deadline),
              ],
              lists: <OppDetailList>[(title: 'Хэрхэн бүртгүүлэх вэ', items: p.howToRegister, numbered: true)],
              note: p.contactHint,
            ),
          ),
      ],
    );
  }
}
