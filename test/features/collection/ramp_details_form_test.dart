import 'package:eerl_app/features/collection/widgets/ramp_details_form.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('matches step-one zone hint and masked ragpicker row', (
    tester,
  ) async {
    const ragpicker = RagpickerModel(
      id: 'ragpicker-1',
      centerId: 'center-1',
      name: 'Vikram Singh',
      phone: '9876544321',
      isActive: true,
      syncState: 'synced',
    );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: RampDetailsForm(
              people: const [ragpicker],
              selectedPersonId: null,
              zoneHint: 'Ragpickers of your zone: South East',
              onPersonSelected: (_) {},
              onAddNewPerson: (_) async {},
              onDeactivatePerson: (_) {},
              handoverPhoto: null,
              onCaptureHandoverPhoto: () {},
              onRemoveHandoverPhoto: () {},
              onPreviewHandoverPhoto: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('Ragpickers of your zone: South East'), findsOneWidget);
    expect(find.byKey(const Key('ramp-person-photo-card')), findsOneWidget);
    expect(find.text('Capture Person Photo *'), findsOneWidget);

    await tester.tap(find.byKey(const Key('ramp-person-selector')));
    await tester.pumpAndSettle();

    expect(find.text('Vikram Singh (••• 4321)'), findsOneWidget);
    expect(
      find.byKey(const Key('ramp-edit-person-ragpicker-1')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('pencil menu deactivates the selected ragpicker record', (
    tester,
  ) async {
    const ragpicker = RagpickerModel(
      id: 'ragpicker-1',
      centerId: 'center-1',
      name: 'Vikram Singh',
      isActive: true,
      syncState: 'synced',
    );
    RagpickerModel? deactivated;

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: RampDetailsForm(
              people: const [ragpicker],
              selectedPersonId: null,
              onPersonSelected: (_) {},
              onAddNewPerson: (_) async {},
              onDeactivatePerson: (person) => deactivated = person,
              handoverPhoto: null,
              onCaptureHandoverPhoto: () {},
              onRemoveHandoverPhoto: () {},
              onPreviewHandoverPhoto: () {},
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('ramp-person-selector')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('ramp-edit-person-ragpicker-1')));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byKey(const Key('ramp-deactivate-person-ragpicker-1')),
    );
    await tester.pumpAndSettle();

    expect(deactivated?.id, 'ragpicker-1');
    expect(deactivated?.name, 'Vikram Singh');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Ramp form exposes handover, not vehicle, photo capture', (
    tester,
  ) async {
    var handoverCaptureTapped = false;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: RampDetailsForm(
              people: const [],
              selectedPersonId: null,
              onPersonSelected: (_) {},
              onAddNewPerson: (_) async {},
              onDeactivatePerson: (_) {},
              handoverPhoto: null,
              onCaptureHandoverPhoto: () => handoverCaptureTapped = true,
              onRemoveHandoverPhoto: () {},
              onPreviewHandoverPhoto: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('ramp-capture-vehicle-photo')), findsNothing);
    expect(find.text('Capture Vehicle Photo *'), findsNothing);
    expect(
      find.byKey(const Key('ramp-capture-handover-photo')),
      findsOneWidget,
    );
    expect(find.byKey(const Key('ramp-preview-handover-photo')), findsNothing);
    await tester.tap(find.byKey(const Key('ramp-capture-handover-photo')));
    expect(handoverCaptureTapped, isTrue);
    expect(tester.takeException(), isNull);
  });

  for (final required in const [true, false]) {
    testWidgets(
      'person photo label: ${required ? 'one red star' : 'no star'} (30 Dec)',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: RampDetailsForm(
                  people: const [],
                  selectedPersonId: null,
                  onPersonSelected: (_) {},
                  onAddNewPerson: (_) async {},
                  onDeactivatePerson: (_) {},
                  handoverPhoto: null,
                  photoRequired: required,
                  onCaptureHandoverPhoto: () {},
                  onRemoveHandoverPhoto: () {},
                  onPreviewHandoverPhoto: () {},
                ),
              ),
            ),
          ),
        );
        final card = find.byKey(const Key('ramp-person-photo-card'));
        final texts = tester
            .widgetList<RichText>(
              find.descendant(of: card, matching: find.byType(RichText)),
            )
            .map((w) => w.text.toPlainText())
            .where((t) => t.startsWith('Capture Person Photo'));
        expect(
          texts.single,
          required ? 'Capture Person Photo *' : 'Capture Person Photo',
        );
      },
    );
  }
}
