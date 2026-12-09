import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/model/report_model.dart';
import '../../../app/model/user_model.dart';
import '../../../app/service/report_service.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widget/hearme_art.dart';
import '../../../app/widget/logout_dialog.dart';
import '../../../app/widget/notification_button.dart';
import '../logic/management_logic.dart';
import '../state/management_state.dart';
import '../suite/management_pages.dart';
import 'management_widgets.dart';
import '../../../app/widget/load_error.dart';
import '../../../app/widget/skeletons.dart';

class ManagementView extends GetView<ManagementLogic> {
  const ManagementView({super.key});

  Future<void> _logout(BuildContext context) async {
    if (!await confirmLogout(context)) return;
    await controller.logout();
    ManagementPages.goLogin();
  }

  @override
  Widget build(BuildContext context) {
    final AppUser? user = controller.user;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        titleSpacing: 16,
        title: Row(
          children: <Widget>[
            const BrandLogo(size: 34),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text('Удирдлагын хяналт', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                  Text(
                    '${user?.role.label ?? ''} · ${user?.name ?? ''}',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: <Widget>[
          const NotificationButton(plain: true),
          IconButton(onPressed: controller.load, tooltip: 'Шинэчлэх', icon: const Icon(Icons.refresh_rounded)),
          IconButton(onPressed: () => _logout(context), tooltip: 'Гарах', icon: const Icon(Icons.logout_rounded)),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: RefreshIndicator(onRefresh: controller.load, child: Obx(_content)),
        ),
      ),
    );
  }

  Widget _content() {
    final String? error = controller.state.error.value;
    final bool loading = controller.state.isLoading.value;
    final int total = controller.state.reports.length;

    // Never show zeros while loading or after a failure: that would read as "no reports".
    if (total == 0 && (loading || error != null)) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          if (loading)
            const SkeletonList(count: 5, label: 'Хяналтын самбар ачаалж байна')
          else
            LoadError(onRetry: controller.load, message: error),
        ],
      );
    }

    final List<Report> shown = controller.filtered;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        const Text('Хяналтын самбар', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        const Text(
          'Танай түвшинд харагдах мэдэгдлүүдийн нэгдсэн хяналт',
          style: TextStyle(color: AppColors.textMuted, fontSize: 13),
        ),
        if (error != null) ...<Widget>[
          const SizedBox(height: 10),
          Text('Шинэчилж чадсангүй: $error', style: const TextStyle(color: AppColors.sosText, fontSize: 13)),
        ],
        if (total >= ReportService.listLimit) ...<Widget>[
          const SizedBox(height: 10),
          const Text(
            'Анхаар: зөвхөн сүүлийн ${ReportService.listLimit} мэдэгдлийг тооцсон.',
            style: TextStyle(color: AppColors.sosText, fontSize: 13),
          ),
        ],
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints box) {
            final int columns = box.maxWidth >= 760 ? 4 : 2;
            final double width = (box.maxWidth - 10 * (columns - 1)) / columns;
            final List<Widget> cards = <Widget>[
              StatCard(label: 'Нийт', value: total, color: AppColors.text),
              StatCard(label: 'Шинэ', value: controller.count(StatusGroup.fresh), color: AppColors.primary),
              StatCard(label: 'Хянаж буй', value: controller.count(StatusGroup.reviewing), color: AppColors.text),
              StatCard(
                label: 'Шийдвэрлэсэн',
                value: controller.count(StatusGroup.done),
                color: const Color(0xFF146C43),
              ),
            ];
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: cards.map((Widget c) => SizedBox(width: width, child: c)).toList(),
            );
          },
        ),
        const SizedBox(height: 14),
        Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Давтагдаж буй асуудал', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
              Text(
                'Нийт $total мэдэгдлийн нэгтгэл (хувийн мэдээлэлгүй)',
                style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: Breakdown.values
                    .map(
                      (Breakdown b) => ChoiceChip(
                        label: Text(b.label),
                        selected: controller.state.breakdown.value == b,
                        onSelected: (_) => controller.setBreakdown(b),
                      ),
                    )
                    .toList(),
              ),
              RecurringList(data: controller.recurring, total: total),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: StatusGroup.values
              .map(
                (StatusGroup g) => ChoiceChip(
                  label: Text(g.label),
                  selected: controller.state.filter.value == g,
                  onSelected: (_) => controller.setFilter(g),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 12),
        if (shown.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text('Мэдэгдэл алга', textAlign: TextAlign.center),
          ),
        for (final Report r in shown)
          ReportTile(
            report: r,
            onTap: () async {
              await ManagementPages.openReport(r);
              controller.load();
            },
          ),
      ],
    );
  }
}
