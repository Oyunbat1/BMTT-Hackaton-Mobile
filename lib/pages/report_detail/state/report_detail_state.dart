import 'package:get/get.dart';

import '../../../app/model/report_model.dart';

class ReportDetailState {
  final Rxn<Report> report = Rxn<Report>();
  final RxList<ReportEvent> timeline = <ReportEvent>[].obs;
  final RxList<ReportMessage> messages = <ReportMessage>[].obs;

  final RxBool isLoading = false.obs;
  final RxnString error = RxnString();

  final RxBool isSending = false.obs;
  final RxnString sendError = RxnString();

  final RxBool isClosing = false.obs;
}
