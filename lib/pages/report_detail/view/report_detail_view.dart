import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../app/model/report_model.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widget/app_feedback.dart';
import '../../../app/widget/status_chip.dart';
import '../../auth/view/login_widgets.dart';
import '../logic/report_detail_logic.dart';
import '../suite/report_detail_pages.dart';
import 'report_detail_widgets.dart';

/// One report: where it stands, its history, and the conversation with whoever handles it.
class ReportDetailView extends GetView<ReportDetailLogic> {
  const ReportDetailView({super.key});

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
            onPressed: ReportDetailPages.back,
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
          padding: const EdgeInsets.all(32),
          children: <Widget>[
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
              child: TextButton(onPressed: controller.load, child: const Text('Дахин оролдох')),
            ),
          ],
        );
      }
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: <Widget>[
        Expanded(
          child: RefreshIndicator(
            onRefresh: controller.load,
            child: ListView(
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
                const SizedBox(height: 14),
                DetailPanel(
                  title: 'Таны бичсэн',
                  child: Text(report.description ?? '', style: const TextStyle(fontSize: 14, height: 1.45)),
                ),
                const SizedBox(height: 14),
                _timeline(),
                if (report.status == 'RESOLVED') ...<Widget>[const SizedBox(height: 14), _solvedCard()],
                const SizedBox(height: 14),
                _conversation(),
              ],
            ),
          ),
        ),
        if (controller.canWrite) _composer(),
      ],
    );
  }

  Widget _summary(Report report) {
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
              StatusChip(report.studentStatusLabel, StatusChip.statusColor(report.status)),
              StatusChip('Одоо: ${report.levelLabel}', AppColors.primary),
            ],
          ),
          const SizedBox(height: 6),
          InfoLine('Төрөл', report.categoryLabel),
          InfoLine('Илгээсэн', _date.format(report.createdAt)),
          InfoLine('Хүлээн авсан түвшин', Report.levelLabels[report.entryLevel] ?? report.entryLevel),
          InfoLine('Нэр', report.isAnonymous ? 'Нууцалсан' : 'Нэртэй'),
        ],
      ),
    );
  }

  Widget _timeline() {
    final List<ReportEvent> events = controller.state.timeline.toList();
    return DetailPanel(
      title: 'Явц',
      child: Column(
        children: <Widget>[
          for (int i = 0; i < events.length; i++) TimelineStep(event: events[i], isLast: i == events.length - 1),
        ],
      ),
    );
  }

  Widget _solvedCard() {
    return DetailPanel(
      title: 'Асуудал шийдэгдсэн үү?',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text(
            'Хэрэв асуудал үнэхээр шийдэгдсэн бол баталгаажуулна уу. Баталгаажуулсны дараа мессеж бичих боломжгүй.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 13, height: 1.4),
          ),
          const SizedBox(height: 12),
          Obx(
            () => GradientButton(
              label: 'Шийдэгдсэн гэж баталгаажуулах',
              busy: controller.state.isClosing.value,
              onPressed: _confirmSolved,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmSolved() async {
    final bool? yes = await Get.dialog<bool>(
      AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Баталгаажуулах уу?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        content: const Text('Хүсэлт хаагдах бөгөөд дахин нээх боломжгүй.'),
        actions: <Widget>[
          TextButton(onPressed: () => Get.back<bool>(result: false), child: const Text('Буцах')),
          TextButton(onPressed: () => Get.back<bool>(result: true), child: const Text('Баталгаажуулах')),
        ],
      ),
    );
    if (yes == true) await controller.confirmSolved();
  }

  Widget _conversation() {
    final List<ReportMessage> messages = controller.state.messages.toList();
    return DetailPanel(
      title: 'Харилцан яриа',
      child: messages.isEmpty
          ? const Text('Одоогоор мессеж алга.', style: TextStyle(color: AppColors.textMuted, fontSize: 13))
          : Column(children: <Widget>[for (final ReportMessage m in messages) MessageBubble(message: m)]),
    );
  }

  Widget _composer() {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Obx(() {
                final String? error = controller.state.sendError.value;
                if (error == null) return const SizedBox.shrink();
                return Semantics(
                  liveRegion: true,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(error, style: const TextStyle(color: AppColors.sosText, fontSize: 13)),
                  ),
                );
              }),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Expanded(
                    child: Semantics(
                      textField: true,
                      label: 'Мессеж бичих',
                      child: TextField(
                        controller: controller.draft,
                        minLines: 1,
                        maxLines: 4,
                        maxLength: ReportDetailLogic.maxMessage,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText: 'Мессеж бичих...',
                          hintStyle: const TextStyle(color: AppColors.hint, fontSize: 14),
                          counterText: '',
                          filled: true,
                          fillColor: AppColors.background,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          enabledBorder: _border(AppColors.border),
                          focusedBorder: _border(AppColors.primaryLight),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Obx(
                    () => IconButton.filled(
                      tooltip: 'Илгээх',
                      onPressed: controller.state.isSending.value ? null : controller.send,
                      icon: controller.state.isSending.value
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Icon(Icons.send_rounded, size: 20),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(22),
    borderSide: BorderSide(color: color),
  );
}
