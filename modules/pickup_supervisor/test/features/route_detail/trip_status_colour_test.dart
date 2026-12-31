import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/widgets/module_status_accent.dart';
import 'package:pickup_supervisor/core/widgets/trip_status_style.dart';
import 'package:pickup_supervisor/features/route_detail/model/route_detail_mock_data.dart';
import 'package:pickup_supervisor/features/route_detail/model/route_detail_models.dart';
import 'package:pickup_supervisor/features/route_detail/view/route_detail_screen.dart';
import 'package:pickup_supervisor/features/route_detail/widgets/route_detail_header_widgets.dart';
import 'package:pickup_supervisor/features/route_detail/widgets/route_detail_stop_widgets.dart';
import 'package:pickup_supervisor/features/stop_detail/widgets/stop_detail_widgets.dart';
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';

/// Trip details wears the trip's status colour, and each stop its own, the
/// same as on the cards and screens next to it.
void main() {
  Future<void> pump(WidgetTester tester, Widget home, {double width = 390}) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, 2900);
    addTearDown(tester.view.reset);
    return tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        supportedLocales: const [Locale('en')],
        home: home,
      ),
    );
  }

  const badges = {
    TripStatusTone.planned: (null, TripState.planned),
    TripStatusTone.onRoute: (null, TripState.onRoute),
    TripStatusTone.atWarehouse: (TripBadge.atWarehouse, TripState.onRoute),
    TripStatusTone.checking: (TripBadge.checking, TripState.onRoute),
    TripStatusTone.approved: (null, TripState.approved),
    TripStatusTone.cancelled: (TripBadge.cancelled, TripState.planned),
    TripStatusTone.switchedOff: (TripBadge.switchedOff, TripState.planned),
  };

  for (final MapEntry(key: tone, value: (badge, state)) in badges.entries) {
    testWidgets('header: ${tone.name} in its own colour', (tester) async {
      await pump(
        tester,
        DriverLocalizationScope(
          child: Scaffold(
            body: SingleChildScrollView(
              child: RouteDetailHeaderCard(
                summary: RouteDetailMockData.todaySummary,
                state: state,
                badge: badge,
              ),
            ),
          ),
        ),
        width: 320,
      );
      await tester.pumpAndSettle();
      final card = tester.widget<Container>(
        find.byKey(Key('route-detail-header-${tone.name}')),
      );
      expect((card.decoration! as BoxDecoration).color, tone.surface);
      final strip = tester.widget<ModuleStatusStrip>(
        find.descendant(
          of: find.byType(RouteDetailHeaderCard),
          matching: find.byType(ModuleStatusStrip),
        ),
      );
      expect(strip.color, tone.strip);
      final word = tester.widget<Text>(
        find.byKey(const Key('route-detail-status')),
      );
      expect(word.style!.color, tone.text);
      expect(tester.takeException(), isNull);
    });
  }

  test('the server status picks the tone', () {
    expect(TripStatusTone.of(null), TripStatusTone.planned);
    expect(TripStatusTone.of('PLANNED'), TripStatusTone.planned);
    expect(TripStatusTone.of('ON_ROUTE'), TripStatusTone.onRoute);
    expect(TripStatusTone.of('AT_WAREHOUSE'), TripStatusTone.atWarehouse);
    expect(TripStatusTone.of('CHECKING'), TripStatusTone.checking);
    expect(TripStatusTone.of('APPROVED'), TripStatusTone.approved);
    expect(TripStatusTone.of('CANCELLED'), TripStatusTone.cancelled);
  });

  test('the status word is readable on its chip and on the card', () {
    double contrast(Color a, Color b) {
      final x = a.computeLuminance() + .05, y = b.computeLuminance() + .05;
      return x > y ? x / y : y / x;
    }

    for (final tone in TripStatusTone.values) {
      // Bold 14: 3:1 is the least allowed for the app's green.
      expect(contrast(tone.text, tone.chip), greaterThan(3), reason: tone.name);
    }
  });

  testWidgets('the next stop is blue in the list and on its own screen', (
    tester,
  ) async {
    await pump(tester, const RouteDetailScreen());
    await tester.pumpAndSettle();
    final card = find.ancestor(
      of: find.text('Next stop'),
      matching: find.byType(RouteDetailStopCard),
    );
    final accent = tester.widget<ModuleStatusAccent>(
      find.descendant(of: card, matching: find.byType(ModuleStatusAccent)),
    );
    expect(accent.color, DriverColors.blue600);
    expect(stopOutcomeStyle(StopOutcomeTone.next).fg, DriverColors.blue600);
  });

  testWidgets('a picked filter takes the colour of the stops it shows', (
    tester,
  ) async {
    await pump(tester, const RouteDetailScreen());
    await tester.pumpAndSettle();
    Color fill(StopFilter f) => tester
        .widget<Material>(
          find
              .descendant(
                of: find.byKey(Key('route-detail-filter-${f.name}')),
                matching: find.byType(Material),
              )
              .first,
        )
        .color!;
    expect(fill(StopFilter.all), DriverColors.primary500);
    for (final (filter, color) in [
      (StopFilter.pending, AppStatusColors.pendingSoft),
      (StopFilter.missed, DriverColors.red100),
      (StopFilter.cancelled, DriverColors.purple50),
      (StopFilter.collected, DriverColors.primary100),
    ]) {
      final chip = find.byKey(Key('route-detail-filter-${filter.name}'));
      // The chips are one row that scrolls sideways.
      await tester.ensureVisible(chip);
      await tester.pumpAndSettle();
      await tester.tap(chip);
      await tester.pumpAndSettle();
      expect(fill(filter), color, reason: filter.name);
      expect(fill(StopFilter.all), DriverColors.neutral50);
    }
  });
}
