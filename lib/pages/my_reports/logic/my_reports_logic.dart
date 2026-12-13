import 'package:get/get.dart';

import '../../../app/service/api_client.dart';
import '../../../app/service/report_service.dart';
import '../state/my_reports_state.dart';

class MyReportsLogic extends GetxController {
  final MyReportsState state = MyReportsState();
  final ReportService _reports = Get.find<ReportService>();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  /// Safe to call often (tab select, pull to refresh): a load already running is not repeated.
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
}
