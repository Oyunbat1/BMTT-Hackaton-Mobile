import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/model/report_model.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widget/page_title_bar.dart';
import '../logic/my_reports_logic.dart';
import '../suite/my_reports_pages.dart';
import 'my_report_tile.dart';

/// "Миний хүсэлт" tab: every report this student sent and where it stands.
class MyReportsView extends GetView<MyReportsLogic> {
  const MyReportsView({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: PageTitleBar(title: 'Миний хүсэлт'),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: controller.load,
              // Pull-to-refresh needs a scrollable even when there is nothing to scroll.
              child: Obx(
                () => ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: _children(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _children() {
    final List<Report> reports = controller.state.reports.toList();
    final String? error = controller.state.error.value;
    final bool loading = controller.state.isLoading.value;

    if (reports.isEmpty && loading) {
      return const <Widget>[
        Padding(
          padding: EdgeInsets.only(top: 80),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (reports.isEmpty && error != null) {
      return <Widget>[
        const SizedBox(height: 60),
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
    if (reports.isEmpty) return <Widget>[_empty()];

    return <Widget>[
      if (error != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Semantics(
            liveRegion: true,
            child: Text('Шинэчилж чадсангүй: $error', style: const TextStyle(color: AppColors.sosText, fontSize: 13)),
          ),
        ),
      for (final Report r in reports) MyReportTile(report: r, onTap: () => MyReportsPages.openReport(r)),
    ];
  }

  Widget _empty() {
    return Padding(
      padding: const EdgeInsets.only(top: 60),
      child: Column(
        children: <Widget>[
          const Icon(Icons.assignment_outlined, size: 56, color: AppColors.hint),
          const SizedBox(height: 14),
          const Text(
            'Та одоогоор хүсэлт илгээгээгүй байна',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          const Text(
            'Илгээсэн гомдол энд харагдаж, явц нь шинэчлэгдэнэ.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
          const SizedBox(height: 18),
          OutlinedButton(onPressed: MyReportsPages.openComplaint, child: const Text('Гомдол гаргах')),
        ],
      ),
    );
  }
}
