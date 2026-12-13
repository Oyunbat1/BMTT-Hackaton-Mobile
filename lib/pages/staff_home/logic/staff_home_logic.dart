import 'package:get/get.dart';

import '../../../app/model/report_model.dart';
import '../../../app/model/user_model.dart';
import '../../../app/service/api_client.dart';
import '../../../app/service/auth_service.dart';
import '../../../app/service/report_service.dart';
import '../../staff_inbox/state/staff_inbox_state.dart';
import '../state/staff_home_state.dart';
import '../suite/staff_home_pages.dart';

class StaffHomeLogic extends GetxController {
  final StaffHomeState state = StaffHomeState();
  final AuthService _auth = Get.find<AuthService>();
  final ReportService _reports = Get.find<ReportService>();

  AppUser? get user => _auth.user.value;

  @override
  void onInit() {
    super.onInit();
    loadCounts();
  }

  /// Real numbers for the home card, from the same list the inbox shows.
  Future<void> loadCounts() async {
    if (state.isLoading.value) return;
    state.isLoading.value = true;
    state.error.value = null;
    try {
      final List<Report> reports = await _reports.list();
      state.totalCount.value = reports.length;
      state.newCount.value = reports.where((Report r) => r.status == 'NEW').length;
      state.openCount.value = reports.where(InboxFilter.active.matches).length;
    } on ApiException catch (e) {
      state.error.value = e.message;
    } on TypeError {
      // The server sent a field this version does not understand: say so instead of loading forever.
      state.error.value = 'Мэдээллийг уншиж чадсангүй. Аппаа шинэчилнэ үү.';
    } finally {
      state.isLoading.value = false;
    }
  }

  /// Opens the inbox and refreshes the counts on the way back (a report may have been handled).
  Future<void> openInbox(InboxFilter filter) async {
    await StaffHomePages.openInbox(filter);
    loadCounts();
  }

  void selectTab(int index) {
    if (index == 0) loadCounts();
    state.tab.value = index;
  }
}
