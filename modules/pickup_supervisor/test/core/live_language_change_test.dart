import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/route_detail/widgets/route_detail_stop_widgets.dart';
import 'package:pickup_supervisor/features/route_detail/model/route_detail_models.dart';
import 'package:pickup_supervisor/l10n/driver_localization_scope.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

/// A language change reaches what live screens had already read: they read
/// again, so translated words and dates follow.
void main() {
  testWidgets('a live screen reads again in the new language', (tester) async {
    final session = OutboundLiveSession.forTesting(
      actor: const OutboundActor(id: 'u', name: 'U'),
      database: AppDatabase.instance,
      clock: OutboundClock(now: () => DateTime.utc(2026, 12, 3)),
    );
    final locale = ValueNotifier(const Locale('en'));
    addTearDown(() => Intl.defaultLocale = null);

    await tester.pumpWidget(
      ValueListenableBuilder<Locale>(
        valueListenable: locale,
        builder: (context, value, _) => MaterialApp(
          locale: value,
          supportedLocales: const [Locale('en'), Locale('gu'), Locale('hi')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) {
            Intl.defaultLocale = Localizations.localeOf(context).languageCode;
            return OutboundLiveScope(session: session, child: child!);
          },
          home: DriverLocalizationScope(
            child: Builder(
              builder: (context) {
                final l10n = DriverLocalizations.of(context);
                return OutboundLiveBuilder<String>(
                  load: (_) async =>
                      '${l10n.rdList} | '
                      '${DateFormat('EEE d MMM').format(DateTime(2026, 12, 3))}',
                  fallback: const SizedBox(),
                  builder: (_, text, _) => Text(text),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('List | Thu 3 Dec'), findsOneWidget);

    for (final code in ['gu', 'hi']) {
      locale.value = Locale(code);
      await tester.pumpAndSettle();
      final shown = tester.widget<Text>(find.byType(Text)).data!;
      expect(shown, isNot(contains('List')), reason: code);
      expect(shown, isNot(contains('Dec')), reason: code);
      expect(shown, isNot(contains('Thu')), reason: code);
    }
  });

  testWidgets('weekdays other than Monday and Thursday are translated', (
    tester,
  ) async {
    late String text;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('gu'),
        supportedLocales: const [Locale('gu')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: DriverLocalizationScope(
          child: Builder(
            builder: (context) {
              text = routeStopScheduleText(
                DriverLocalizations.of(context),
                const StopSchedule(
                  StopScheduleKind.days,
                  days: [2, 5],
                  time: '',
                ),
              );
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(text, isNot(contains('Tue')));
    expect(text, isNot(contains('Fri')));
  });
}
