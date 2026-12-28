import 'package:customer/features/account/model/customer_account.dart';
import 'package:customer/features/collection/model/customer_collection.dart';
import 'package:customer/features/pickups/model/customer_pickup_record.dart';

/// The next pickup as Home shows it.
class CustomerPickup {
  const CustomerPickup({
    required this.date,
    this.windowStart,
    this.windowEnd,
    this.vehicleNumber,
  });

  final DateTime date;

  /// `HH:MM`; both null = any time.
  final String? windowStart;
  final String? windowEnd;

  /// The usual vehicle of the pickup point's route; null on no route.
  final String? vehicleNumber;
}

/// A choice the server gives: its id and the name to show.
class CustomerOption {
  const CustomerOption(this.id, this.name);

  final String id;
  final String name;
}

/// A pickup a complaint can name.
class CustomerPickupRef {
  const CustomerPickupRef({
    required this.id,
    required this.date,
    required this.outcome,
  });

  final String id;
  final DateTime date;

  /// "skipped", "18.5 kg": shown as it is after the day.
  final String outcome;
}

/// The last collected pickup.
class CustomerLastPickup {
  const CustomerLastPickup({required this.date, required this.kg});

  final DateTime date;
  final double kg;
}

/// What the Customer's Home and My collection show.
class CustomerHomeData {
  const CustomerHomeData({
    required this.today,
    required this.pickupPointName,
    this.scheduleDays,
    this.area,
    this.city,
    this.hasUnreadNotifications = false,
    this.collections = const {},
    this.milestone,
    this.nextPickup,
    this.lastPickup,
    this.waitingRequests = 0,
    this.supervisorName,
    this.extraAllowed = true,
    this.closedDays = const {},
    this.pausedDays = const {},
    this.scheduleSummary,
    this.scheduleToCome,
    this.scheduleToComeFrom,
    this.scheduleWeekdays = const {},
    this.iecName,
    this.recentPickups = const [],
    this.areas = const [],
    this.businessTypes = const [],
    this.pickups = const [],
    this.notices = const [],
    this.requests = const [],
    this.point = const CustomerPickupPoint(),
    this.now,
  });

  /// Nothing downloaded yet.
  const CustomerHomeData.empty(this.today)
    : pickupPointName = '',
      scheduleDays = null,
      area = null,
      city = null,
      hasUnreadNotifications = false,
      collections = const {},
      milestone = null,
      nextPickup = null,
      lastPickup = null,
      waitingRequests = 0,
      supervisorName = null,
      extraAllowed = true,
      closedDays = const {},
      pausedDays = const {},
      scheduleSummary = null,
      scheduleToCome = null,
      scheduleToComeFrom = null,
      scheduleWeekdays = const {},
      iecName = null,
      recentPickups = const [],
      areas = const [],
      businessTypes = const [],
      pickups = const [],
      notices = const [],
      requests = const [],
      point = const CustomerPickupPoint(),
      now = null;

  final DateTime today;
  final String pickupPointName;

  /// "Mon, Wed, Fri".
  final String? scheduleDays;
  final String? area;
  final String? city;
  final bool hasUnreadNotifications;

  /// What was collected, by period; a missing period shows as empty.
  final Map<CustomerPeriod, CustomerCollection> collections;

  /// Null until the first milestone is passed.
  final CustomerMilestone? milestone;
  final CustomerPickup? nextPickup;
  final CustomerLastPickup? lastPickup;

  /// The customer's own requests still waiting for an answer.
  final int waitingRequests;

  /// The Pickup Supervisor who decides an extra pickup.
  final String? supervisorName;

  /// False when the pickup point may not ask for extra pickups or is
  /// paused: the Extra pickup tile goes and a line says to call instead.
  final bool extraAllowed;

  /// Warehouse holidays and days inside a pause (date only): an extra pickup
  /// cannot be asked for on them.
  final Set<DateTime> closedDays;
  final Set<DateTime> pausedDays;

  /// "Mon, Wed, Fri · 8–10 am": shown as it is.
  final String? scheduleSummary;

  /// An approved schedule change that has not started yet, and its first
  /// day: until then [scheduleSummary] still reads the old schedule.
  final String? scheduleToCome;
  final DateTime? scheduleToComeFrom;

  /// The schedule's weekdays (1 = Monday … 7 = Sunday), to say which pickups
  /// a pause calls off.
  final Set<int> scheduleWeekdays;

  /// The IEC Executive who looks after the pickup point: checks schedule
  /// changes and pauses.
  final String? iecName;

  /// Recent pickups a complaint can be about, newest first.
  final List<CustomerPickupRef> recentPickups;

  /// The company's areas and the kinds of business (`areas`,
  /// `source_categories`), for Recommend a business.
  final List<CustomerOption> areas;
  final List<CustomerOption> businessTypes;

  /// Every pickup on the phone, upcoming and past, in any order.
  final List<CustomerPickupRecord> pickups;

  /// The customer's notifications and own requests, in any order.
  final List<CustomerNotice> notices;
  final List<CustomerRequest> requests;

  /// The pickup point's details.
  final CustomerPickupPoint point;

  /// The moment "Just now" is counted from; [today] at midnight when null.
  final DateTime? now;

  CustomerCollection collection(CustomerPeriod period) =>
      collections[period] ?? CustomerCollection.empty(period, today);
}
