import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/widget/home_card.dart';
import '../../../app/widget/home_greeting.dart';
import '../../../app/widget/shimmer_box.dart';
import '../logic/student_home_logic.dart';
import '../suite/student_home_pages.dart';

/// The student's home, as in the prototype: greeting by time of day, the bell, three illustrated cards
/// with snow on top, and the app guide. A shimmering skeleton stands in while the first data loads.
class StudentHomeTab extends GetView<StudentHomeLogic> {
  const StudentHomeTab({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final String who = name.trim();
    return HomeBackdrop(
      child: Obx(() {
        final bool loading = !controller.state.ready.value;
        return ListView(
          // Bottom inset clears the nav bar, which the page scrolls behind.
          padding: EdgeInsets.only(bottom: 20 + MediaQuery.paddingOf(context).bottom),
          children: <Widget>[
            HomeGreeting(
              loading: loading,
              kicker: timeOfDayGreeting(),
              title: who.isEmpty ? 'Сайн уу! 👋' : 'Сайн уу, $who! 👋',
              subtitle: 'Эндээс тусламж хүсэж, асуудлаа мэдэгдэж болно.',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: loading ? const _CardsSkeleton() : const _Cards(),
              ),
            ),
          ],
        );
      }),
    );
  }
}

class _Cards extends StatelessWidget {
  const _Cards();

  @override
  Widget build(BuildContext context) {
    return const Column(
      key: ValueKey<String>('cards'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        HomeCard(
          title: 'Тусламж, гомдол',
          subtitle: 'Ярилцаж дэмжлэг хүсэх эсвэл болсон асуудлыг мэдэгдэх',
          art: HomeArt.helpReport,
          onTap: StudentHomePages.openHelpOrComplaint,
        ),
        SizedBox(height: 14),
        HomeCard(
          title: 'Асуудлаа шууд бичих',
          subtitle: 'Юу болсныг бичээд, тохирох дэмжлэгийн санал аваарай',
          art: HomeArt.writeIssue,
          onTap: StudentHomePages.openSupportGuide,
        ),
        SizedBox(height: 14),
        HomeCard(
          title: 'Сэтгэл санаагаа таних',
          subtitle: 'Богино 3 асуултаар өнөөдрийн мэдрэмж, хэрэгцээгээ анзаараарай',
          art: HomeArt.moodCheck,
          onTap: StudentHomePages.openMoodCheck,
        ),
        SizedBox(height: 14),
        _GuideButton(),
      ],
    );
  }
}

class _GuideButton extends StatelessWidget {
  const _GuideButton();

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.65),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.9)),
      ),
      child: InkWell(
        onTap: StudentHomePages.openGuide,
        borderRadius: BorderRadius.circular(20),
        child: const SizedBox(
          height: 46,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(Icons.menu_book_outlined, size: 18, color: Color(0xFF2563EB)),
              SizedBox(width: 8),
              Text(
                'Аппын заавар',
                style: TextStyle(color: homeTitleColor, fontSize: 13.5, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CardsSkeleton extends StatelessWidget {
  const _CardsSkeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      key: const ValueKey<String>('skeleton'),
      label: 'Үндсэн картууд ачаалж байна',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const HomeCardSkeleton(),
          const SizedBox(height: 14),
          const HomeCardSkeleton(titleWidth: 176, lineWidth: 208),
          const SizedBox(height: 14),
          const HomeCardSkeleton(titleWidth: 176),
          const SizedBox(height: 14),
          Container(
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.9)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                ShimmerBox(width: 18, height: 18, radius: 9),
                SizedBox(width: 10),
                ShimmerBox(width: 112, height: 16, radius: 8, soft: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
