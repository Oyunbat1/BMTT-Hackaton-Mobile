import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../app/model/report_model.dart';
import '../../../app/service/api_client.dart';
import '../../../app/service/notification_service.dart';
import '../../../app/service/report_service.dart';
import '../../../app/widget/chat_scroll.dart';
import '../state/staff_report_state.dart';

/// One report as school, BEG or Ministry staff see it. The server decides what each may do
/// (`canAct`: only the level currently holding the report); opening a NEW one marks it SEEN.
class StaffReportLogic extends GetxController {
  /// SOS_MESSAGE.BODY holds 4000 bytes; 1000 characters is safe even if all are emoji.
  static const int maxMessage = 1000;

  final StaffReportState state = StaffReportState();
  final ReportService _reports = Get.find<ReportService>();
  final TextEditingController draft = TextEditingController();
  Timer? _live;
  late final ChatScroll scroll = ChatScroll(state.messages, state.otherTyping);
  DateTime _lastTypingPing = DateTime(2000);

  /// From the route /staff/report/:id
  late final int? reportId = int.tryParse(Get.parameters['id'] ?? '');

  bool get canAct => state.report.value?.canAct ?? false;

  bool get canWrite => canAct && state.report.value!.status != 'CLOSED';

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

  Future<void> setStatus(String status, {String? note}) =>
      _run(status, (int id) => _reports.setStatus(id, status, note: note));

  Future<void> escalate({String? note}) => _run('ESCALATE', (int id) => _reports.escalate(id, note: note));

  /// Runs one action, then reloads so the status, timeline and buttons match the server.
  Future<void> _run(String action, Future<void> Function(int id) call) async {
    final int? id = reportId;
    if (id == null || state.busyAction.value != null) return;
    state.busyAction.value = action;
    state.actionError.value = null;
    try {
      await call(id);
      await load();
    } on ApiException catch (e) {
      state.actionError.value = e.message;
    } finally {
      state.busyAction.value = null;
    }
  }
}
