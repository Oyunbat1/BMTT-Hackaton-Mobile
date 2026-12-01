import 'package:get/get.dart';

import '../../../app/model/report_model.dart';
import '../../../app/model/user_model.dart';
import '../../../app/service/api_client.dart';
import '../../../app/service/auth_service.dart';
import '../state/student_home_state.dart';

class StudentHomeLogic extends GetxController {
  final StudentHomeState state = StudentHomeState();
  final ApiClient _api = Get.find<ApiClient>();
  final AuthService _auth = Get.find<AuthService>();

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
      final Map<String, dynamic> data = await _api.get('/reports');
      state.reports.assignAll(
        (data['reports'] as List<dynamic>).map((dynamic r) => Report.fromJson(r as Map<String, dynamic>)),
      );
    } on ApiException catch (e) {
      state.error.value = e.message;
    } finally {
      state.isLoading.value = false;
    }
  }

  Future<void> logout() => _auth.logout();
}
