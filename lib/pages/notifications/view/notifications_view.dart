import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/model/notification_model.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widget/app_feedback.dart';
import '../logic/notifications_logic.dart';
import '../suite/notifications_pages.dart';
import 'notification_tile.dart';

/// "Мэдэгдэл": what happened on the reports this user can see, with seen / unseen for each.
/// The same screen serves the student, school, BEG and Ministry; the server decides what each gets.
class NotificationsView extends GetView<NotificationsLogic> {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        title: const Text('Мэдэгдэл', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        leading: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: IconButton(
            tooltip: 'Буцах',
            onPressed: NotificationsPages.back,
            icon: const Icon(Icons.arrow_back_rounded),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              side: const BorderSide(color: AppColors.border),
            ),
          ),
        ),
        actions: <Widget>[
          Obx(
            () => TextButton(
              onPressed: controller.service.unread > 0 ? controller.markAllRead : null,
              child: const Text('Бүгдийг уншсан'),
            ),
          ),
        ],
      ),
      body: AppFeedback.frame(
        RefreshIndicator(
          onRefresh: controller.reload,
          child: Obx(
            () => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              children: _children(),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _children() {
    final List<AppNotification> items = controller.service.items.toList();
    final String? error = controller.service.error.value;
    final bool loading = controller.service.isLoading.value;

    if (items.isEmpty && loading) {
      return const <Widget>[
        Padding(
          padding: EdgeInsets.only(top: 80),
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (items.isEmpty && error != null) {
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
          child: TextButton(onPressed: controller.reload, child: const Text('Дахин оролдох')),
        ),
      ];
    }
    if (items.isEmpty) return <Widget>[_empty()];

    return <Widget>[
      if (error != null)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Semantics(
            liveRegion: true,
            child: Text('Шинэчилж чадсангүй: $error', style: const TextStyle(color: AppColors.sosText, fontSize: 13)),
          ),
        ),
      for (final AppNotification n in items)
        NotificationTile(
          item: n,
          role: controller.role,
          read: controller.service.isRead(n),
          onTap: () => controller.open(n),
        ),
    ];
  }

  Widget _empty() {
    return const Padding(
      padding: EdgeInsets.only(top: 80),
      child: Column(
        children: <Widget>[
          Icon(Icons.notifications_none_rounded, size: 56, color: AppColors.hint),
          SizedBox(height: 14),
          Text('Мэдэгдэл алга', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          SizedBox(height: 6),
          Text(
            'Хүсэлт дээр шинэ үйлдэл гарвал энд харагдана.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textMuted, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
