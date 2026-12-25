import 'package:customer/core/customer_assets.dart';
import 'package:customer/features/account/model/customer_account.dart';
import 'package:customer/features/collection/model/customer_collection.dart';
import 'package:customer/features/home/model/customer_home_data.dart';
import 'package:customer/features/pickups/model/customer_pickup_record.dart';

/// Sample data for previews and tests: the one story of the Figma frames
/// (Shree Sai Dairy, Thu 22 Oct 2026). The app never shows it.
abstract final class CustomerHomeMockData {
  static const _areas = [
    CustomerOption('area-adajan', 'Adajan'),
    CustomerOption('area-vesu', 'Vesu'),
    CustomerOption('area-pal', 'Pal'),
    CustomerOption('area-piplod', 'Piplod'),
    CustomerOption('area-athwa', 'Athwa'),
  ];
  static const _types = [
    CustomerOption('cat-hotel', 'Hotel'),
    CustomerOption('cat-dairy', 'Dairy'),
    CustomerOption('cat-society', 'Housing society'),
    CustomerOption('cat-shop', 'Shop'),
    CustomerOption('cat-office', 'Office'),
    CustomerOption('cat-other', 'Other'),
  ];

  static final _today = DateTime(2026, 10, 22);

  /// `--dart-define=CUSTOMER_FIRST_DAY=true` previews the new user's Home.
  static const _firstDay = bool.fromEnvironment('CUSTOMER_FIRST_DAY');

  static const _vehicle = 'GJ-05-AB-1234';
  static const _driver = 'Ramesh Patel';

  static CustomerPickupRecord _collected(
    String id,
    DateTime at,
    double milk,
    double cardboard, {
    List<CustomerPickupAsk> asks = const [],
    int photos = 0,
  }) => CustomerPickupRecord(
    id: id,
    date: DateTime(at.year, at.month, at.day),
    state: CustomerPickupState.collected,
    windowStart: '08:00',
    windowEnd: '10:00',
    vehicleNumber: _vehicle,
    driverName: _driver,
    collectedAt: at,
    items: [
      CustomerPickupItem(name: 'Milk pouch', kg: milk),
      CustomerPickupItem(name: 'Cardboard', kg: cardboard),
    ],
    photoCount: photos,
    asks: asks,
  );

  static CustomerPickupRecord _scheduled(String id, DateTime date) =>
      CustomerPickupRecord(
        id: id,
        date: date,
        state: CustomerPickupState.scheduled,
        windowStart: '08:00',
        windowEnd: '10:00',
      );

  /// The story of the Pickup List frames.
  static final pickups = <CustomerPickupRecord>[
    CustomerPickupRecord(
      id: 'p-1023',
      date: DateTime(2026, 10, 23),
      state: CustomerPickupState.scheduled,
      windowStart: '08:00',
      windowEnd: '10:00',
      vehicleNumber: _vehicle,
      driverName: _driver,
    ),
    CustomerPickupRecord(
      id: 'p-1024',
      date: DateTime(2026, 10, 24),
      state: CustomerPickupState.confirmed,
      isExtra: true,
      expectedKg: 80,
      windowStart: '11:00',
      windowEnd: '12:00',
    ),
    _scheduled('p-1026', DateTime(2026, 10, 26)),
    _scheduled('p-1028', DateTime(2026, 10, 28)),
    _collected('p-1021', DateTime(2026, 10, 21, 8, 42), 10, 8.5),
    _collected(
      'p-1019',
      DateTime(2026, 10, 19, 8, 35),
      9.5,
      10.5,
      photos: 2,
      asks: const [
        CustomerPickupAsk(
          kind: CustomerPickupAskKind.correction,
          status: CustomerPickupAskStatus.approved,
          text:
              'Cardboard 9.0 → 10.5 kg. Kiran Shah: “Corrected to 10.5 kg '
              'after checking the weighbridge slip.”',
        ),
      ],
    ),
    _collected(
      'p-1016',
      DateTime(2026, 10, 16, 8, 50),
      7.5,
      6.5,
      asks: const [
        CustomerPickupAsk(
          kind: CustomerPickupAskKind.complaint,
          status: CustomerPickupAskStatus.waiting,
        ),
      ],
    ),
    _collected('p-1015', DateTime(2026, 10, 15, 11, 5), 7, 6.5),
    CustomerPickupRecord(
      id: 'p-1014',
      date: DateTime(2026, 10, 14),
      state: CustomerPickupState.skipped,
      windowStart: '08:00',
      windowEnd: '10:00',
      skipReason: 'Vehicle breakdown',
      skipNote:
          'Kiran Shah: “We’ll come tomorrow, Thu 15 Oct, 8–10 am. Sorry for '
          'the trouble.”',
      nextDate: DateTime(2026, 10, 15),
      nextWindowStart: '08:00',
      nextWindowEnd: '10:00',
      asks: const [
        CustomerPickupAsk(
          kind: CustomerPickupAskKind.complaint,
          status: CustomerPickupAskStatus.answered,
        ),
      ],
    ),
  ];

  /// The story of the Notifications frame, at 9:41 on Thu 22 Oct.
  static final _now = DateTime(2026, 10, 22, 9, 41);

  static final notices = <CustomerNotice>[
    CustomerNotice(
      id: 'n-1',
      kind: CustomerNoticeKind.pickup,
      title: 'Pickup tomorrow',
      body: 'Fri 23 Oct, 8–10 am. Please keep the waste ready.',
      at: DateTime(2026, 10, 22, 9, 41),
      target: CustomerNoticeTarget.pickup,
      pickupId: 'p-1023',
    ),
    CustomerNotice(
      id: 'n-2',
      kind: CustomerNoticeKind.held,
      title: 'Pause declined',
      body: 'Nisha Mehta: “Diwali pickups are already moved to 9 Nov.”',
      at: DateTime(2026, 10, 22, 9, 31),
      target: CustomerNoticeTarget.requests,
    ),
    CustomerNotice(
      id: 'n-3',
      kind: CustomerNoticeKind.done,
      title: 'Pickup done',
      body: 'Wed 21 Oct · 18.5 kg collected. Tap to see the record.',
      at: DateTime(2026, 10, 21, 9, 12),
      target: CustomerNoticeTarget.pickup,
      pickupId: 'p-1021',
    ),
    CustomerNotice(
      id: 'n-4',
      kind: CustomerNoticeKind.done,
      title: 'Weight corrected',
      body: 'Pickup on Mon 19 Oct: Cardboard 9.0 → 10.5 kg.',
      at: DateTime(2026, 10, 20, 16, 30),
      target: CustomerNoticeTarget.pickup,
      pickupId: 'p-1019',
    ),
    CustomerNotice(
      id: 'n-5',
      kind: CustomerNoticeKind.pickup,
      title: 'Extra pickup confirmed',
      body: 'Sat 24 Oct, 11 am–12 pm. GJ-05-AB-1234 will come.',
      at: DateTime(2026, 10, 19, 18, 5),
      target: CustomerNoticeTarget.pickup,
      pickupId: 'p-1024',
    ),
    CustomerNotice(
      id: 'n-6',
      kind: CustomerNoticeKind.done,
      title: 'Milestone reached',
      body: '1 tonne recycled since March 2026. Thank you!',
      at: DateTime(2026, 10, 16, 19),
      target: CustomerNoticeTarget.collection,
    ),
    CustomerNotice(
      id: 'n-7',
      kind: CustomerNoticeKind.done,
      title: 'Reply from Kiran Shah',
      body: '“Sorry, the vehicle broke down. We came on 15 Oct.”',
      at: DateTime(2026, 10, 15, 11, 40),
      target: CustomerNoticeTarget.requests,
    ),
    CustomerNotice(
      id: 'n-8',
      kind: CustomerNoticeKind.held,
      title: 'Pickup skipped',
      body: 'Wed 14 Oct: vehicle breakdown. We’ll come tomorrow, Thu 15 Oct.',
      at: DateTime(2026, 10, 14, 10, 20),
      target: CustomerNoticeTarget.pickup,
      pickupId: 'p-1014',
    ),
  ];

  /// The story of the My requests frame.
  static final requests = <CustomerRequest>[
    CustomerRequest(
      id: 'r-7',
      title: 'Complaint · bags left at the gate',
      isComplaint: true,
      subject: 'bags left at the gate',
      status: CustomerRequestStatus.waiting,
      summary: 'Fri 16 Oct · bags left outside the gate after the pickup',
      withName: 'Kiran Shah',
      withRole: 'Pickup Supervisor',
      followUps: 3,
      followUpDates: [
        DateTime(2026, 10, 18),
        DateTime(2026, 10, 19),
        DateTime(2026, 10, 21),
      ],
      noAnswerSince: DateTime(2026, 10, 18),
      sentOn: DateTime(2026, 10, 16),
      canFollowUp: true,
    ),
    CustomerRequest(
      id: 'r-6',
      title: 'Person at the pickup point',
      subject: 'person at the pickup point',
      status: CustomerRequestStatus.waiting,
      summary: 'Mobile 98765 43214 → 98250 11111',
      withName: 'Nisha Mehta',
      withRole: 'IEC Executive',
      sentOn: DateTime(2026, 10, 22),
    ),
    CustomerRequest(
      id: 'r-5',
      title: 'Schedule change',
      subject: 'schedule change',
      status: CustomerRequestStatus.waiting,
      summary:
          'Mon, Wed, Fri → Weekdays (Mon–Sat), 8–10 am · Reason: more waste '
          'now',
      withName: 'Nisha Mehta',
      withRole: 'IEC Executive',
      followUps: 1,
      followUpDates: [DateTime(2026, 10, 21)],
      sentOn: DateTime(2026, 10, 21),
      canFollowUp: true,
    ),
    CustomerRequest(
      id: 'r-4',
      title: 'Correction · pickup on 19 Oct',
      subject: 'correction',
      status: CustomerRequestStatus.approved,
      summary: 'Cardboard 9.0 kg → 10.5 kg',
      reply:
          'Kiran Shah: “Corrected to 10.5 kg after checking the weighbridge '
          'slip.”',
      sentOn: DateTime(2026, 10, 19),
    ),
    CustomerRequest(
      id: 'r-3',
      title: 'Extra pickup',
      subject: 'extra pickup',
      status: CustomerRequestStatus.approved,
      summary: 'Sat 24 Oct, 11 am–12 pm · about 80 kg',
      reply: 'Kiran Shah: “GJ-05-AB-1234 will come.”',
      sentOn: DateTime(2026, 10, 18),
    ),
    CustomerRequest(
      id: 'r-2',
      title: 'Pause',
      subject: 'pause',
      status: CustomerRequestStatus.declined,
      summary: 'Sat 7 – Wed 11 Nov · Reason: festival / holiday',
      reply: 'Nisha Mehta: “Diwali pickups are already moved to 9 Nov.”',
      sentOn: DateTime(2026, 10, 16),
    ),
    CustomerRequest(
      id: 'r-1',
      title: 'Complaint · missed pickup',
      isComplaint: true,
      subject: 'missed pickup',
      status: CustomerRequestStatus.answered,
      summary: 'Wed 14 Oct',
      reply: 'Kiran Shah: “Sorry, the vehicle broke down. We came on 15 Oct.”',
      sentOn: DateTime(2026, 10, 14),
    ),
  ];

  static final _point = CustomerPickupPoint(
    photo: CustomerAssets.samplePhoto,
    category: 'Dairy',
    materialMode: 'Sorted',
    materialSummary: 'Sorted: milk pouch, cardboard',
    zone: 'South East',
    registeredOn: DateTime(2026, 3, 12),
    agreementTill: DateTime(2027, 3, 31),
    iecPhone: '98250 11223',
    supervisorPhone: '98765 43210',
    usualVehicle: 'GJ-05-AB-1234',
    routeName: 'Adajan Morning route',
    contactName: 'Rakesh Shah',
    contactRole: 'Manager',
    contactPhone: '98765 43214',
    contactEmail: 'manager@shreesaidairy.in',
    pendingChange: 'new mobile 98250 11111',
    address:
        'U 9, 10, Siddhgiri Tower, B/H Navyug College Rd, Adajan, Surat '
        '395009',
    lat: 21.1959,
    lng: 72.7933,
    addressLine: 'Adajan, Surat 395009',
    signedInWith: '+91 98250 44556',
    collectionHeadName: 'Arvind Desai',
    building: 'U 9, 10, Siddhgiri Tower',
    street: 'B/H Navyug College Rd',
    pinCode: '395009',
  );

  static CustomerHomeData get current => _firstDay ? firstDay : workingDay;

  static final workingDay = CustomerHomeData(
    today: _today,
    pickupPointName: 'Shree Sai Dairy',
    scheduleDays: 'Mon, Wed, Fri',
    area: 'Adajan',
    city: 'Surat',
    hasUnreadNotifications: true,
    collections: {
      CustomerPeriod.today: CustomerCollection.empty(
        CustomerPeriod.today,
        _today,
      ),
      CustomerPeriod.yesterday: CustomerCollection(
        period: CustomerPeriod.yesterday,
        from: DateTime(2026, 10, 21),
        to: DateTime(2026, 10, 21),
        totalKg: 18.5,
        pickups: 1,
        byItem: const [
          CustomerItemKg(name: 'Milk pouch', kg: 10.5),
          CustomerItemKg(name: 'Cardboard', kg: 8),
        ],
      ),
      CustomerPeriod.week: CustomerCollection(
        period: CustomerPeriod.week,
        from: DateTime(2026, 10, 19),
        to: DateTime(2026, 10, 25),
        totalKg: 34.5,
        pickups: 2,
        changePct: -8,
        previousFrom: DateTime(2026, 10, 12),
        chart: const [
          CustomerChartBar(label: 'Mon', kg: 16),
          CustomerChartBar(label: 'Tue'),
          CustomerChartBar(label: 'Wed', kg: 18.5),
          CustomerChartBar(label: 'Thu'),
          CustomerChartBar(label: 'Fri'),
          CustomerChartBar(label: 'Sat'),
          CustomerChartBar(label: 'Sun'),
        ],
        byItem: const [
          CustomerItemKg(name: 'Milk pouch', kg: 19.5),
          CustomerItemKg(name: 'Cardboard', kg: 15),
        ],
      ),
      CustomerPeriod.month: CustomerCollection(
        period: CustomerPeriod.month,
        from: DateTime(2026, 10),
        to: DateTime(2026, 10, 31),
        totalKg: 133,
        pickups: 9,
        changePct: 12,
        previousFrom: DateTime(2026, 9),
        chart: const [
          CustomerChartBar(label: '1–7 Oct', kg: 42),
          CustomerChartBar(label: '8–14 Oct', kg: 25),
          CustomerChartBar(label: '15–21 Oct', kg: 66),
          CustomerChartBar(label: '22–28 Oct'),
          CustomerChartBar(label: '29–31 Oct'),
        ],
        byItem: const [
          CustomerItemKg(name: 'Milk pouch', kg: 71),
          CustomerItemKg(name: 'Cardboard', kg: 62),
        ],
        waitingBarLabel: '22–28 Oct',
      ),
      CustomerPeriod.year: CustomerCollection(
        period: CustomerPeriod.year,
        from: DateTime(2026),
        to: DateTime(2026, 12, 31),
        totalKg: 1012,
        pickups: 78,
        chart: const [
          CustomerChartBar(label: 'Mar', kg: 96),
          CustomerChartBar(label: 'Apr', kg: 121),
          CustomerChartBar(label: 'May', kg: 134),
          CustomerChartBar(label: 'Jun', kg: 128),
          CustomerChartBar(label: 'Jul', kg: 140),
          CustomerChartBar(label: 'Aug', kg: 141),
          CustomerChartBar(label: 'Sep', kg: 119),
          CustomerChartBar(label: 'Oct', kg: 133),
        ],
        byItem: const [
          CustomerItemKg(name: 'Milk pouch', kg: 548),
          CustomerItemKg(name: 'Cardboard', kg: 464),
        ],
      ),
    },
    milestone: CustomerMilestone(
      reached: '1 tonne',
      since: DateTime(2026, 3),
      next: '2 tonnes',
    ),
    nextPickup: CustomerPickup(
      date: DateTime(2026, 10, 23),
      windowStart: '08:00',
      windowEnd: '10:00',
      vehicleNumber: 'GJ-05-AB-1234',
    ),
    lastPickup: CustomerLastPickup(date: DateTime(2026, 10, 21), kg: 18.5),
    waitingRequests: 3,
    supervisorName: 'Kiran Shah',
    closedDays: {DateTime(2026, 10, 25)},
    scheduleSummary: 'Mon, Wed, Fri · 8–10 am',
    scheduleWeekdays: const {1, 3, 5},
    iecName: 'Nisha Mehta',
    areas: _areas,
    businessTypes: _types,
    pickups: pickups,
    notices: notices,
    requests: requests,
    point: _point,
    now: _now,
    recentPickups: [
      CustomerPickupRef(
        id: 'p-1021',
        date: DateTime(2026, 10, 21),
        outcome: '18.5 kg',
      ),
      CustomerPickupRef(
        id: 'p-1019',
        date: DateTime(2026, 10, 19),
        outcome: '16.0 kg',
      ),
      CustomerPickupRef(
        id: 'p-1014',
        date: DateTime(2026, 10, 14),
        outcome: 'skipped',
      ),
    ],
  );

  /// A pickup point just approved: nothing collected, no pickup planned yet.
  static final firstDay = CustomerHomeData(
    today: _today,
    pickupPointName: 'Shree Sai Dairy',
    scheduleDays: 'Mon, Wed, Fri',
    area: 'Adajan',
    city: 'Surat',
    supervisorName: 'Kiran Shah',
    scheduleSummary: 'Mon, Wed, Fri · 8–10 am',
    scheduleWeekdays: const {1, 3, 5},
    iecName: 'Nisha Mehta',
    areas: _areas,
    businessTypes: _types,
    point: _point,
  );
}
