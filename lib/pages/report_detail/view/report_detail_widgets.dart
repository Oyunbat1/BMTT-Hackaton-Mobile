import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../app/model/report_model.dart';
import '../../../app/theme/app_theme.dart';

final DateFormat _time = DateFormat('yyyy.MM.dd · HH:mm');

/// White rounded section with an optional heading.
class DetailPanel extends StatelessWidget {
  const DetailPanel({super.key, required this.child, this.title});

  final String? title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (title != null) ...<Widget>[
            Semantics(
              header: true,
              child: Text(title!, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 12),
          ],
          child,
        ],
      ),
    );
  }
}

/// "label ........ value" row.
class InfoLine extends StatelessWidget {
  const InfoLine(this.label, this.value, {super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: MergeSemantics(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Text(label, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One step of the report's history, with a dot on a vertical line.
class TimelineStep extends StatelessWidget {
  const TimelineStep({super.key, required this.event, required this.isLast});

  final ReportEvent event;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final String? note = event.note?.trim();
    return MergeSemantics(
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SizedBox(
              width: 22,
              child: Column(
                children: <Widget>[
                  const SizedBox(height: 4),
                  Container(
                    width: 12,
                    height: 12,
                    decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                  ),
                  if (!isLast) Expanded(child: Container(width: 2, color: AppColors.border)),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(event.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                    Text(_time.format(event.at), style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                    if (note != null && note.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(note, style: const TextStyle(fontSize: 13, height: 1.35)),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A chat message: the student's on the right in blue, staff on the left.
class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.message});

  final ReportMessage message;

  @override
  Widget build(BuildContext context) {
    final bool mine = message.isMine;
    return Semantics(
      label: '${message.senderLabel}: ${message.body}. ${_time.format(message.createdAt)}',
      excludeSemantics: true,
      child: Align(
        alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          constraints: const BoxConstraints(maxWidth: 300),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: mine ? AppColors.primary : const Color(0xFFF1F4FA),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(mine ? 18 : 4),
              bottomRight: Radius.circular(mine ? 4 : 18),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                message.senderLabel,
                style: TextStyle(
                  color: mine ? Colors.white70 : AppColors.textMuted,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                message.body,
                style: TextStyle(color: mine ? Colors.white : AppColors.text, fontSize: 14, height: 1.35),
              ),
              const SizedBox(height: 4),
              Text(
                _time.format(message.createdAt),
                style: TextStyle(color: mine ? Colors.white70 : AppColors.hint, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
