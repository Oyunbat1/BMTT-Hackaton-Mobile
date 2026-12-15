import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sos_app/app/widget/emergency_button.dart';
import 'package:sos_app/app/widget/hearme_nav_bar.dart';

void main() {
  testWidgets('hold buzzes on touch, every second, and with a full buzz when triggered', (WidgetTester t) async {
    // Tests run as Android, where the button vibrates through MainActivity (milliseconds).
    final List<int> buzzes = <int>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(const MethodChannel('heybro/sos'), (
      MethodCall call,
    ) async {
      if (call.method == 'vibrate') buzzes.add(call.arguments as int);
      return null;
    });
    int triggered = 0;
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: EmergencyButton(onTriggered: () => triggered++, onShortPress: () {}),
          ),
        ),
      ),
    );

    final TestGesture g = await t.startGesture(t.getCenter(find.byType(EmergencyButton)));
    await t.pump();
    expect(buzzes, <int>[40]);

    await t.pump(const Duration(milliseconds: 1100)); // frames arrive about every second here
    await t.pump(const Duration(milliseconds: 1000));
    expect(buzzes.where((int ms) => ms == 90).length, 2);

    await t.pump(const Duration(seconds: 4));
    await g.up();
    expect(triggered, 1);
    expect(buzzes.last, 600);
  });

  testWidgets('zero seconds: one tap triggers at once', (WidgetTester t) async {
    int triggered = 0;
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: EmergencyButton(seconds: 0, onTriggered: () => triggered++, onShortPress: () {}),
          ),
        ),
      ),
    );
    await t.tap(find.byType(EmergencyButton));
    expect(triggered, 1);
    expect(find.text('Нэг товш'), findsOneWidget);
  });

  testWidgets('bigger button still fits the nav bar on a narrow phone', (WidgetTester t) async {
    t.view.physicalSize = const Size(320 * 3, 640 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          bottomNavigationBar: HearMeNavBar(
            items: const <NavItem>[
              NavItem('Нүүр', Icons.home_outlined, Icons.home),
              NavItem('Миний хүсэлт', Icons.list_alt_outlined, Icons.list_alt),
              NavItem('Боломж', Icons.explore_outlined, Icons.explore),
              NavItem('Тохиргоо', Icons.settings_outlined, Icons.settings),
            ],
            index: 0,
            onSelect: (_) {},
            center: EmergencyButton(onTriggered: () {}, onShortPress: () {}),
          ),
        ),
      ),
    );
    expect(t.takeException(), isNull);
  });
}
