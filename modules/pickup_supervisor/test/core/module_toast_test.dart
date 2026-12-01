import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pickup_supervisor/core/widgets/module_toast.dart';

/// The module toast shows and hides like the main app's top notification:
/// it slides down while fading in, slides back up to close, and only one
/// is on screen at a time.
void main() {
  late BuildContext page;

  Future<void> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            page = context;
            return const Scaffold();
          },
        ),
      ),
    );
  }

  void show(String title, {Duration duration = const Duration(seconds: 3)}) =>
      ModuleToast.show(
        page,
        kind: ModuleToastKind.success,
        title: title,
        message: 'Saved',
        duration: duration,
      );

  double opacity(WidgetTester tester) => tester
      .widget<FadeTransition>(
        find.ancestor(
          of: find.byKey(const Key('module-toast')),
          matching: find.byType(FadeTransition),
        ),
      )
      .opacity
      .value;

  testWidgets('slides in, then slides up and away on ✕', (tester) async {
    await pumpPage(tester);
    show('Route Switched On!');
    await tester.pump();
    // Starts above its place, transparent.
    expect(opacity(tester), 0);
    await tester.pump(const Duration(milliseconds: 140));
    expect(opacity(tester), inExclusiveRange(0, 1));
    await tester.pump(const Duration(milliseconds: 200));
    expect(opacity(tester), 1);
    expect(find.text('Route Switched On!'), findsOneWidget);

    await tester.tap(find.byKey(const Key('module-toast-close')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 110));
    // Still there, on its way out.
    expect(find.text('Route Switched On!'), findsOneWidget);
    expect(opacity(tester), lessThan(1));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Route Switched On!'), findsNothing);
  });

  testWidgets('hides by itself after its time', (tester) async {
    await pumpPage(tester);
    show('Driver Deactivated!', duration: const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Driver Deactivated!'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Driver Deactivated!'), findsNothing);
  });

  testWidgets('a new toast replaces the one on screen', (tester) async {
    await pumpPage(tester);
    show('First');
    await tester.pump(const Duration(milliseconds: 300));
    show('Second');
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('First'), findsNothing);
    expect(find.text('Second'), findsOneWidget);
    expect(find.byKey(const Key('module-toast')), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
  });
}
