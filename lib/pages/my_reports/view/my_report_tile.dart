import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/model/report_model.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widget/status_chip.dart';

/// One of the student's own reports in the list.
class MyReportTile extends StatelessWidget {
  const MyReportTile({super.key, required this.report, required this.onTap});

  final Report report;
  final VoidCallback onTap;

  static final DateFormat _date = DateFormat('yyyy.MM.dd · HH:mm');

  @override
  Widget build(BuildContext context) {
    final String? preview = report.preview?.trim();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        button: true,
        label:
            '${report.categoryLabel}. ${report.studentStatusLabel}. Одоо: ${report.levelLabel}. '
            'Дугаар ${report.refCode}',
        onTap: onTap,
        excludeSemantics: true,
        child: Material(
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: AppColors.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          '${report.refCode}  ·  ${_date.format(report.createdAt)}',
                          style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
                        ),
                        const SizedBox(height: 4),
                        Text(report.categoryLabel, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                        if (preview != null && preview.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 4),
                          Text(
                            preview,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.35),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: <Widget>[
                            StatusChip(report.studentStatusLabel, StatusChip.statusColor(report.status)),
                            StatusChip('Одоо: ${report.levelLabel}', AppColors.primary),
                            if (report.isAnonymous) const StatusChip('Нууцалсан', AppColors.textMuted),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: AppColors.hint),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
