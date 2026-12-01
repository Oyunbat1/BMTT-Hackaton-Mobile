import 'package:get/get.dart';

import '../../../app/model/report_model.dart';
import '../../../app/model/user_model.dart';
import '../../../app/service/api_client.dart';
import '../../../app/service/auth_service.dart';
import '../state/staff_inbox_state.dart';

class StaffInboxLogic extends GetxController {
  final StaffInboxState state = StaffInboxState();
  final ApiClient _api = Get.find<ApiClient>();
  final AuthService _auth = Get.find<AuthService>();

  /// Filter chips shown in the inbox (null = all).
  static const List<String?> filters = <String?>[null, 'NEW', 'SEEN', 'IN_PROGRESS', 'RESOLVED'];

  AppUser? get user => _auth.user.value;

  @override
  void onInit() {
    super.onInit();
    loadReports();
  }

  Future<void> loadReports() async {
    state.isLoading.value = true;
    state.error.value = null;
    try {
      final String? status = state.statusFilter.value;
      final Map<String, dynamic> data =
          await _api.get('/reports', query: <String, dynamic>{'status': ?status});
      state.reports.assignAll(
        (data['reports'] as List<dynamic>).map((dynamic r) => Report.fromJson(r as Map<String, dynamic>)),
      );
    } on ApiException catch (e) {
      state.error.value = e.message;
    } finally {
      state.isLoading.value = false;
    }
  }

  void setFilter(String? status) {
    if (state.statusFilter.value == status) return;
    state.statusFilter.value = status;
    loadReports();
  }

  Future<void> logout() => _auth.logout();
}
