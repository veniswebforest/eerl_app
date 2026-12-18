import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/features/driver/view/driver_nothing_to_collect_screen.dart';
import 'package:pickup_supervisor/features/driver/view/driver_raise_issue_screen.dart';
import 'package:pickup_supervisor/features/driver/view/driver_sorted_waste_form_screen.dart';
import 'package:pickup_supervisor/features/pickup_supervisor/widgets/pickup_supervisor_approval_widgets.dart';
import 'package:pickup_supervisor/features/stop_detail/view/skip_source_screen.dart';

/// Each starred label on screen with the colour of its star.
Map<String, Color?> starsOn(WidgetTester tester) {
  final stars = <String, Color?>{};
  for (final rich in tester.widgetList<RichText>(find.byType(RichText))) {
    final text = rich.text.toPlainText().trimRight();
    if (!text.endsWith('*')) continue;
    Color? color;
    void visit(InlineSpan span, TextStyle inherited) {
      if (span is! TextSpan) return;
      final style = inherited.merge(span.style);
      if (span.text?.contains('*') ?? false) color = style.color;
      for (final child in span.children ?? const <InlineSpan>[]) {
        visit(child, style);
      }
    }

    visit(rich.text, const TextStyle());
    stars[text.substring(0, text.length - 1).trimRight()] = color;
  }
  return stars;
}

Future<void> _pump(WidgetTester tester, Widget home) async {
  tester.view.physicalSize = const Size(375, 2000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('en')],
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Skip pickup: remarks are starred only with Other', (
    tester,
  ) async {
    await _pump(tester, const SkipSourceScreen(sourceName: 'Shree Sai Dairy'));
    expect(starsOn(tester).keys, isNot(contains('Remarks')));
    await tester.tap(find.byKey(const Key('skip-reason-other')));
    await tester.pump();
    expect(starsOn(tester)['Remarks'], DriverColors.red600);
  });

  testWidgets('Raise an issue: remarks are starred only with Other', (
    tester,
  ) async {
    await _pump(tester, const DriverRaiseIssueScreen());
    expect(starsOn(tester).keys, isNot(contains('Remarks')));
    await tester.tap(find.byKey(const Key('driver-issue-other')));
    await tester.pump();
    expect(starsOn(tester)['Remarks'], DriverColors.red600);
  });

  testWidgets('Nothing to collect: the note is needed with Other', (
    tester,
  ) async {
    await _pump(tester, const DriverNothingToCollectScreen());
    expect(find.text('Note for supervisor (optional)'), findsOneWidget);
    await tester.tap(find.byKey(const Key('driver-zero-reason-other')));
    await tester.pump();
    expect(find.text('Note for supervisor (optional)'), findsNothing);
    expect(starsOn(tester)['Note'], DriverColors.red600);
  });

  testWidgets('Sorted form: amount and photo of each material', (tester) async {
    await _pump(tester, const DriverSortedWasteFormScreen());
    final stars = starsOn(tester);
    expect(stars.values.toSet(), {DriverColors.red600});
    expect(stars.keys, hasLength(2));
  });

  testWidgets('Decline: the reply box says it is needed', (tester) async {
    await _pump(
      tester,
      const Scaffold(
        body: ApprovalDeclineSheet(
          title: 'Decline',
          message: 'They see your reply.',
          initialReply: '',
          hint: 'Write your reply',
          confirmLabel: 'Decline and reply',
          cancelLabel: 'Cancel',
        ),
      ),
    );
    expect(starsOn(tester), {'Write your reply': DriverColors.red600});
  });
}
