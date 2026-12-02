import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/model/report_model.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widget/app_feedback.dart';
import '../../management/view/management_widgets.dart';
import '../logic/staff_inbox_logic.dart';
import '../state/staff_inbox_state.dart';
import '../suite/staff_inbox_pages.dart';

/// "Ирсэн хүсэлтүүд": the school's list. Rows reuse the dashboard tile, which shows no student
/// name or text; those appear only after opening a report.
class StaffInboxView extends GetView<StaffInboxLogic> {
  const StaffInboxView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        title: const Text('Ирсэн хүсэлтүүд', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        leading: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: IconButton(
            tooltip: 'Буцах',
            onPressed: StaffInboxPages.back,
            icon: const Icon(Icons.arrow_back_rounded),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              side: const BorderSide(color: AppColors.border),
            ),
          ),
        ),
      ),
      body: AppFeedback.frame(
        RefreshIndicator(
          onRefresh: controller.load,
          child: Obx(
            () => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: <Widget>[
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: <Widget>[
                    for (final InboxFilter f in InboxFilter.values)
                      ChoiceChip(
                        label: Text('${f.label} (${controller.count(f)})'),
                        selected: controller.state.filter.value == f,
                        onSelected: (_) => controller.setFilter(f),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                ..._list(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _list() {
    final String? error = controller.state.error.value;
    final bool loading = controller.state.isLoading.value;
    final List<Report> shown = controller.shown;

    if (controller.state.reports.isEmpty && loading) {
      return const <Widget>[
        Padding(
          padding: EdgeInsets.only(top: 60),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (controller.state.reports.isEmpty && error != null) {
      return <Widget>[
        const SizedBox(height: 40),
        Semantics(
          liveRegion: true,
          child: Text(
            error,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.sosText),
          ),
        ),
        const SizedBox(height: 12),
        Center(
          child: TextButton(onPressed: controller.load, child: const Text('Дахин оролдох')),
        ),
      ];
    }
    return <Widget>[
      if (error != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Semantics(
            liveRegion: true,
            child: Text('Шинэчилж чадсангүй: $error', style: const TextStyle(color: AppColors.sosText, fontSize: 13)),
          ),
        ),
      if (shown.isEmpty)
        const Padding(
          padding: EdgeInsets.only(top: 40),
          child: Text(
            'Энд хүсэлт алга',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted),
          ),
        ),
      for (final Report r in shown)
        ReportTile(
          report: r,
          onTap: () async {
            await StaffInboxPages.openReport(r);
            controller.load();
          },
        ),
    ];
  }
}
