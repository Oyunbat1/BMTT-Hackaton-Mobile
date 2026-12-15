import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/model/report_model.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widget/app_feedback.dart';
import '../../../app/widget/attachment_widgets.dart';
import '../../../app/widget/status_chip.dart';
import '../../report_detail/view/report_detail_widgets.dart';
import '../logic/staff_report_logic.dart';
import '../suite/staff_report_pages.dart';
import '../../../app/widget/load_error.dart';
import '../../../app/widget/skeletons.dart';

enum _Kind { primary, secondary, danger }

/// A report as staff see it: who sent it (unless anonymous), what happened, its history,
/// the actions allowed at this level, and the conversation with the student.
class StaffReportView extends GetView<StaffReportLogic> {
  const StaffReportView({super.key});

  static final DateFormat _date = DateFormat('yyyy.MM.dd · HH:mm');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        surfaceTintColor: AppColors.background,
        leading: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: IconButton(
            tooltip: 'Буцах',
            onPressed: StaffReportPages.back,
            icon: const Icon(Icons.arrow_back_rounded),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              side: const BorderSide(color: AppColors.border),
            ),
          ),
        ),
      ),
      body: AppFeedback.frame(Obx(_body)),
    );
  }

  Widget _body() {
    final Report? report = controller.state.report.value;
    final String? error = controller.state.error.value;

    if (report == null) {
      if (error != null) {
        return ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[LoadError(onRetry: controller.load, message: error)],
        );
      }
      return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 16), children: const <Widget>[SkeletonDetail()]);
    }

    return Column(
      children: <Widget>[
        Expanded(
          child: RefreshIndicator(
            onRefresh: controller.load,
            child: ListView(
              controller: controller.scroll.controller,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              children: <Widget>[
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        'Шинэчилж чадсангүй: $error',
                        style: const TextStyle(color: AppColors.sosText, fontSize: 13),
                      ),
                    ),
                  ),
                _summary(report),
                if (report.severity == 'high') ...<Widget>[const SizedBox(height: 14), _criminalAlert()],
                if (!report.canAct) ...<Widget>[const SizedBox(height: 14), _readOnlyNote(report)],
                const SizedBox(height: 14),
                DetailPanel(
                  title: 'Сурагчийн бичсэн',
                  child: Text(report.description ?? '', style: const TextStyle(fontSize: 14, height: 1.45)),
                ),
                if (controller.state.attachments.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 14),
                  DetailPanel(title: 'Хавсралт', child: AttachmentGallery(controller.state.attachments.toList())),
                ],
                const SizedBox(height: 14),
                TimelinePanel(events: controller.state.timeline.toList()),
                if (report.canAct) ...<Widget>[const SizedBox(height: 14), _actions(report)],
                const SizedBox(height: 14),
                ConversationPanel(
                  messages: controller.state.messages.toList(),
                  otherTyping: controller.state.otherTyping.value,
                  onReact: controller.canWrite ? controller.react : null,
                ),
              ],
            ),
          ),
        ),
        if (controller.canWrite)
          MessageComposer(
            draft: controller.draft,
            onSend: controller.send,
            isSending: controller.state.isSending,
            error: controller.state.sendError,
            maxLength: StaffReportLogic.maxMessage,
          ),
      ],
    );
  }

  Widget _summary(Report report) {
    final String location = report.location?.trim() ?? '';
    return DetailPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('Хүсэлтийн дугаар', style: TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
          const SizedBox(height: 2),
          SelectableText(
            report.refCode,
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 24,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: <Widget>[
              StatusChip.status(report.statusLabel, report.status),
              StatusChip('Одоо: ${report.levelLabel}', AppColors.primary),
              if (!report.canAct) const StatusChip('Зөвхөн харах', AppColors.textMuted),
            ],
          ),
          const SizedBox(height: 6),
          InfoLine('Сурагч', report.studentName ?? 'Нэрээ нууцалсан'),
          if (report.studentPhone != null)
            InfoLine(
              'Утас',
              report.studentPhone!,
              onTap: () => launchUrl(Uri(scheme: 'tel', path: report.studentPhone)),
            ),
          InfoLine('Сургууль', report.schoolName),
          InfoLine('Төрөл', report.categoryLabel),
          InfoLine('Ноцтой байдал', report.severityLabel),
          InfoLine('Илгээсэн', _date.format(report.createdAt)),
          InfoLine('Анх хүлээн авсан', Report.levelLabels[report.entryLevel] ?? report.entryLevel),
          // A place can be long, so it gets the full width instead of the right-hand column.
          if (location.isNotEmpty) ...<Widget>[
            const SizedBox(height: 8),
            const Text('Байршил', style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
            const SizedBox(height: 2),
            Text(location, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
          ],
          if (report.latitude != null && report.longitude != null) ...<Widget>[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => launchUrl(
                Uri.parse('https://www.google.com/maps/search/?api=1&query=${report.latitude},${report.longitude}'),
                mode: LaunchMode.externalApplication,
              ),
              icon: const Icon(Icons.location_on_outlined, size: 18),
              label: const Text('Сурагчийн байршлыг газрын зураг дээр харах'),
            ),
          ],
        ],
      ),
    );
  }

  Widget _criminalAlert() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.sosSurface, borderRadius: BorderRadius.circular(16)),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.warning_amber_rounded, color: AppColors.sosText),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Сурагч "гэмт хэргийн шинжтэй байж болзошгүй" гэж тэмдэглэсэн. '
              'Шаардлагатай бол 102 руу мэдэгдэнэ үү.',
              style: TextStyle(color: AppColors.sosText, fontSize: 13.5, fontWeight: FontWeight.w600, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _readOnlyNote(Report report) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: const Color(0xFFF1F4FA), borderRadius: BorderRadius.circular(16)),
      child: Text(
        'Одоо хариуцаж буй түвшин: ${report.levelLabel}. Та зөвхөн харах боломжтой.',
        style: const TextStyle(color: AppColors.textMuted, fontSize: 13.5, height: 1.4),
      ),
    );
  }

  /// Buttons for what this level may do next. The server re-checks every one.
  Widget _actions(Report r) {
    final bool canEscalate = r.currentLevel != 'MINISTRY';
    final List<Widget> buttons = switch (r.status) {
      'NEW' || 'SEEN' => <Widget>[
        _button('Шийдвэрлэж эхлэх', 'IN_PROGRESS', () => controller.setStatus('IN_PROGRESS'), _Kind.primary),
        _button('Шийдвэрлэсэн', 'RESOLVED', _resolve, _Kind.secondary),
        if (canEscalate) _button('Дээд түвшинд шилжүүлэх', 'ESCALATE', _escalate, _Kind.secondary),
        _button('Татгалзах', 'REJECTED', _reject, _Kind.danger),
      ],
      'IN_PROGRESS' => <Widget>[
        _button('Шийдвэрлэсэн', 'RESOLVED', _resolve, _Kind.primary),
        if (canEscalate) _button('Дээд түвшинд шилжүүлэх', 'ESCALATE', _escalate, _Kind.secondary),
        _button('Татгалзах', 'REJECTED', _reject, _Kind.danger),
      ],
      'RESOLVED' || 'REJECTED' => <Widget>[
        _button('Дахин нээх', 'IN_PROGRESS', () => controller.setStatus('IN_PROGRESS'), _Kind.secondary),
      ],
      _ => <Widget>[],
    };
    final String? hint = switch (r.status) {
      'RESOLVED' => 'Сурагч асуудал шийдэгдсэнийг баталгаажуулахыг хүлээж байна.',
      'REJECTED' => 'Татгалзсан. Шаардлагатай бол дахин нээж болно.',
      'CLOSED' => 'Сурагч шийдэгдсэнийг баталгаажуулж хаасан.',
      _ => null,
    };
    final String? error = controller.state.actionError.value;

    return DetailPanel(
      title: 'Үйлдэл',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (hint != null)
            Padding(
              padding: EdgeInsets.only(bottom: buttons.isEmpty ? 0 : 10),
              child: Text(hint, style: const TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.4)),
            ),
          for (final Widget b in buttons) Padding(padding: const EdgeInsets.only(bottom: 8), child: b),
          if (error != null)
            Semantics(
              liveRegion: true,
              child: Text(
                error,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.sosText, fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
    );
  }

  Widget _button(String label, String action, VoidCallback onPressed, _Kind kind) {
    final String? busy = controller.state.busyAction.value;
    final VoidCallback? tap = busy == null ? onPressed : null;
    final Widget child = busy == action
        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
        : Text(label, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700));
    const Size size = Size.fromHeight(48);
    return switch (kind) {
      _Kind.primary => FilledButton(
        onPressed: tap,
        style: FilledButton.styleFrom(minimumSize: size),
        child: child,
      ),
      _Kind.secondary => OutlinedButton(
        onPressed: tap,
        style: OutlinedButton.styleFrom(minimumSize: size),
        child: child,
      ),
      _Kind.danger => TextButton(
        onPressed: tap,
        style: TextButton.styleFrom(minimumSize: size, foregroundColor: AppColors.sosText),
        child: child,
      ),
    };
  }

  Future<void> _resolve() async {
    final String? note = await _askNote(
      title: 'Шийдвэрлэсэн гэж тэмдэглэх үү?',
      hint: 'Юу хийснээ товч бичнэ үү (сонголтоор)',
      message: 'Тэмдэглэл сурагчид харагдана. Сурагч баталгаажуулсны дараа хүсэлт хаагдана.',
      confirm: 'Шийдвэрлэсэн',
    );
    if (note != null) await controller.setStatus('RESOLVED', note: note);
  }

  Future<void> _reject() async {
    final String? note = await _askNote(
      title: 'Татгалзах уу?',
      hint: 'Татгалзсан шалтгаан',
      message: 'Шалтгаан сурагчид харагдана.',
      confirm: 'Татгалзах',
      required: true,
    );
    if (note != null) await controller.setStatus('REJECTED', note: note);
  }

  Future<void> _escalate() async {
    final String? note = await _askNote(
      title: 'Дээд түвшинд шилжүүлэх үү?',
      hint: 'Шилжүүлэх шалтгаан (сонголтоор)',
      message: 'Шилжүүлсний дараа танай түвшин энэ хүсэлтийг зөвхөн харах боломжтой болно.',
      confirm: 'Шилжүүлэх',
    );
    if (note != null) await controller.escalate(note: note);
  }

  /// Confirm dialog with a note box. Returns null when cancelled, otherwise the (maybe empty) note.
  Future<String?> _askNote({
    required String title,
    required String hint,
    required String confirm,
    String? message,
    bool required = false,
  }) {
    final TextEditingController text = TextEditingController();
    String? fieldError;
    return Get.dialog<String>(
      StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) => AlertDialog(
          backgroundColor: Colors.white,
          title: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              if (message != null) ...<Widget>[Text(message), const SizedBox(height: 12)],
              TextField(
                controller: text,
                minLines: 2,
                maxLines: 5,
                maxLength: 1000,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: hint,
                  counterText: '',
                  errorText: fieldError,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(onPressed: () => Get.back<String>(), child: const Text('Буцах')),
            TextButton(
              onPressed: () {
                final String value = text.text.trim();
                if (required && value.isEmpty) {
                  setState(() => fieldError = 'Заавал бичнэ үү');
                  return;
                }
                Get.back<String>(result: value);
              },
              child: Text(confirm),
            ),
          ],
        ),
      ),
    );
  }
}
