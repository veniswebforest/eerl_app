import 'package:eerl_app/features/auth/widgets/otp_input.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const _field = Key('otp-field');

String _boxes(WidgetTester tester) => [
  for (var i = 0; i < 6; i++)
    if (tester.widgetList<Text>(find.byKey(Key('otp-digit-$i'))).firstOrNull
        case final text?)
      text.data,
].join();

/// Calls that close the keyboard or start a new keyboard session.
Iterable<String> _restarts(WidgetTester tester) => tester.testTextInput.log
    .map((call) => call.method)
    .where(
      const {
        'TextInput.setClient',
        'TextInput.clearClient',
        'TextInput.hide',
      }.contains,
    );

void main() {
  late List<String> changes;
  late List<String> completed;
  late ValueNotifier<String> otp;

  Future<void> pump(WidgetTester tester, {Size size = const Size(390, 844)}) {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    changes = [];
    completed = [];
    otp = ValueNotifier('');
    addTearDown(otp.dispose);
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(20),
            // As on the OTP screen: every digit goes out and comes back.
            child: ValueListenableBuilder(
              valueListenable: otp,
              builder: (_, value, _) => OtpInput(
                initialOtp: value,
                onChanged: (code) {
                  changes.add(code);
                  otp.value = code;
                },
                onCompleted: completed.add,
              ),
            ),
          ),
        ),
      ),
    );
  }

  for (final (name, size) in const [
    ('phone', Size(390, 844)),
    ('iPad', Size(820, 1180)),
  ]) {
    testWidgets('the keyboard stays open for all six digits ($name)', (
      tester,
    ) async {
      await pump(tester, size: size);
      await tester.pump();
      expect(tester.testTextInput.isVisible, isTrue);
      tester.testTextInput.log.clear();

      for (final code in ['1', '12', '123', '1234', '12345', '123456']) {
        tester.testTextInput.enterText(code);
        await tester.pump();
        expect(_boxes(tester), code);
        expect(tester.testTextInput.isVisible, isTrue);
      }

      expect(_restarts(tester), isEmpty);
      expect(changes.last, '123456');
      expect(completed, ['123456']);
    });
  }

  testWidgets('deleting goes back box by box on the same keyboard', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(find.byKey(_field), '1234');
    await tester.pump();
    tester.testTextInput.log.clear();
    for (final code in ['123', '12', '1', '']) {
      tester.testTextInput.enterText(code);
      await tester.pump();
      expect(_boxes(tester), code);
    }
    expect(_restarts(tester), isEmpty);
    expect(changes.last, '');
  });

  testWidgets('a tap on any box brings a closed keyboard back', (tester) async {
    await pump(tester);
    await tester.enterText(find.byKey(_field), '12');
    tester.testTextInput.hide();
    expect(tester.testTextInput.isVisible, isFalse);

    for (final box in [0, 5]) {
      await tester.tap(
        find.byKey(Key('otp-digit-container-$box')),
        warnIfMissed: false,
      );
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.testTextInput.isVisible, isTrue);
      // Typing goes on after the last digit, whichever box was tapped.
      final controller = tester
          .widget<TextField>(find.byKey(_field))
          .controller!;
      expect(controller.selection.baseOffset, 2);
      tester.testTextInput.hide();
    }
  });

  testWidgets('a pasted or SMS code fills every box', (tester) async {
    await pump(tester);
    await tester.enterText(find.byKey(_field), '98 76-54');
    await tester.pump();
    expect(_boxes(tester), '987654');
    expect(completed, ['987654']);

    // Pasted over the old code it replaces it; one more digit changes nothing.
    tester.testTextInput.enterText('987654123456');
    await tester.pump();
    expect(_boxes(tester), '123456');
    tester.testTextInput.enterText('1234567');
    await tester.pump();
    expect(_boxes(tester), '123456');
  });

  testWidgets('a cleared code (resend) empties the boxes and keeps focus', (
    tester,
  ) async {
    await pump(tester);
    await tester.enterText(find.byKey(_field), '123456');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(tester.testTextInput.isVisible, isFalse);

    otp.value = '';
    await tester.pump();
    await tester.pump();
    expect(_boxes(tester), isEmpty);
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('a code already known is filled in and reported once', (
    tester,
  ) async {
    final done = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OtpInput(initialOtp: '123456', onCompleted: done.add),
        ),
      ),
    );
    await tester.pump();
    expect(_boxes(tester), '123456');
    expect(done, ['123456']);
    expect(tester.testTextInput.isVisible, isFalse);
  });
}
