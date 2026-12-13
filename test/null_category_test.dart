import 'package:flutter_test/flutter_test.dart';
import 'package:sos_app/app/model/notification_model.dart';
import 'package:sos_app/app/model/report_model.dart';

/// SOS alerts made from the web dashboard have no category (SOS_REPORT.CATEGORY is NULL).
/// A null here once left the school inbox loading forever.
void main() {
  test('a report without a category still parses', () {
    final Report r = Report.fromJson(<String, dynamic>{
      'id': 46,
      'refCode': 'SOS-1001',
      'school': <String, dynamic>{'id': 3, 'name': 'Сургууль'},
      'category': null,
      'severity': 'high',
      'entryLevel': 'SCHOOL',
      'currentLevel': 'SCHOOL',
      'status': 'NEW',
    });
    expect(r.categoryLabel, 'Яаралтай дохио');
  });

  test('a notification without a category still parses', () {
    final AppNotification n = AppNotification.fromJson(<String, dynamic>{
      'key': 'E1',
      'kind': 'event',
      'reportId': 46,
      'refCode': 'SOS-1001',
      'category': null,
      'at': '2026-12-09T10:57:10.988Z',
    });
    expect(n.categoryLabel, 'Яаралтай дохио');
  });
}
