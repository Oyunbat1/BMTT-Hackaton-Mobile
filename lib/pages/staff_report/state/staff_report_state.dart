import 'package:get/get.dart';

import '../../../app/model/report_model.dart';

class StaffReportState {
  final Rxn<Report> report = Rxn<Report>();
  final RxList<ReportEvent> timeline = <ReportEvent>[].obs;
  final RxList<ReportAttachment> attachments = <ReportAttachment>[].obs;
  final RxList<ReportMessage> messages = <ReportMessage>[].obs;

  /// The other side is typing in the chat (from the 3-second chat check).
  final RxBool otherTyping = false.obs;

  final RxBool isLoading = false.obs;
  final RxnString error = RxnString();

  final RxBool isSending = false.obs;
  final RxnString sendError = RxnString();

  /// The action running right now ('IN_PROGRESS', 'RESOLVED', 'REJECTED' or 'ESCALATE'), so only
  /// its button spins and the others are disabled.
  final RxnString busyAction = RxnString();
  final RxnString actionError = RxnString();
}
