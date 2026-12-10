import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sos_app/app/model/opportunities.dart';
import 'package:sos_app/app/model/support_content.dart';
import 'package:sos_app/app/model/user_model.dart';
import 'package:sos_app/app/service/auth_service.dart';
import 'package:sos_app/app/service/notification_service.dart';
import 'package:sos_app/pages/attitude_quiz/logic/attitude_quiz_logic.dart';
import 'package:sos_app/pages/attitude_quiz/view/attitude_quiz_view.dart';
import 'package:sos_app/pages/opportunities/logic/opportunities_logic.dart';
import 'package:sos_app/pages/opportunities/view/exercise_view.dart';
import 'package:sos_app/pages/opportunities/view/opportunities_tab.dart';
import 'package:sos_app/pages/opportunities/view/opportunity_sections.dart';

class _FakeAuth extends GetxService implements AuthService {
  _FakeAuth(UserRole role) {
    user.value = AppUser(id: 1, role: role, name: 'Тест');
  }

  @override
  final Rxn<AppUser> user = Rxn<AppUser>();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeNotifications extends GetxService implements NotificationService {
  final RxInt _unread = 0.obs;

  @override
  int get unread => _unread.value;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Small phone, larger text: any overflow fails the test.
Future<void> _pump(WidgetTester t, Widget page, {double height = 740}) async {
  t.view.physicalSize = Size(360, height);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    // Plain MaterialApp with a new key: GetMaterialApp's global navigator would keep the first page.
    MaterialApp(
      key: UniqueKey(),
      home: MediaQuery(
        data: MediaQueryData(size: Size(360, height), textScaler: const TextScaler.linear(1.3)),
        child: page,
      ),
    ),
  );
  await t.pump(const Duration(seconds: 1));
}

Future<void> _scrollTo(WidgetTester t, Finder f) =>
    t.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable).first);

Future<void> _setUp(UserRole role) async {
  Get.reset();
  Get.put<AuthService>(_FakeAuth(role));
  Get.put<NotificationService>(_FakeNotifications());
  final OpportunitiesLogic c = Get.put(OpportunitiesLogic());
  // Load outside the fake-async zone so the asset futures complete.
  c.state.data.value = await Opportunities.load();
  c.state.support.value = await SupportContent.load();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final UserRole role in <UserRole>[UserRole.student, UserRole.school]) {
    testWidgets('Боломж screens render for ${role.name}', (WidgetTester t) async {
      final SemanticsHandle semantics = t.ensureSemantics();
      await t.runAsync(() => _setUp(role));
      await _pump(t, const Scaffold(body: OpportunitiesTab()));
      await expectLater(t, meetsGuideline(textContrastGuideline));
      expect(find.text('Очих газрууд'), role == UserRole.student ? findsOneWidget : findsNothing);
      await _scrollTo(t, find.text('Quiz асуулт'));

      for (final Widget page in <Widget>[
        const TipsPage(),
        const PlacesPage(),
        const AdvicePage(),
        const VolunteeringPage(),
        const ProgramsPage(),
      ]) {
        await _pump(t, page);
        await expectLater(t, meetsGuideline(textContrastGuideline));
      }

      final Exercise e = Get.find<OpportunitiesLogic>().exercises.first;
      await _pump(t, ExerciseView(exercise: e), height: 2000);
      await t.tap(find.text('Эхлэх'));
      await t.pump(Duration(seconds: e.seconds + 1));
      await t.pump(const Duration(seconds: 1));
      expect(find.text('Дахин хийх'), findsOneWidget);

      // Open a detail sheet.
      await _pump(t, const VolunteeringPage());
      await _scrollTo(t, find.textContaining('Номын сангийн').first);
      await t.tap(find.textContaining('Номын сангийн').first);
      await t.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('quiz runs to the result for ${role.name}', (WidgetTester t) async {
      await t.runAsync(() async {
        await _setUp(role);
        await Opportunities.load();
      });
      final AttitudeQuizLogic q = Get.put(AttitudeQuizLogic());
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await _pump(t, const AttitudeQuizView(), height: 2400);
      for (int i = 0; i < 10; i++) {
        await t.tap(find.text('A').first);
        await t.pump();
        await t.tap(find.text(i == 9 ? 'Үр дүн харах' : 'Дараах'));
        await t.pumpAndSettle();
      }
      expect(q.state.finished.value, isTrue);
      expect(find.text('Нийт сонголтын хуваарилалт'), findsOneWidget);
      expect(find.text('Өөр өнцгөөс бодох асуулт'), role == UserRole.student ? findsNothing : findsOneWidget);
      // The result also fits a small phone.
      await _pump(t, const AttitudeQuizView());
    });
  }
}
