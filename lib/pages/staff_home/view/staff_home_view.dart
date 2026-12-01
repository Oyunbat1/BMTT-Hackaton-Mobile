import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/widget/app_feedback.dart';
import '../../../app/widget/hearme_nav_bar.dart';
import '../../../app/widget/page_title_bar.dart';
import '../../settings/view/settings_view.dart';
import '../logic/staff_home_logic.dart';
import 'staff_home_tab.dart';

class StaffHomeView extends GetView<StaffHomeLogic> {
  const StaffHomeView({super.key});

  static const List<NavItem> _items = <NavItem>[
    NavItem('Нүүр', Icons.home_outlined, Icons.home_rounded),
    NavItem('Боломж', Icons.grid_view_outlined, Icons.grid_view_rounded),
    NavItem('Тохиргоо', Icons.settings_outlined, Icons.settings_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppFeedback.frame(
        Obx(
          () => switch (controller.state.tab.value) {
            0 => StaffHomeTab(user: controller.user),
            1 => const PlaceholderTab(title: 'Боломж'),
            _ => const SettingsView(),
          },
        ),
      ),
      bottomNavigationBar: Obx(
        () => HearMeNavBar(items: _items, index: controller.state.tab.value, onSelect: controller.selectTab),
      ),
    );
  }
}
