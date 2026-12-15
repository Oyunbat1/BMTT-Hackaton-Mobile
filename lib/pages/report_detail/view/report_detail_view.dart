import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../app/model/report_model.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/widget/app_feedback.dart';
import '../../../app/widget/attachment_widgets.dart';
import '../../../app/widget/status_chip.dart';
import '../../auth/view/login_widgets.dart';
import '../logic/report_detail_logic.dart';
import '../suite/report_detail_pages.dart';
import 'report_detail_widgets.dart';
import '../../../app/widget/load_error.dart';
import '../../../app/widget/skeletons.dart';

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
                const SizedBox(height: 14),
                DetailPanel(
                  title: 'Таны бичсэн',
                  child: Text(report.description ?? '', style: const TextStyle(fontSize: 14, height: 1.45)),
                ),
                if (controller.state.attachments.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 14),
                  DetailPanel(title: 'Хавсралт', child: AttachmentGallery(controller.state.attachments.toList())),
                ],
                const SizedBox(height: 14),
                TimelinePanel(events: controller.state.timeline.toList()),
                if (report.status == 'RESOLVED') ...<Widget>[const SizedBox(height: 14), _solvedCard()],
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
            maxLength: ReportDetailLogic.maxMessage,
          ),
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
              StatusChip.status(report.studentStatusLabel, report.status),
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
}
