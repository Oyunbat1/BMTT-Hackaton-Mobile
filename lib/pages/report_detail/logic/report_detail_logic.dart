import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../app/model/report_model.dart';
import '../../../app/service/api_client.dart';
import '../../../app/service/notification_service.dart';
import '../../../app/service/report_service.dart';
import '../../../app/widget/chat_scroll.dart';
import '../state/report_detail_state.dart';

class ReportDetailLogic extends GetxController {
  /// SOS_MESSAGE.BODY holds 4000 bytes; 1000 characters is the safe limit even if all are emoji.
  static const int maxMessage = 1000;

  final ReportDetailState state = ReportDetailState();
  final ReportService _reports = Get.find<ReportService>();
  final TextEditingController draft = TextEditingController();
  Timer? _live;
  late final ChatScroll scroll = ChatScroll(state.messages, state.otherTyping);
  DateTime _lastTypingPing = DateTime(2000);

  /// From the route /student/report/:id
  late final int? reportId = int.tryParse(Get.parameters['id'] ?? '');

  /// A closed report takes no more messages (the server answers 409).
  bool get canWrite => state.report.value != null && state.report.value!.status != 'CLOSED';

  @override
  void onInit() {
    super.onInit();
    load();
    draft.addListener(_pingTyping);
    final int? id = reportId;
    if (id != null) {
      _live = _reports.watchMessages(
        id,
        state.messages,
        otherTyping: state.otherTyping,
        paused: () => state.isLoading.value || state.isSending.value,
      );
    }
  }

  @override
  void onClose() {
    _live?.cancel();
    scroll.dispose();
    draft.dispose();
    super.onClose();
  }

  Future<void> load() async {
    final int? id = reportId;
    if (id == null) {
      state.error.value = 'Хүсэлт олдсонгүй';
      return;
    }
    if (state.isLoading.value) return;
    state.isLoading.value = true;
    state.error.value = null;
    try {
      final (ReportDetail detail, List<ReportMessage> messages) = await (
        _reports.detail(id),
        _reports.messages(id),
      ).wait;
      state.report.value = detail.report;
      state.timeline.assignAll(detail.timeline);
      state.attachments.assignAll(detail.attachments);
      state.messages.assignAll(messages);
      Get.find<NotificationService>().markReportRead(id);
    } on ApiException catch (e) {
      state.error.value = e.message;
    } finally {
      state.isLoading.value = false;
    }
  }

  void react(ReportMessage message, String emoji) {
    final int? id = reportId;
    if (id != null) _reports.react(id, message, emoji, state.messages);
  }

  /// Tells the other side "typing", at most every 3 s while there is text.
  void _pingTyping() {
    final int? id = reportId;
    if (id == null || draft.text.trim().isEmpty || !canWrite) return;
    final DateTime now = DateTime.now();
    if (now.difference(_lastTypingPing) < const Duration(seconds: 3)) return;
    _lastTypingPing = now;
    _reports.sendTyping(id);
  }

  Future<void> send() async {
    final int? id = reportId;
    final String text = draft.text.trim();
    if (id == null || text.isEmpty || state.isSending.value) return;
    state.isSending.value = true;
    state.sendError.value = null;
    try {
      await _reports.sendMessage(id, text);
      draft.clear();
      _lastTypingPing = DateTime(2000);
      state.messages.assignAll(await _reports.messages(id));
      scroll.toBottom();
    } on ApiException catch (e) {
      state.sendError.value = e.message;
    } finally {
      state.isSending.value = false;
    }
  }

  /// The student confirms the problem is solved. The server only allows it after RESOLVED.
  Future<void> confirmSolved() async {
    final int? id = reportId;
    if (id == null || state.isClosing.value) return;
    state.isClosing.value = true;
    state.sendError.value = null;
    try {
      await _reports.close(id);
      state.isClosing.value = false;
      await load();
    } on ApiException catch (e) {
      state.sendError.value = e.message;
    } finally {
      state.isClosing.value = false;
    }
  }
}
