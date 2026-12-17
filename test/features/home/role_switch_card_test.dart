import 'package:eerl_app/features/home/widgets/role_switch_card.dart';
import 'package:eerl_app/features/home/widgets/zone_selector.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildCard({required bool canSwitchRole, VoidCallback? onTap}) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: RoleSwitchCard(
          canSwitchRole: canSwitchRole,
          onSwitchRoleTap: onTap,
          roleTitle: 'Collection Point Agent',
          zoneName: 'Center One',
        ),
      ),
    );
  }

  testWidgets('single role: no role row, only the centre', (tester) async {
    await tester.pumpWidget(buildCard(canSwitchRole: false));

    // One role: nothing to choose, so the role is not shown on Home.
    expect(find.text('Collection Point Agent'), findsNothing);
    expect(find.byKey(const Key('home-role-details')), findsNothing);
    expect(find.byKey(const Key('home-switch-role-button')), findsNothing);
    expect(find.byType(Divider), findsNothing);
    expect(find.text('Center One'), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const Key('home-role-switch-card'))).height,
      lessThan(60),
    );
  });

  testWidgets('single role and no centre: no card at all', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          body: RoleSwitchCard(
            canSwitchRole: false,
            onSwitchRoleTap: null,
            roleTitle: 'Driver',
            zoneName: '',
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('home-role-switch-card')), findsNothing);
    expect(find.text('Driver'), findsNothing);
  });

  testWidgets('multiple roles show the role switch controls', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      buildCard(canSwitchRole: true, onTap: () => tapped = true),
    );

    expect(find.byKey(const Key('home-switch-role-button')), findsOneWidget);
    // Switch Role sits on the role's row, so the card stays compact.
    expect(find.text('EERL Role Switch'), findsNothing);
    expect(
      tester.getSize(find.byKey(const Key('home-role-switch-card'))).height,
      lessThan(120),
    );
    expect(
      (tester.getCenter(find.byKey(const Key('home-switch-role-button'))).dy -
              tester.getCenter(find.text('Collection Point Agent')).dy)
          .abs(),
      lessThan(4),
    );

    await tester.tap(find.byKey(const Key('home-switch-role-button')));
    expect(tapped, isTrue);
  });

  testWidgets('the centre can be chosen inside the card', (tester) async {
    int? picked;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: RoleSwitchCard(
            canSwitchRole: false,
            onSwitchRoleTap: null,
            roleTitle: 'Collection Point Agent',
            zoneName: 'Center One',
            centerSelector: ZoneSelector(
              embedded: true,
              options: const ['Center One', 'Center Two'],
              onSelected: (index) => picked = index,
            ),
          ),
        ),
      ),
    );

    // The selector replaces the plain centre text: the name shows once.
    expect(find.text('Center One'), findsOneWidget);
    await tester.tap(find.byKey(const Key('home-zone-selector')));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const Key('home-role-switch-card')),
        matching: find.byKey(const Key('home-zone-options')),
      ),
      findsOneWidget,
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('home-zone-option-1'))).height,
      greaterThanOrEqualTo(44),
    );
    await tester.tap(find.byKey(const ValueKey('home-zone-option-1')));
    await tester.pumpAndSettle();
    expect(picked, 1);
    expect(find.text('Center Two'), findsOneWidget);
    expect(find.byKey(const Key('home-zone-options')), findsNothing);
  });
}
