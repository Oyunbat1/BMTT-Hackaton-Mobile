import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/model/notification_model.dart';
import '../../../app/model/user_model.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widget/status_chip.dart';

/// One notification. Unseen ones have a tinted background, a dot and the "Үзээгүй" chip;
/// seen ones are plain with "Үзсэн".
class NotificationTile extends StatelessWidget {
  const NotificationTile({super.key, required this.item, required this.role, required this.read, required this.onTap});

  final AppNotification item;
  final UserRole role;
  final bool read;
  final VoidCallback onTap;

  static final DateFormat _date = DateFormat('yyyy.MM.dd · HH:mm');

  static String _ago(DateTime at) {
    final Duration d = DateTime.now().difference(at);
    if (d.inMinutes < 1) return 'Дөнгөж сая';
    if (d.inMinutes < 60) return '${d.inMinutes} минутын өмнө';
    if (d.inHours < 24) return '${d.inHours} цагийн өмнө';
    return _date.format(at);
  }

  (IconData, Color) get _look {
    if (item.isMessage) return (Icons.chat_bubble_outline_rounded, AppColors.primary);
    return switch (item.action) {
      'CREATED' => (Icons.mark_email_unread_outlined, AppColors.sosText),
      'SEEN' => (Icons.visibility_outlined, AppColors.primary),
      'ESCALATED' => (Icons.arrow_upward_rounded, const Color(0xFF8B5E00)),
      'STATUS' => switch (item.to) {
        'IN_PROGRESS' => (Icons.autorenew_rounded, const Color(0xFF8B5E00)),
        'RESOLVED' || 'CLOSED' => (Icons.check_circle_outline_rounded, const Color(0xFF146C43)),
        'REJECTED' => (Icons.block_rounded, AppColors.sosText),
        _ => (Icons.info_outline_rounded, AppColors.primary),
      },
      _ => (Icons.info_outline_rounded, AppColors.primary),
    };
  }

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Color color) = _look;
    final String title = item.title(role);
    final String? note = item.note?.trim();
    final String when = _ago(item.at);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        label: '${read ? 'Үзсэн' : 'Үзээгүй'}. $title. ${item.refCode}. $when',
        onTap: onTap,
        excludeSemantics: true,
        child: Material(
          color: read ? Colors.white : const Color(0xFFEFF4FF),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(color: read ? AppColors.border : const Color(0xFFCFDDFB)),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
                    child: Icon(icon, color: color, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          title,
                          style: TextStyle(
                            fontSize: 14.5,
                            fontWeight: read ? FontWeight.w600 : FontWeight.w800,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${item.refCode} · ${item.categoryLabel}',
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5),
                        ),
                        if (note != null && note.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 4),
                          Text(
                            note,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, height: 1.35),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Row(
                          children: <Widget>[
                            read
                                ? const StatusChip('Үзсэн', AppColors.textMuted)
                                : const StatusChip('Үзээгүй', AppColors.primary),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(when, style: const TextStyle(color: AppColors.hint, fontSize: 12)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (!read)
                    Container(
                      margin: const EdgeInsets.only(left: 8, top: 4),
                      width: 10,
                      height: 10,
                      decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
