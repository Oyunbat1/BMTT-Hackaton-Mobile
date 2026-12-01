import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/model/report_model.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widget/emergency_call_bar.dart';
import '../../../app/widget/report_card.dart';
import '../logic/student_home_logic.dart';
import '../suite/student_home_pages.dart';

class StudentHomeView extends GetView<StudentHomeLogic> {
  const StudentHomeView({super.key});

  Future<void> _logout() async {
    await controller.logout();
    StudentHomePages.goLogin();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(
        title: Text('Сайн уу, ${controller.user?.name ?? ''}'),
        actions: <Widget>[
          IconButton(onPressed: _logout, tooltip: 'Гарах', icon: const Icon(Icons.logout)),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.loadReports,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            _SosButton(onPressed: StudentHomePages.openSosCreate),
            const SizedBox(height: 12),
            Text(
              'Сургууль, Боловсролын газар эсвэл Яаманд шууд мэдэгдэж болно. Нэрээ нууцалж ч болно.',
              textAlign: TextAlign.center,
              style: text.bodySmall,
            ),
            const SizedBox(height: 20),
            const EmergencyCallBar(),
            const SizedBox(height: 28),
            Text('Миний мэдэгдлүүд', style: text.titleMedium),
            const SizedBox(height: 8),
            Obx(() => _ReportList(
                  reports: controller.state.reports.toList(),
                  isLoading: controller.state.isLoading.value,
                  error: controller.state.error.value,
                  onRetry: controller.loadReports,
                )),
          ],
        ),
      ),
    );
  }
}

class _SosButton extends StatelessWidget {
  const _SosButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 180,
        height: 180,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            shape: const CircleBorder(),
            backgroundColor: AppColors.sos,
            foregroundColor: Colors.white,
            elevation: 8,
          ),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text('SOS', style: TextStyle(fontSize: 44, fontWeight: FontWeight.w900)),
              Text('Мэдэгдэх', style: TextStyle(fontSize: 16)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReportList extends StatelessWidget {
  const _ReportList({required this.reports, required this.isLoading, required this.error, required this.onRetry});

  final List<Report> reports;
  final bool isLoading;
  final String? error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    if (isLoading && reports.isEmpty) {
      return const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()));
    }
    if (error != null && reports.isEmpty) {
      return Column(
        children: <Widget>[
          Text(error!, textAlign: TextAlign.center),
          TextButton(onPressed: onRetry, child: const Text('Дахин оролдох')),
        ],
      );
    }
    if (reports.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Text('Одоогоор мэдэгдэл алга', textAlign: TextAlign.center),
      );
    }
    return Column(
      children: reports
          .map((Report r) => ReportCard(report: r, onTap: () => StudentHomePages.openReport(r)))
          .toList(),
    );
  }
}
