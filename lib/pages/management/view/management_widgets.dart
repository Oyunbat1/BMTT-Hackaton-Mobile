import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/model/report_model.dart';
import '../../../app/theme/app_theme.dart';
import '../logic/recurring_issues.dart';

class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(16)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard({super.key, required this.label, required this.value, required this.color});

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              label,
              style: const TextStyle(color: Color(0xFF475569), fontSize: 13, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              '$value',
              style: TextStyle(color: color, fontSize: 28, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}

class RecurringList extends StatelessWidget {
  const RecurringList({super.key, required this.data, required this.total});

  final RecurringIssues data;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (data.groups.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Text(
              'Харуулах хэмжээний давтагдсан бүлэг алга',
              style: TextStyle(color: AppColors.textMuted, fontSize: 13),
            ),
          ),
        for (final MapEntry<String, int> group in data.groups) ...<Widget>[
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(group.key, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
              ),
              Text(
                '${group.value} тохиолдол',
                style: const TextStyle(color: AppColors.primary, fontSize: 13, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: group.value / total,
            semanticsLabel: group.key,
            semanticsValue: '${group.value} тохиолдол',
            minHeight: 7,
            borderRadius: BorderRadius.circular(4),
            backgroundColor: const Color(0xFFEEF1F6),
          ),
        ],
        if (data.hiddenGroups > 0) ...<Widget>[
          const SizedBox(height: 12),
          Text(
            'Нууцлалын хамгаалалт: $minGroupSize-аас доош тохиолдолтой ${data.hiddenGroups} бүлгийн задаргааг '
            'хүүхэд танигдахаас сэргийлж нуусан.',
            style: const TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
        ],
      ],
    );
  }
}

/// One report in the oversight list. Deliberately shows no student name or description.
class ReportTile extends StatelessWidget {
  const ReportTile({super.key, required this.report, required this.onTap});

  final Report report;
  final VoidCallback onTap;

  static final DateFormat _date = DateFormat('yyyy.MM.dd · HH:mm');

  Color get _statusColor => switch (report.status) {
    'NEW' => AppColors.sosText,
    'SEEN' || 'IN_PROGRESS' => const Color(0xFF8B5E00),
    'RESOLVED' || 'CLOSED' => const Color(0xFF146C43),
    _ => AppColors.textMuted,
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Semantics(
        button: true,
        label:
            '${report.categoryLabel}. ${report.statusLabel}. Түвшин: ${report.levelLabel}${report.canAct ? '' : '. Зөвхөн харах'}',
        onTap: onTap,
        excludeSemantics: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Panel(
            padding: const EdgeInsets.all(14),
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
                      Text(report.categoryLabel, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text(report.schoolName, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: <Widget>[
                          _chip(report.statusLabel, _statusColor),
                          _chip('Түвшин: ${report.levelLabel}', AppColors.primary),
                          if (!report.canAct) _chip('Зөвхөн харах', AppColors.textMuted),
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
    );
  }

  Widget _chip(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
    decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
    child: Text(
      text,
      style: TextStyle(color: color, fontSize: 11.5, fontWeight: FontWeight.w700),
    ),
  );
}
