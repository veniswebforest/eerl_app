import 'dart:io';
import 'dart:ui' as ui;

import 'package:customer/features/account/model/customer_account.dart';
import 'package:customer/features/dashboard/view/customer_dashboard_shell.dart';
import 'package:customer/features/home/data/customer_home_mock_data.dart';
import 'package:customer/features/home/model/customer_home_data.dart';
import 'package:eerl_app/core/utils/phone_dialer.dart';
import 'package:eerl_app/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

final _data = CustomerHomeMockData.workingDay;
final _shotKey = GlobalKey();

Future<void> _home(
  WidgetTester tester, {
  CustomerHomeData? data,
  bool live = false,
  Locale locale = const Locale('en'),
  Size size = const Size(375, 1600),
  Future<void> Function(BuildContext context)? onLogout,
  Future<void> Function(CustomerRequest request)? onFollowUp,
  Future<void> Function(CustomerRequest request, String text)? onEscalate,
  Future<void> Function(CustomerPersonChange change)? onChangePerson,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    RepaintBoundary(
      key: _shotKey,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CustomerDashboardShell(
          homeData: data ?? _data,
          live: live,
          onLogout: onLogout,
          onFollowUp: onFollowUp,
          onEscalate: onEscalate,
          onChangePerson: onChangePerson,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  // A card far down a list is built only once it is scrolled to.
  if (find.byKey(Key(key)).evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      find.byKey(Key(key)),
      200,
      scrollable: find.byType(Scrollable).last,
    );
  }
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

Future<void> _settleToast(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 4));
  await tester.pumpAndSettle();
}

/// Set `SHOTS` to a folder to save pictures of the screens for a look.
final _shots = Platform.environment['SHOTS'];

Future<void> _shot(WidgetTester tester, String name) async {
  final folder = _shots;
  if (folder == null) return;
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 400)),
  );
  await tester.pumpAndSettle();
  await tester.runAsync(() async {
    final boundary =
        _shotKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File('$folder/cs_$name.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  setUpAll(() async {
    if (_shots == null) return;
    final loader = FontLoader('Manrope');
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      loader.addFont(
        Future.value(
          ByteData.view(
            File('assets/font/Manrope-$weight.ttf').readAsBytesSync().buffer,
          ),
        ),
      );
    }
    await loader.load();
  });

  group('Notifications', () {
    testWidgets('today first, then earlier, each with when it came', (
      tester,
    ) async {
      await _home(tester, size: const Size(375, 1226));
      await _tap(tester, 'customer-home-bell');

      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Earlier'), findsOneWidget);
      expect(find.text('Pickup tomorrow'), findsOneWidget);
      expect(find.text('Just now'), findsOneWidget);
      expect(find.text('10 min ago'), findsOneWidget);
      expect(find.text('Yesterday, 9:12 am'), findsOneWidget);
      expect(find.text('Tue 20 Oct, 4:30 pm'), findsOneWidget);
      expect(find.text('Pickup skipped'), findsOneWidget);

      final first = tester.getTopLeft(find.text('Pickup tomorrow')).dy;
      final last = tester.getTopLeft(find.text('Pickup skipped')).dy;
      expect(first, lessThan(last));
      await _shot(tester, 'notifications');
    });

    testWidgets('a notification opens what it is about', (tester) async {
      await _home(tester);
      await _tap(tester, 'customer-home-bell');

      await _tap(tester, 'customer-notice-n-3');
      expect(find.text('Pickup · Wed 21 Oct'), findsOneWidget);
      await _tap(tester, 'customer-pickup-back');

      await _tap(tester, 'customer-notice-n-2');
      expect(
        find.byKey(const Key('customer-requests-filter-all')),
        findsOneWidget,
      );
    });

    testWidgets('with none it says so', (tester) async {
      await _home(
        tester,
        data: CustomerHomeMockData.firstDay,
        size: const Size(375, 812),
      );
      await _tap(tester, 'customer-home-bell');

      expect(find.text('No notifications yet'), findsOneWidget);
      expect(
        find.text('News about your pickups and requests will show here.'),
        findsOneWidget,
      );
      await _shot(tester, 'notifications_empty');
    });
  });

  group('Profile', () {
    testWidgets('shows the details and the account rows', (tester) async {
      await _home(tester, size: const Size(375, 919));
      await _tap(tester, 'customer-home-profile');

      expect(find.text('Shree Sai Dairy'), findsOneWidget);
      expect(find.text('Adajan, Surat 395009'), findsOneWidget);
      expect(find.text('+91 98250 44556'), findsOneWidget);
      expect(find.text('Details, people and location'), findsOneWidget);
      expect(find.text('Your requests and the replies'), findsOneWidget);
      expect(find.text('Sign out from your account'), findsOneWidget);
      await _shot(tester, 'profile');
    });

    testWidgets('Logout asks first; Cancel stays, Log out signs out', (
      tester,
    ) async {
      var loggedOut = false;
      await _home(tester, onLogout: (_) async => loggedOut = true);
      await _tap(tester, 'customer-home-profile');

      await _tap(tester, 'customer-profile-logout');
      expect(find.text('Log out?'), findsOneWidget);
      expect(
        find.text(
          'To sign in again you’ll need a code sent to your phone or email.',
        ),
        findsOneWidget,
      );
      await _tap(tester, 'customer-logout-cancel');
      expect(loggedOut, isFalse);
      expect(find.text('Log out?'), findsNothing);

      await _tap(tester, 'customer-profile-logout');
      await _tap(tester, 'customer-logout-confirm');
      expect(loggedOut, isTrue);
    });
  });

  group('My pickup point', () {
    testWidgets('shows the point, the team, the person and the address', (
      tester,
    ) async {
      await _home(tester, size: const Size(375, 1450));
      await _tap(tester, 'customer-home-profile');
      await _tap(tester, 'customer-profile-pickup-point');

      expect(find.text('Mon, Wed, Fri · 8–10 am'), findsOneWidget);
      expect(find.text('Sorted: milk pouch, cardboard'), findsOneWidget);
      expect(find.text('South East · Adajan'), findsOneWidget);
      expect(find.text('12 Mar 2026'), findsOneWidget);
      expect(find.text('31 Mar 2027'), findsOneWidget);
      expect(find.text('Nisha Mehta'), findsOneWidget);
      expect(find.text('Kiran Shah'), findsOneWidget);
      expect(find.text('GJ-05-AB-1234 · Adajan Morning route'), findsOneWidget);
      expect(find.text('Rakesh Shah · Manager'), findsOneWidget);
      expect(
        find.text('Waiting to be confirmed: new mobile 98250 11111'),
        findsOneWidget,
      );
      expect(find.text('21.1959° N, 72.7933° E'), findsOneWidget);
      await _shot(tester, 'pickup_point');
    });

    testWidgets('Call dials the person', (tester) async {
      Uri? dialled;
      final launcher = PhoneDialer.launcher;
      PhoneDialer.launcher = (uri) async {
        dialled = uri;
        return true;
      };
      addTearDown(() => PhoneDialer.launcher = launcher);

      await _home(tester);
      await _tap(tester, 'customer-home-profile');
      await _tap(tester, 'customer-profile-pickup-point');
      await _tap(tester, 'customer-call-supervisor');

      expect(dialled.toString(), contains('9876543210'));
    });

    testWidgets('Edit person sends only a real change, then Request sent', (
      tester,
    ) async {
      CustomerPersonChange? sent;
      await _home(
        tester,
        size: const Size(375, 812),
        onChangePerson: (change) async => sent = change,
      );
      await _tap(tester, 'customer-home-profile');
      await _tap(tester, 'customer-profile-pickup-point');
      await _tap(tester, 'customer-edit-person');

      bool canSend() =>
          tester
                  .widgetList(find.byKey(const Key('customer-person-submit')))
                  .single
              is! Container;
      // The form opens with what is on record: nothing to send yet.
      expect(find.text('Rakesh Shah'), findsOneWidget);
      expect(canSend(), isFalse);

      await tester.enterText(
        find.byKey(const Key('customer-person-phone')),
        '98250 11111',
      );
      await tester.pumpAndSettle();
      expect(canSend(), isTrue);
      await _shot(tester, 'edit_person');
      await _tap(tester, 'customer-person-submit');

      expect(sent!.name, 'Rakesh Shah');
      expect(sent!.role, 'Manager');
      expect(sent!.phone, '9825011111');
      expect(sent!.email, 'manager@shreesaidairy.in');
      expect(
        find.text(
          'Nisha Mehta from our team will check it and let you know. Until '
          'then, your current details stay.',
        ),
        findsOneWidget,
      );
      await _tap(tester, 'customer-request-sent-done');
      expect(find.text('Our team for you'), findsOneWidget);
    });
  });

  group('My requests', () {
    testWidgets('waiting first, with who has it or the reply', (tester) async {
      await _home(tester, size: const Size(375, 1416));
      await _tap(tester, 'customer-action-requests');
      await _shot(tester, 'requests');
      // Tall enough for every card of the list to be built.
      tester.view.physicalSize = const Size(375, 3600);
      await tester.pumpAndSettle();

      expect(find.text('Complaint · bags left at the gate'), findsOneWidget);
      expect(
        find.text(
          'With Kiran Shah (Pickup Supervisor) · Follow-ups: 3, no answer '
          'since 18 Oct',
        ),
        findsOneWidget,
      );
      expect(find.text('With Nisha Mehta (IEC Executive)'), findsOneWidget);
      expect(
        find.text('Nisha Mehta: “Diwali pickups are already moved to 9 Nov.”'),
        findsOneWidget,
      );
      expect(find.text('Sent 22 Oct'), findsOneWidget);
      // A request that cannot be followed up has no buttons.
      expect(find.byKey(const Key('customer-follow-up-r-6')), findsNothing);

      double top(String title) => tester.getTopLeft(find.text(title)).dy;
      // The one ready to escalate, then the other waiting ones newest first,
      // then the answered ones newest first.
      expect(
        top('Complaint · bags left at the gate'),
        lessThan(top('Person at the pickup point')),
      );
      expect(
        top('Person at the pickup point'),
        lessThan(top('Schedule change')),
      );
      expect(
        top('Schedule change'),
        lessThan(top('Correction · pickup on 19 Oct')),
      );
      expect(top('Pause'), lessThan(top('Complaint · missed pickup')));
    });

    testWidgets('a filter shows only its requests', (tester) async {
      await _home(tester);
      await _tap(tester, 'customer-action-requests');

      await _tap(tester, 'customer-requests-filter-declined');
      expect(find.text('Pause'), findsOneWidget);
      expect(find.text('Schedule change'), findsNothing);

      await _tap(tester, 'customer-requests-filter-answered');
      expect(find.text('Complaint · missed pickup'), findsOneWidget);
      expect(find.text('Pause'), findsNothing);
    });

    testWidgets('Follow up counts one more and says so', (tester) async {
      CustomerRequest? followed;
      await _home(tester, onFollowUp: (request) async => followed = request);
      await _tap(tester, 'customer-action-requests');

      await _tap(tester, 'customer-follow-up-r-5');
      expect(followed!.id, 'r-5');
      expect(find.text('Follow-up sent'), findsOneWidget);
      expect(
        find.text(
          'We’ve reminded Nisha Mehta about your schedule change (follow-up '
          '2). If there’s still no answer after 3, you can take it to the '
          'Collection Head.',
        ),
        findsOneWidget,
      );
      await _tap(tester, 'customer-popup-ok');
      expect(
        find.text('With Nisha Mehta (IEC Executive) · Follow-ups: 2'),
        findsOneWidget,
      );
    });

    testWidgets('after three follow-ups it goes to the Collection Head', (
      tester,
    ) async {
      String? reason;
      await _home(
        tester,
        size: const Size(375, 812),
        onEscalate: (request, text) async => reason = text,
      );
      await _tap(tester, 'customer-action-requests');
      await _tap(tester, 'customer-escalate-r-7');

      expect(find.text('Escalate complaint'), findsOneWidget);
      expect(
        find.text('To the Collection Head · bags left at the gate'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Kiran Shah (Pickup Supervisor) has not answered after 3 '
          'follow-ups: 18, 19 and 21 Oct.',
        ),
        findsOneWidget,
      );
      bool canSend() =>
          tester
                  .widgetList(find.byKey(const Key('customer-escalate-submit')))
                  .single
              is! Container;
      // The docs: what is still wrong is optional on an escalation.
      expect(canSend(), isTrue);
      await tester.enterText(
        find.byKey(const Key('customer-escalate-text')),
        'Bags were left outside the gate on 16 Oct.',
      );
      await tester.pumpAndSettle();
      await _shot(tester, 'escalate');
      await _tap(tester, 'customer-escalate-submit');

      expect(reason, 'Bags were left outside the gate on 16 Oct.');
      expect(find.text('Sent to the Collection Head'), findsOneWidget);
      expect(
        find.text(
          'Arvind Desai, our Collection Head, can see your complaint and '
          'your 3 follow-ups. The reply will show in My requests.',
        ),
        findsOneWidget,
      );
      await _tap(tester, 'customer-popup-ok');
      // It is the Collection Head's now: no more buttons.
      expect(find.byKey(const Key('customer-escalate-r-7')), findsNothing);
      expect(
        find.textContaining('With Arvind Desai (Collection Head)'),
        findsOneWidget,
      );
    });

    testWidgets('with none it says so, and every count is 0', (tester) async {
      await _home(
        tester,
        data: CustomerHomeMockData.firstDay,
        size: const Size(375, 812),
      );
      await _tap(tester, 'customer-action-requests');

      expect(find.text('No requests yet'), findsOneWidget);
      expect(find.text('0'), findsNWidgets(5));
      await _shot(tester, 'requests_empty');
    });

    testWidgets('in the app, Follow up says Coming Soon until it can be '
        'saved', (tester) async {
      await _home(tester, live: true);
      await _tap(tester, 'customer-action-requests');
      await _tap(tester, 'customer-follow-up-r-5');

      expect(find.text('Follow-up sent'), findsNothing);
      expect(find.text('Coming Soon'), findsOneWidget);
      await _settleToast(tester);
    });
  });

  for (final locale in ['en', 'hi', 'gu']) {
    for (final width in [320.0, 390.0, 1024.0]) {
      testWidgets('no overflow in $locale at ${width.toInt()}', (tester) async {
        await _home(tester, locale: Locale(locale), size: Size(width, 900));
        await _tap(tester, 'customer-home-bell');
        expect(tester.takeException(), isNull);
      });
      testWidgets('no overflow on the account pages in $locale at '
          '${width.toInt()}', (tester) async {
        await _home(tester, locale: Locale(locale), size: Size(width, 900));
        await _tap(tester, 'customer-home-profile');
        expect(tester.takeException(), isNull);
        await _tap(tester, 'customer-profile-pickup-point');
        expect(tester.takeException(), isNull);
        await _tap(tester, 'customer-edit-person');
        expect(tester.takeException(), isNull);
      });
      testWidgets('no overflow in My requests in $locale at '
          '${width.toInt()}', (tester) async {
        await _home(tester, locale: Locale(locale), size: Size(width, 900));
        await _tap(tester, 'customer-action-requests');
        expect(tester.takeException(), isNull);
        await _tap(tester, 'customer-escalate-r-7');
        expect(tester.takeException(), isNull);
      });
    }
  }
}
