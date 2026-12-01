import 'package:get/get.dart';

import '../model/report_model.dart';
import 'api_client.dart';

/// Report calls to the backend. The server scopes every result to the logged-in role.
class ReportService extends GetxService {
  final ApiClient _api = Get.find<ApiClient>();

  /// The API returns at most 200 reports, newest activity first.
  static const int listLimit = 200;

  Future<List<Report>> list() async {
    final Map<String, dynamic> data = await _api.get('/reports');
    return (data['reports'] as List<dynamic>)
        .map((dynamic r) => Report.fromJson(r as Map<String, dynamic>))
        .toList();
  }
}
