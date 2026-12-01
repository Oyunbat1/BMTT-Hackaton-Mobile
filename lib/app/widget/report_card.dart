import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../model/report_model.dart';
import '../theme/app_theme.dart';

class ReportCard extends StatelessWidget {
  const ReportCard({super.key, required this.report, this.onTap, this.showStudent = false});

  final Report report;
  final VoidCallback? onTap;

  /// Staff view: show student name (or "anonymous") and the preview text.
  final bool showStudent;

  static final DateFormat _date = DateFormat('yyyy.MM.dd HH:mm');

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Text(report.refCode, style: text.labelLarge),
                  const Spacer(),
                  StatusChip(status: report.status, label: report.statusLabel),
                ],
              ),
              const SizedBox(height: 8),
              Text('${report.categoryLabel} · ${report.levelLabel}', style: text.titleSmall),
              if (showStudent) ...<Widget>[
                const SizedBox(height: 4),
                Text(
                  report.studentName ?? 'Нэрээ нууцалсан',
                  style: text.bodySmall?.copyWith(
                    fontStyle: report.studentName == null ? FontStyle.italic : null,
                  ),
                ),
              ],
              if (showStudent && report.preview != null) ...<Widget>[
                const SizedBox(height: 6),
                Text(report.preview!, maxLines: 2, overflow: TextOverflow.ellipsis, style: text.bodyMedium),
              ],
              const SizedBox(height: 6),
              Text(_date.format(report.updatedAt), style: text.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status, required this.label});

  final String status;
  final String label;

  Color get _color => switch (status) {
        'NEW' => AppColors.sos,
        'SEEN' || 'IN_PROGRESS' => AppColors.warning,
        'RESOLVED' || 'CLOSED' => AppColors.success,
        _ => Colors.grey,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: TextStyle(color: _color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}
