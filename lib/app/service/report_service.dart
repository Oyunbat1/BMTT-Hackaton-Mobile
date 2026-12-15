import 'dart:async';
import 'dart:typed_data';

import 'package:get/get.dart';

import '../model/report_model.dart';
import '../widget/app_feedback.dart';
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

  /// Student sends a report. The server decides who may see it
  /// (see targetLevel in back-end/src/lib/reports.js).
  Future<CreatedReport> create({
    required String category,
    required String severity,
    required String description,
    required String targetLevel,
    required bool isAnonymous,
    bool? allowContact,
    double? latitude,
    double? longitude,
    double? accuracy,
  }) async {
    final Map<String, dynamic> data = await _api.post('/reports', <String, dynamic>{
      'category': category,
      'severity': severity,
      'description': description,
      'targetLevel': targetLevel,
      'isAnonymous': isAnonymous,
      'allowContact': ?allowContact,
      if (latitude != null && longitude != null) ...<String, dynamic>{
        'latitude': latitude,
        'longitude': longitude,
        'accuracy': ?accuracy,
      },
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
      attachments: ((data['attachments'] as List<dynamic>?) ?? <dynamic>[])
          .map((dynamic a) => ReportAttachment.fromJson(a as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Student adds a photo (JPEG) or voice recording (AAC .m4a) to their report. Max 4 MB each.
  Future<void> uploadAttachment(int id, Uint8List bytes, String contentType) async {
    await _api.postBytes('/reports/$id/attachments', bytes, contentType);
  }

  Future<List<ReportMessage>> messages(int id) async => (await chat(id)).messages;

  /// The thread, plus whether the other side is typing right now.
  Future<({List<ReportMessage> messages, bool typing})> chat(int id) async {
    final Map<String, dynamic> data = await _api.get('/reports/$id/messages');
    return (
      messages: (data['messages'] as List<dynamic>)
          .map((dynamic m) => ReportMessage.fromJson(m as Map<String, dynamic>))
          .toList(),
      typing: data['typing'] as bool? ?? false,
    );
  }

  /// "I am typing" ping. Best effort: a lost ping only hides the indicator for a moment.
  Future<void> sendTyping(int id) async {
    try {
      await _api.post('/reports/$id/typing');
    } on ApiException {
      // ignore
    }
  }

  /// Live chat. The API runs on Vercel (no sockets), so an open chat asks for new messages every
  /// few seconds and only updates the list when something changed. Cancel the timer on close.
  Timer watchMessages(
    int id,
    RxList<ReportMessage> into, {
    required RxBool otherTyping,
    required bool Function() paused,
  }) {
    bool inFlight = false;
    return Timer.periodic(const Duration(seconds: 3), (_) async {
      if (inFlight || paused()) return;
      inFlight = true;
      try {
        final (:List<ReportMessage> messages, :bool typing) = await chat(id);
        final List<ReportMessage> fresh = messages;
        final bool changed = _signature(fresh) != _signature(into);
        if (changed && !paused()) into.assignAll(fresh);
        otherTyping.value = typing;
      } on ApiException {
        // Offline or server busy: the next tick tries again.
      } finally {
        inFlight = false;
      }
    });
  }

  /// Ids and reactions: what makes a polled thread different from the one on screen.
  static String _signature(List<ReportMessage> list) =>
      list.map((ReportMessage m) => '${m.id}${m.reaction ?? ''}').join(',');

  /// Puts [emoji] on a message (the same emoji again takes it off), then refreshes [into].
  Future<void> react(int id, ReportMessage message, String emoji, RxList<ReportMessage> into) async {
    try {
      await _api.patch('/reports/$id/messages/${message.id}', <String, dynamic>{
        'reaction': message.reaction == emoji ? null : emoji,
      });
      into.assignAll(await messages(id));
    } on ApiException catch (e) {
      AppFeedback.error(e.message);
    }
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
