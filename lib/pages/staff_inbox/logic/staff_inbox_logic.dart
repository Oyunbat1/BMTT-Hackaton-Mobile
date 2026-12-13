import 'package:get/get.dart';

import '../../../app/model/report_model.dart';
import '../../../app/service/api_client.dart';
import '../../../app/service/report_service.dart';
import '../state/staff_inbox_state.dart';

/// School inbox. The server returns only reports this school may see (never ones a student
/// sent past the school), so there is no role filtering here.
class StaffInboxLogic extends GetxController {
  final StaffInboxState state = StaffInboxState();
  final ReportService _reports = Get.find<ReportService>();

  @override
  void onInit() {
    super.onInit();
    final Object? start = Get.arguments;
    if (start is InboxFilter) state.filter.value = start;
    load();
  }

  Future<void> load() async {
    if (state.isLoading.value) return;
    state.isLoading.value = true;
    state.error.value = null;
    try {
      state.reports.assignAll(await _reports.list());
    } on ApiException catch (e) {
      state.error.value = e.message;
    } on TypeError {
      // The server sent a field this version does not understand: say so instead of loading forever.
      state.error.value = 'Мэдээллийг уншиж чадсангүй. Аппаа шинэчилнэ үү.';
    } finally {
      state.isLoading.value = false;
    }
  }

  List<Report> get shown => state.reports.where(state.filter.value.matches).toList();

  int count(InboxFilter filter) => state.reports.where(filter.matches).length;

  void setFilter(InboxFilter filter) => state.filter.value = filter;
}
