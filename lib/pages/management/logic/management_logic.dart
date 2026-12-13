import 'package:get/get.dart';

import '../../../app/model/report_model.dart';
import '../../../app/model/user_model.dart';
import '../../../app/service/api_client.dart';
import '../../../app/service/auth_service.dart';
import '../../../app/service/report_service.dart';
import '../state/management_state.dart';
import 'recurring_issues.dart';

/// Shared by BEG and Ministry. No role filtering here: the server already returns only what
/// the logged-in user may see.
class ManagementLogic extends GetxController {
  final ManagementState state = ManagementState();
  final AuthService _auth = Get.find<AuthService>();
  final ReportService _reports = Get.find<ReportService>();

  AppUser? get user => _auth.user.value;

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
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

  int count(StatusGroup group) => state.reports.where(group.matches).length;

  List<Report> get filtered => state.reports.where(state.filter.value.matches).toList();

  RecurringIssues get recurring => RecurringIssues.from(state.reports, (Report r) {
    if (state.breakdown.value == Breakdown.category) return r.categoryLabel;
    final String place = r.location?.trim() ?? '';
    return place.isEmpty ? 'Байршил бүртгээгүй' : place;
  });

  void setFilter(StatusGroup group) => state.filter.value = group;

  void setBreakdown(Breakdown value) => state.breakdown.value = value;

  Future<void> logout() => _auth.logout();
}
