import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pickup_supervisor/core/widgets/module_modal.dart';
import 'package:pickup_supervisor/core/widgets/module_text_fields.dart';
import 'package:pickup_supervisor/features/driver/view/driver_gate_team_entry_screen.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

const _key = Key('field');

void main() {
  Future<void> pump(WidgetTester tester, Widget home) async {
    tester.view
      ..physicalSize = const Size(375, 1200)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: const [
          DriverLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        home: home,
      ),
    );
    await tester.pump();
  }

  /// Types each value and checks it is still the same, focused field on the
  /// same keyboard session.
  Future<void> typeAndCheck(
    WidgetTester tester,
    Finder field,
    List<String> values,
  ) async {
    EditableTextState editable() => tester.state<EditableTextState>(
      find.descendant(of: field, matching: find.byType(EditableText)),
    );
    await tester.showKeyboard(field);
    final first = editable();
    tester.testTextInput.log.clear();
    for (final value in values) {
      tester.testTextInput.enterText(value);
      await tester.pump();
      await tester.pump();
      expect(editable(), same(first), reason: 'rebuilt at "$value"');
      expect(first.widget.focusNode.hasFocus, isTrue);
      expect(tester.testTextInput.isVisible, isTrue);
    }
    expect(
      tester.testTextInput.log.map((call) => call.method),
      isNot(anyOf(contains('TextInput.setClient'), contains('TextInput.hide'))),
    );
  }

  for (final (name, build)
      in <(String, Widget Function(TextEditingController, String?))>[
        (
          'input box',
          (c, error) =>
              ModuleInputBox(controller: c, fieldKey: _key, errorText: error),
        ),
        (
          'remarks',
          (c, error) => ModuleRemarksField(
            controller: c,
            fieldKey: _key,
            errorText: error,
          ),
        ),
        (
          'text area',
          (c, error) =>
              ModuleTextArea(controller: c, fieldKey: _key, errorText: error),
        ),
      ]) {
    testWidgets('$name: the error comes and goes, the keyboard stays', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      await pump(
        tester,
        Scaffold(
          body: ListenableBuilder(
            listenable: controller,
            builder: (_, _) =>
                build(controller, controller.text.isEmpty ? 'Needed' : null),
          ),
        ),
      );
      expect(find.text('Needed'), findsOneWidget);
      await typeAndCheck(tester, find.byKey(_key), ['a', 'ab', '', 'abc']);
      expect(find.text('Needed'), findsNothing);
    });
  }

  testWidgets('gate weight: 0, then a real weight, on one keyboard', (
    tester,
  ) async {
    await pump(tester, const DriverGateTeamEntryScreen());
    await typeAndCheck(tester, find.byKey(const Key('driver-gate-weight')), [
      '0',
      '0.',
      '0.5',
      '',
      '12',
    ]);
  });

  testWidgets('a popup with a field stays above the keyboard', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await pump(
      tester,
      Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () => showModulePopup<void>(
              context,
              builder: (_) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 200),
                  ModuleTextArea(controller: controller, fieldKey: _key),
                  const SizedBox(height: 48, child: Text('Confirm')),
                ],
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    tester.view.physicalSize = const Size(375, 667);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.showKeyboard(find.byKey(_key));
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    expect(
      tester.getBottomLeft(find.byKey(_key)).dy,
      lessThanOrEqualTo(667 - 300),
    );
  });
}
