import 'package:flutter_test/flutter_test.dart';
import 'package:sos_app/app/model/user_model.dart';
import 'package:sos_app/app/service/push_service.dart';

void main() {
  test('each staff inbox has its own push topic; each student too', () {
    AppUser u(UserRole r) => AppUser(id: 1, role: r, name: '', schoolId: 3, begId: 7);
    expect(PushService.topicFor(u(UserRole.school)), 'school_3');
    expect(PushService.topicFor(u(UserRole.beg)), 'beg_7');
    expect(PushService.topicFor(u(UserRole.ministry)), 'ministry');
    expect(PushService.topicFor(u(UserRole.student)), 'student_1');
    expect(PushService.topicFor(null), isNull);
  });
}
