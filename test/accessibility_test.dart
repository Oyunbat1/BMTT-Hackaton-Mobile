import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sos_app/app/model/report_model.dart';
import 'package:sos_app/app/theme/app_theme.dart';
import 'package:sos_app/app/widget/status_chip.dart';
import 'package:sos_app/pages/opportunities/view/opportunity_widgets.dart';

/// Colour must never be the only signal (WCAG 1.4.1), and text must stay readable (WCAG 1.4.3).
void main() {
  const List<String> statuses = <String>['NEW', 'SEEN', 'IN_PROGRESS', 'RESOLVED', 'CLOSED'];

  Future<void> pump(WidgetTester t, List<Widget> chips) => t.pumpWidget(
    MaterialApp(
      home: Scaffold(
        backgroundColor: Colors.white,
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(spacing: 8, runSpacing: 8, children: chips),
        ),
      ),
    ),
  );

  testWidgets('every report status has its own icon besides its colour', (WidgetTester t) async {
    final Set<IconData> icons = <IconData>{};
    for (final String s in statuses) {
      final IconData? icon = StatusChip.statusIcon(s);
      expect(icon, isNotNull, reason: s);
      icons.add(icon!);
    }
    // Waiting, being handled and done look different without colour.
    expect(icons.length, 3);
  });

  testWidgets('status chips and fee badges show icon + text and meet text contrast', (WidgetTester t) async {
    final SemanticsHandle semantics = t.ensureSemantics();
    await pump(t, <Widget>[
      for (final String s in statuses) StatusChip.status(Report.statusLabels[s]!, s),
      const StatusChip('Одоо: Сургууль', AppColors.primary),
      const StatusChip('Нууцалсан', AppColors.textMuted),
      const OppBadge('Төлбөргүй', free: true),
      const OppBadge('Төлбөртэй', free: false),
      const OppBadge('13–18 нас'),
    ]);

    expect(find.byIcon(Icons.schedule_rounded), findsOneWidget);
    expect(find.byIcon(Icons.hourglass_top_rounded), findsNWidgets(2));
    expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(2));
    expect(find.byIcon(Icons.money_off_rounded), findsOneWidget);
    expect(find.byIcon(Icons.payments_rounded), findsOneWidget);

    // Screen readers read the words once; the icon adds nothing extra.
    expect(t.getSemantics(find.text('Шинэ')).label, 'Шинэ');

    await expectLater(t, meetsGuideline(textContrastGuideline));
    semantics.dispose();
  });
}
