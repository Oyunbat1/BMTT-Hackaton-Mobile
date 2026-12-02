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
    return (data['reports'] as List<dynamic>).map((dynamic r) => Report.fromJson(r as Map<String, dynamic>)).toList();
  }

  /// Student sends a report. The server enforces the daily limit and who may see it
  /// (see targetLevel in back-end/src/lib/reports.js).
  Future<CreatedReport> create({
    required String category,
    required String severity,
    required String description,
    required String targetLevel,
    required bool isAnonymous,
  }) async {
    final Map<String, dynamic> data = await _api.post('/reports', <String, dynamic>{
      'category': category,
      'severity': severity,
      'description': description,
      'targetLevel': targetLevel,
      'isAnonymous': isAnonymous,
    });
    return CreatedReport(id: data['id'] as int, refCode: data['refCode'] as String);
  }

  Future<ReportDetail> detail(int id) async {
    final Map<String, dynamic> data = await _api.get('/reports/$id');
    return ReportDetail(
      report: Report.fromJson(data['report'] as Map<String, dynamic>),
      timeline: (data['timeline'] as List<dynamic>)
          .map((dynamic e) => ReportEvent.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Future<List<ReportMessage>> messages(int id) async {
    final Map<String, dynamic> data = await _api.get('/reports/$id/messages');
    return (data['messages'] as List<dynamic>)
        .map((dynamic m) => ReportMessage.fromJson(m as Map<String, dynamic>))
        .toList();
  }

  Future<void> sendMessage(int id, String body) async {
    await _api.post('/reports/$id/messages', <String, dynamic>{'body': body});
  }

  /// "Yes, this is solved": the only status change a student may make, and only after RESOLVED.
  Future<void> close(int id) async {
    await _api.patch('/reports/$id/status', <String, dynamic>{'status': 'CLOSED'});
  }

  /// Staff at the report's current level: IN_PROGRESS / RESOLVED / REJECTED (REJECTED needs a note).
  Future<void> setStatus(int id, String status, {String? note}) async {
    await _api.patch('/reports/$id/status', <String, dynamic>{
      'status': status,
      if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
    });
  }

  /// Moves the report one level up (School, then BEG, then Ministry). The old level can then only read it.
  Future<void> escalate(int id, {String? note}) async {
    await _api.post('/reports/$id/escalate', <String, dynamic>{
      if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
    });
  }
}
