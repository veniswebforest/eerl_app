import 'dart:convert';

import 'package:eerl_app/core/local_database/app_database.dart';
import 'package:eerl_app/core/local_database/database_tables.dart';
import 'package:eerl_app/features/outbound/data/outbound_clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iec_executive/features/live/iec_live_data.dart';
import 'package:iec_executive/features/live/iec_live_registrations.dart';
import 'package:iec_executive/features/register_source/model/iec_source_draft.dart';
import 'package:iec_executive/features/registrations/model/iec_registration.dart';
import 'package:iec_executive/l10n/generated/iec_localizations_en.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:path/path.dart' as p;
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// 2026-11-27 10:00 IST.
final _clock = OutboundClock(now: () => DateTime.utc(2026, 11, 27, 4, 30));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final db = AppDatabase.instance;
  late String path;

  setUpAll(() async {
    await initializeDateFormatting('en');
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    path = p.join(await getDatabasesPath(), 'iec_live_registration_test.db');
    AppDatabase.setDatabasePathForTesting(path);
    await deleteDatabase(path);
  });

  tearDownAll(() async {
    await db.closeForTesting();
    AppDatabase.setDatabasePathForTesting(null);
    await deleteDatabase(path);
  });

  setUp(() async {
    await db.clearDatabaseOnLogout();
    await db.insert('cities', {'id': 'c1', 'name': 'Surat'});
    await db.insert('areas', {
      'id': 'a1',
      'city_id': 'c1',
      'name': 'Adajan',
      'pin_codes': '[]',
    });
    await db.insert('source_categories', {'id': 'k1', 'name': 'Hotel'});
    await db.insert('warehouses', {
      'id': 'w1',
      'name': 'Sachin',
      'code': 'SCH',
    });
  });

  test('a submitted form is stored, queued and can be edited', () async {
    final live = OutboundLiveSession.forTesting(
      actor: const OutboundActor(id: 'u-iec', name: 'Nisha', phone: '900'),
      database: db,
      clock: _clock,
    );
    final options = (await IecLiveData.load(live)).options;
    expect(options.warehouses.single.name, 'Sachin');

    final form = IecSourceDraft(today: DateTime(2026, 11, 27), options: options)
      ..category = options.categories.single
      ..pinned = true
      ..lat = 21.19
      ..lng = 72.79
      ..area = 'Adajan'
      ..warehouse = 'Sachin'
      ..pattern = IecPickupPattern.weekly
      ..window = IecTimeWindow.morning
      ..startsOn = DateTime(2026, 11, 30)
      ..material = IecMaterialMode.mixed
      ..payment = IecPaymentType.perKg
      ..payWhen = IecPayWhen.monday
      ..method = IecPayMethod.cash;
    form.days.addAll([4, 1]);
    form.business.text = 'Hotel Sagar';
    form.contact.text = 'Vikram';
    form.mobile.text = '9825077881';
    form.rate.text = '12';
    form.address = 'Station Road, Surat';
    form.email.text = 'Owner@Sagar.in';
    form.gstin.text = '24ABCDE1234F1Z5';
    form.pan.text = 'ABCDE1234F';
    expect(form.complete, isTrue);

    await IecLiveRegistrations.save(live, form, IecLocalizationsEn());

    final item = (await db.query(DatabaseTables.outbox)).single;
    expect(item['kind'], 'source_save');
    final body = jsonDecode('${item['body']}') as Map;
    expect(body['categoryId'], 'k1');
    expect(body['areaId'], 'a1');
    expect(body['warehouseId'], 'w1');
    expect(body['materialMode'], 'MIXED');
    expect(body.containsKey('itemIds'), isFalse);
    expect(body['address'], 'Station Road, Surat');
    expect(body['contactEmail'], 'owner@sagar.in');
    expect(body['gstin'], '24ABCDE1234F1Z5');
    expect(body['pan'], 'ABCDE1234F');
    expect(body['schedule'], {
      'id': isA<String>(),
      'pattern': 'WEEKLY',
      'weekdays': [1, 4],
      'slots': [
        {'start': '08:00', 'end': '12:00'},
      ],
      'startsOn': '2026-11-30',
      'allowsExtra': true,
    });
    expect(body['paymentTerms'], {
      'id': isA<String>(),
      'type': 'PER_KG',
      'perKgMode': 'ONE_RATE',
      'ratePerKg': 12.0,
      'period': 'WEEKLY',
      'dueWeekday': 1,
      'method': 'CASH',
    });

    final row = (await IecLiveData.load(live)).registrations.single;
    expect(row.status, IecRegistrationStatus.waiting);
    expect(row.name, 'Hotel Sagar');
    expect(row.warehouse, 'Sachin');
    final again = row.form!;
    expect(again.sourceId, row.id);
    expect(again.days, {1, 4});
    expect(again.window, IecTimeWindow.morning);
    expect(again.payment, IecPaymentType.perKg);
    expect(again.complete, isTrue);
    // A rejected registration is sent again with everything it had.
    expect(again.rate.text, '12');
    expect(again.address, 'Station Road, Surat');
    expect(again.gstin.text, '24ABCDE1234F1Z5');
    expect(again.pan.text, 'ABCDE1234F');
    expect(row.documents, '24ABCDE1234F1Z5 · ABCDE1234F');
  });
}
