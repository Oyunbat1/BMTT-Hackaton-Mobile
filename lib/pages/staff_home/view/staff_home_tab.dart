import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/model/user_model.dart';
import '../../../app/widget/home_card.dart';
import '../../../app/widget/home_greeting.dart';
import '../../../app/widget/load_error.dart';
import '../../../app/widget/shimmer_box.dart';
import '../../staff_inbox/state/staff_inbox_state.dart';
import '../logic/staff_home_logic.dart';
import '../suite/staff_home_pages.dart';

/// The staff home (school, BEG, Ministry), in the prototype's style: greeting, the incoming-requests card with real
/// counts (shimmering while they load), a shortcut to open work, and the mood check.
class StaffHomeTab extends GetView<StaffHomeLogic> {
  const StaffHomeTab({super.key, required this.user});

  final AppUser? user;

  static const TextStyle _section = TextStyle(color: homeBodyColor, fontSize: 13, fontWeight: FontWeight.w800);

  @override
  Widget build(BuildContext context) {
    final String name = user?.name.trim() ?? '';
    return HomeBackdrop(
      child: RefreshIndicator(
        onRefresh: controller.loadCounts,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: 20),
          children: <Widget>[
            Obx(
              () => HomeGreeting(
                loading: controller.state.isLoading.value && controller.state.totalCount.value == null,
                kicker: user?.role.label ?? '',
                title: name.isEmpty ? 'Тавтай морилно уу!' : 'Тавтай морилно уу, $name!',
                subtitle: 'Ирсэн хүсэлтүүдийг шалгаж, хариу өгнө үү.',
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Semantics(header: true, child: const Text('Ирсэн хүсэлтүүд', style: _section)),
                  const SizedBox(height: 10),
                  Obx(_incoming),
                  // BEG and Ministry: the overview across schools (recurring issues, totals).
                  if (user != null && user!.role != UserRole.school) ...<Widget>[
                    const SizedBox(height: 12),
                    const HomeCard(
                      title: 'Удирдлагын хяналт',
                      subtitle: 'Нийт тойм, давтагдаж буй асуудлууд',
                      art: HomeArt.helpReport,
                      icon: Icons.insights_rounded,
                      onTap: StaffHomePages.openManagement,
                    ),
                  ],
                  const SizedBox(height: 20),
                  Semantics(header: true, child: const Text('Өөртөө', style: _section)),
                  const SizedBox(height: 10),
                  const HomeCard(
                    title: 'Сэтгэл санаагаа таних',
                    subtitle: 'Богино 3 асуултаар өнөөдрийн мэдрэмж, хэрэгцээгээ анзаараарай',
                    art: HomeArt.moodCheck,
                    onTap: StaffHomePages.openMoodCheck,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _incoming() {
    final int? total = controller.state.totalCount.value;
    final String? error = controller.state.error.value;
    if (total == null && error != null) {
      return LoadError(compact: true, onRetry: controller.loadCounts);
    }
    if (total == null) {
      return Semantics(
        label: 'Ирсэн хүсэлтүүд ачаалж байна',
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[HomeCardSkeleton(), SizedBox(height: 12), ShimmerBox(height: 52, radius: 20, soft: true)],
        ),
      );
    }
    final int fresh = controller.state.newCount.value ?? 0;
    final int open = controller.state.openCount.value ?? 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (error != null) ...<Widget>[
          LoadError(compact: true, onRetry: controller.loadCounts),
          const SizedBox(height: 10),
        ],
        HomeCard(
          title: 'Ирсэн хүсэлтүүд',
          subtitle: total == 0 ? 'Одоогоор хүсэлт ирээгүй байна' : '$fresh шинэ · нийт $total',
          art: HomeArt.writeIssue,
          onTap: () => controller.openInbox(InboxFilter.all),
        ),
        const SizedBox(height: 12),
        _TasksRow(open: open, onTap: () => controller.openInbox(InboxFilter.active)),
      ],
    );
  }
}

/// "Миний хийх ажил": reports still open at this school, with a count.
class _TasksRow extends StatelessWidget {
  const _TasksRow({required this.open, required this.onTap});

  final int open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Миний хийх ажил, $open',
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: Colors.white.withValues(alpha: 0.7),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: Colors.white.withValues(alpha: 0.9)),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: <Widget>[
                const Icon(Icons.checklist_rounded, color: Color(0xFF2563EB)),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Миний хийх ажил',
                    style: TextStyle(color: homeTitleColor, fontSize: 14.5, fontWeight: FontWeight.w800),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: open > 0 ? const Color(0xFFFFE4E2) : const Color(0xFFEEF2F8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$open',
                    style: TextStyle(
                      color: open > 0 ? const Color(0xFFB42318) : homeBodyColor,
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.chevron_right_rounded, color: Color(0xFF94A3B8)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
