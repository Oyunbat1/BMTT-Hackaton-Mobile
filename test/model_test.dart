import 'package:flutter_test/flutter_test.dart';
import 'package:sos_app/app/model/report_model.dart';
import 'package:sos_app/app/model/user_model.dart';
import 'package:sos_app/app/routes/app_routes.dart';

void main() {
  test('AppUser round-trips and routes by role', () {
    final AppUser student = AppUser.fromJson(<String, dynamic>{
      'id': 7, 'role': 'student', 'name': 'Бат', 'schoolId': 1, 'begId': null,
    });
    expect(AppUser.fromJson(student.toJson()).role, UserRole.student);
    expect(Routes.homeFor(student), Routes.studentHome);

    final AppUser beg = AppUser.fromJson(<String, dynamic>{'id': 2, 'role': 'beg', 'name': 'Сараа', 'begId': 1});
    expect(Routes.homeFor(beg), Routes.management);

    AppUser staff(String role) => AppUser.fromJson(<String, dynamic>{'id': 3, 'role': role, 'name': 'x'});
    expect(Routes.homeFor(staff('ministry')), Routes.management);
    expect(Routes.homeFor(staff('school')), Routes.staffHome);
  });

  test('Report parses API JSON, anonymous student is null', () {
    final Report r = Report.fromJson(<String, dynamic>{
      'id': 1,
      'refCode': 'SOS-ABC234',
      'student': null,
      'school': <String, dynamic>{'id': 1, 'name': 'Демо 1-р сургууль'},
      'isAnonymous': true,
      'category': 'cyber',
      'severity': 'high',
      'preview': 'Чатаар доромжилж байна',
      'incidentAt': null,
      'location': null,
      'entryLevel': 'BEG',
      'currentLevel': 'BEG',
      'status': 'IN_PROGRESS',
      'acknowledgedAt': '2026-12-01T08:00:00.000Z',
      'createdAt': '2026-12-01T07:00:00.000Z',
      'updatedAt': '2026-12-01T08:00:00.000Z',
      'canAct': true,
    });
    expect(r.studentName, isNull);
    expect(r.categoryLabel, 'Цахим орчинд');
    expect(r.statusLabel, 'Шийдвэрлэж байна');
    expect(r.levelLabel, 'Боловсролын газар');
    expect(r.createdAt.isUtc, isFalse);
  });
}
