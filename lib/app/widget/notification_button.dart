import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../routes/app_routes.dart';
import '../service/notification_service.dart';
import '../theme/app_theme.dart';

/// The bell in every header. Shows how many notifications are unseen and opens the list.
class NotificationButton extends StatelessWidget {
  const NotificationButton({super.key, this.onGradient = false, this.plain = false, this.round = false});

  /// On the blue header: white icon on a translucent button.
  final bool onGradient;

  /// No box around it, for app bars.
  final bool plain;

  /// A 44 px frosted circle, for the new home headers.
  final bool round;

  @override
  Widget build(BuildContext context) {
    final NotificationService service = Get.find<NotificationService>();
    return Obx(() {
      final int unread = service.unread;
      return IconButton(
        onPressed: () => Get.toNamed<void>(Routes.notifications),
        tooltip: unread > 0 ? 'Мэдэгдэл, $unread шинэ' : 'Мэдэгдэл',
        icon: Badge(
          isLabelVisible: unread > 0,
          label: Text(unread > 99 ? '99+' : '$unread'),
          backgroundColor: AppColors.sos,
          child: const Icon(Icons.notifications_none_rounded, size: 22),
        ),
        style: plain
            ? null
            : round
            ? IconButton.styleFrom(
                fixedSize: const Size(44, 44),
                foregroundColor: const Color(0xFF101B40),
                backgroundColor: Colors.white.withValues(alpha: 0.7),
                side: BorderSide(color: Colors.white.withValues(alpha: 0.9)),
                shape: const CircleBorder(),
                shadowColor: const Color(0x12101B40),
                elevation: 3,
              )
            : IconButton.styleFrom(
                foregroundColor: onGradient ? Colors.white : AppColors.text,
                backgroundColor: onGradient ? Colors.white24 : Colors.white,
                side: BorderSide(color: onGradient ? Colors.white30 : AppColors.border),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
      );
    });
  }
}
