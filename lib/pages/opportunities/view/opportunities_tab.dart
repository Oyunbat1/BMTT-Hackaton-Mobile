import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/widget/home_card.dart';
import '../../../app/widget/load_error.dart';
import '../../../app/widget/notification_button.dart';
import '../../../app/widget/shimmer_box.dart';
import '../logic/opportunities_logic.dart';
import '../suite/opportunities_pages.dart';

typedef _Entry = ({String title, String subtitle, IconData icon, VoidCallback onTap});

/// "Боломж": gradient cards leading to tips, places, advice, volunteering, programs and the quiz,
/// as in the prototype. Teachers get no places card and teacher wording.
class OpportunitiesTab extends GetView<OpportunitiesLogic> {
  const OpportunitiesTab({super.key});

  List<_Entry> _entries(bool teacher) => <_Entry>[
    (
      title: 'Зөвлөгөө, видео',
      subtitle: teacher
          ? 'Сурагчийг дэмжих видео, 1–3 минутын богино дасгалууд'
          : 'Богино видео зөвлөгөө, 1–3 минутын тайван дасгалууд',
      icon: Icons.self_improvement_rounded,
      onTap: OpportunitiesPages.openTips,
    ),
    if (!teacher)
      (
        title: 'Очих газрууд',
        subtitle: 'Ууланд алхах, спорт ба дэмжлэгийн газрууд',
        icon: Icons.terrain_rounded,
        onTap: OpportunitiesPages.openPlaces,
      ),
    (
      title: 'Сэтгэл зүйчийн зөвлөгөө',
      subtitle: 'Сэтгэл зүйчдийн зөвлөгөө, нийтлэл',
      icon: Icons.psychology_alt_rounded,
      onTap: OpportunitiesPages.openAdvice,
    ),
    (
      title: 'Сайн дурын ажил',
      subtitle: 'Зохион байгуулагч, нас, хугацаа ба бүртгэл',
      icon: Icons.volunteer_activism_rounded,
      onTap: OpportunitiesPages.openVolunteering,
    ),
    (
      title: 'Сургалт, хөтөлбөрүүд',
      subtitle: 'Сонирхлын дугуйлан, сургалт, хөгжлийн хөтөлбөр',
      icon: Icons.school_rounded,
      onTap: OpportunitiesPages.openPrograms,
    ),
    (
      title: 'Quiz асуулт',
      subtitle: '10 нөхцөлд өөрөө хэрхэн хандахаа сонгоод, өөрийн хандлагыг анзаараарай',
      icon: Icons.quiz_rounded,
      onTap: OpportunitiesPages.openQuiz,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final bool teacher = controller.isTeacher;
    return HomeBackdrop(
      child: SafeArea(
        bottom: false,
        child: Obx(() {
          final bool ready = controller.state.data.value != null && controller.state.support.value != null;
          final bool failed = controller.state.failed.value;
          return ListView(
            // Bottom inset clears the student nav bar, which the page scrolls behind.
            padding: EdgeInsets.fromLTRB(16, 20, 16, 24 + MediaQuery.paddingOf(context).bottom),
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Semantics(
                          header: true,
                          child: const Text(
                            'Боломж',
                            style: TextStyle(
                              color: homeTitleColor,
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          teacher
                              ? 'Дэмжлэгийн боломжууд, сургалт, багшийн хэрэглэгдэхүүн ба хийх ажлууд'
                              : 'Зөвлөгөө, дасгал, очих газар, сургалт, сайн дурын ажлын боломжууд',
                          style: const TextStyle(color: homeBodyColor, fontSize: 14, height: 1.45),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  const NotificationButton(round: true),
                ],
              ),
              const SizedBox(height: 18),
              if (failed)
                LoadError(onRetry: controller.load)
              else if (!ready)
                for (int i = 0; i < 4; i++) ...<Widget>[
                  const ShimmerBox(width: double.infinity, height: 112, radius: 24),
                  const SizedBox(height: 12),
                ]
              else ...<Widget>[
                for (final _Entry e in _entries(teacher)) ...<Widget>[_GradientCard(e), const SizedBox(height: 12)],
                const Padding(
                  padding: EdgeInsets.fromLTRB(4, 6, 4, 0),
                  child: Text(
                    'Энд байгаа газар, сургалт, сайн дурын ажил болон холбоо барих мэдээлэл нь жишээ бөгөөд бодит биш.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF5B6A80), fontSize: 12, height: 1.45),
                  ),
                ),
              ],
            ],
          );
        }),
      ),
    );
  }
}

class _GradientCard extends StatelessWidget {
  const _GradientCard(this.e);

  final _Entry e;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(24);
    return Semantics(
      button: true,
      label: '${e.title}. ${e.subtitle}',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: const LinearGradient(
            begin: Alignment(-1, -0.4),
            end: Alignment(1, 0.4),
            colors: <Color>[Color(0xFF2F64E6), Color(0xFF4F46E5), Color(0xFF7556D9)],
            stops: <double>[0, 0.54, 1],
          ),
          boxShadow: const <BoxShadow>[BoxShadow(color: Color(0x264F5BEF), blurRadius: 22, offset: Offset(0, 10))],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: e.onTap,
            borderRadius: radius,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 112),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 16, 18),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            e.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(e.subtitle, style: TextStyle(color: Colors.white, fontSize: 13, height: 1.4)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.18),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
                      ),
                      child: Icon(e.icon, color: Colors.white, size: 30),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
