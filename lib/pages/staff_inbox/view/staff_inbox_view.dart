import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/model/report_model.dart';
import '../../../app/model/user_model.dart';
import '../../../app/widget/report_card.dart';
import '../logic/staff_inbox_logic.dart';
import '../suite/staff_inbox_pages.dart';

class StaffInboxView extends GetView<StaffInboxLogic> {
  const StaffInboxView({super.key});

  Future<void> _logout() async {
    await controller.logout();
    StaffInboxPages.goLogin();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(controller.user?.role.label ?? 'Ирсэн мэдэгдэл'),
            Text(controller.user?.name ?? '', style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        actions: <Widget>[
          IconButton(onPressed: controller.loadReports, tooltip: 'Шинэчлэх', icon: const Icon(Icons.refresh)),
          IconButton(onPressed: _logout, tooltip: 'Гарах', icon: const Icon(Icons.logout)),
        ],
      ),
      body: Column(
        children: <Widget>[
          SizedBox(
            height: 56,
            child: Obx(() {
              final String? selected = controller.state.statusFilter.value;
              return ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                children: StaffInboxLogic.filters
                    .map(
                      (String? s) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(s == null ? 'Бүгд' : Report.statusLabels[s]!),
                          selected: selected == s,
                          onSelected: (_) => controller.setFilter(s),
                        ),
                      ),
                    )
                    .toList(),
              );
            }),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.loadReports,
              child: Obx(() {
                final List<Report> reports = controller.state.reports.toList();
                final String? error = controller.state.error.value;
                if (controller.state.isLoading.value && reports.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (reports.isEmpty) {
                  return ListView(
                    padding: const EdgeInsets.all(32),
                    children: <Widget>[
                      Text(error ?? 'Мэдэгдэл алга', textAlign: TextAlign.center),
                      if (error != null)
                        TextButton(onPressed: controller.loadReports, child: const Text('Дахин оролдох')),
                    ],
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: reports.length,
                  itemBuilder: (BuildContext context, int i) => ReportCard(
                    report: reports[i],
                    showStudent: true,
                    onTap: () => StaffInboxPages.openReport(reports[i]),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
