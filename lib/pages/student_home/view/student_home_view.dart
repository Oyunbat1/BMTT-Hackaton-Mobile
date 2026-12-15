import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/service/sos_prefs.dart';
import '../../../app/widget/app_feedback.dart';
import '../../../app/widget/emergency_button.dart';
import '../../../app/widget/hearme_nav_bar.dart';
import '../../my_reports/view/my_reports_view.dart';
import '../../opportunities/view/opportunities_tab.dart';
import '../../settings/view/settings_view.dart';
import '../logic/student_home_logic.dart';
import '../suite/student_home_pages.dart';
import 'student_home_tab.dart';

class StudentHomeView extends GetView<StudentHomeLogic> {
  const StudentHomeView({super.key});

  static const List<NavItem> _items = <NavItem>[
    NavItem('Нүүр', Icons.home_outlined, Icons.home_rounded),
    NavItem('Миний хүсэлт', Icons.assignment_outlined, Icons.assignment_rounded),
    NavItem('Боломж', Icons.grid_view_outlined, Icons.grid_view_rounded),
    NavItem('Тохиргоо', Icons.settings_outlined, Icons.settings_rounded),
  ];

  SosPrefs get _prefs => Get.find<SosPrefs>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // The emergency button rises above the nav bar; the page shows through beside it.
      extendBody: true,
      body: AppFeedback.frame(
        Obx(
          () => switch (controller.state.tab.value) {
            0 => StudentHomeTab(name: controller.user?.name ?? ''),
            1 => const MyReportsView(),
            2 => const OpportunitiesTab(),
            _ => const SettingsView(),
          },
        ),
      ),
      bottomNavigationBar: Obx(
        () => HearMeNavBar(
          items: _items,
          index: controller.state.tab.value,
          onSelect: controller.selectTab,
          // Keyed by the hold time, so a change in Settings rebuilds the button's timer.
          center: EmergencyButton(
            key: ValueKey<int>(_prefs.holdSeconds.value),
            seconds: _prefs.holdSeconds.value,
            onTriggered: StudentHomePages.showEmergency,
            onShortPress: () => StudentHomePages.showHoldHint(_prefs.holdSeconds.value),
          ),
        ),
      ),
    );
  }
}
