import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sos_app/app/widget/emergency_button.dart';
import 'package:sos_app/app/widget/hearme_nav_bar.dart';

void main() {
  testWidgets('hold buzzes on touch, every second, and with a full buzz when triggered', (WidgetTester t) async {
    final List<String> haptics = <String>[];
    t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (MethodCall call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        haptics.add((call.arguments as String?) ?? 'HapticFeedbackType.vibrate');
      }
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
    expect(haptics, <String>['HapticFeedbackType.mediumImpact']);

    await t.pump(const Duration(milliseconds: 1100)); // frames arrive about every second here
    await t.pump(const Duration(milliseconds: 1000));
    expect(haptics.where((String h) => h == 'HapticFeedbackType.heavyImpact').length, 2);

    await t.pump(const Duration(seconds: 4));
    await g.up();
    expect(triggered, 1);
    expect(haptics.last, 'HapticFeedbackType.vibrate');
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
