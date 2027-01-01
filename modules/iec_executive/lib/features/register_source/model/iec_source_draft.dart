import 'package:flutter/material.dart';
import 'package:iec_executive/features/visits/model/iec_lead.dart';

/// Static choices of the form until the server's lists are here.
const iecWarehouses = ['Sachin Warehouse', 'Pandesara Warehouse'];
const iecSourceItems = [
  'Cardboard',
  'Milk pouch',
  'PET bottles',
  'HDPE',
  'Mixed paper',
  'E-waste',
];

enum IecPickupPattern { weekly, oneTime, daily, onCall }

enum IecTimeWindow { anyTime, morning, afternoon, evening, custom }

enum IecMaterialMode { sorted, mixed }

enum IecPaymentType { none, perKg, fixed }

enum IecPayWhen { monday, saturday, monthStart, monthEnd }

enum IecPayMethod { cash, upi, bank }

/// The server's lists; the form uses its sample lists without them.
class IecSourceOptions {
  const IecSourceOptions({
    this.categories = const [],
    this.areas = const [],
    this.warehouses = const [],
    this.items = const [],
  });

  final List<IecChoice> categories;
  final List<IecChoice> areas;
  final List<IecChoice> warehouses;
  final List<IecChoice> items;
}

/// A temporary event point ends within this many days.
const iecEventMaxDays = 60;

/// The largest rate per kg and fixed amount the server takes.
const iecMaxRate = 10000.0;
const iecMaxFixedAmount = 10000000.0;

/// What the server takes as a UPI ID, an account number and an IFSC.
final iecUpiPattern = RegExp(r'^[\w.\-]{2,}@[A-Za-z][A-Za-z\d.\-]+$');
final iecAccountPattern = RegExp(r'^\d{6,20}$');
final iecIfscPattern = RegExp(r'^[A-Za-z]{4}0[A-Za-z0-9]{6}$');

/// Everything "Register a source" collects. Widgets listen to it.
class IecSourceDraft extends ChangeNotifier {
  IecSourceDraft({required this.today, this.lead, this.options}) {
    final from = lead;
    if (from != null) {
      business.text = from.name;
      type = from.type;
      contact.text = from.contact;
      role = from.role;
      final digits = from.mobile.replaceAll(RegExp(r'\D'), '');
      // Without the +91 the server may send.
      mobile.text = digits.length > 10
          ? digits.substring(digits.length - 10)
          : digits;
      // The lead's visit already pinned it.
      if (options == null) {
        pinned = true;
        area = from.area;
      } else {
        area = from.area.isEmpty ? null : from.area;
        // What the visit wrote down goes along: address and pin.
        address = from.address.trim();
        if (from.lat != null && from.lng != null) {
          lat = from.lat;
          lng = from.lng;
          pinned = true;
        }
        category = options!.categories
            .where((c) => c.name == from.categoryName)
            .firstOrNull;
      }
    }
    for (final controller in _controllers) {
      controller.addListener(notifyListeners);
    }
  }

  final DateTime today;
  final IecLead? lead;
  final IecSourceOptions? options;

  bool get live => options != null;

  /// The chosen server category, and the pin read from GPS.
  IecChoice? category;
  double? lat;
  double? lng;

  /// Set when an existing registration is edited.
  String? sourceId;
  String address = '';
  String notes = '';
  List<String> photoUrls = const [];

  final business = TextEditingController();
  final contact = TextEditingController();
  final mobile = TextEditingController();
  final email = TextEditingController();
  final rate = TextEditingController();
  final amount = TextEditingController();
  final upiId = TextEditingController();
  final bankName = TextEditingController();
  final accountName = TextEditingController();
  final accountNumber = TextEditingController();
  final ifsc = TextEditingController();
  final gstin = TextEditingController();
  final pan = TextEditingController();

  IecLeadType? type;
  IecContactRole? role;
  bool pinned = false;
  String? area;
  String? warehouse;

  IecPickupPattern? pattern;

  /// ISO weekdays, 1 Monday … 7 Sunday.
  final days = <int>{};
  IecTimeWindow? window;
  TimeOfDay? windowFrom;
  TimeOfDay? windowTo;

  /// "Starting from", or the date of a one-time pickup.
  DateTime? startsOn;
  DateTime? eventEndsOn;
  bool allowsExtra = true;

  IecMaterialMode? material;
  final items = <String>{};

  IecPaymentType payment = IecPaymentType.none;
  IecPayWhen? payWhen;
  IecPayMethod? method;

  String? agreementFile;
  DateTime? agreementTill;

  /// The one open dropdown.
  String? open;

  List<TextEditingController> get _controllers => [
    business,
    contact,
    mobile,
    email,
    rate,
    amount,
    upiId,
    bankName,
    accountName,
    accountNumber,
    ifsc,
    gstin,
    pan,
  ];

  void update(VoidCallback change) {
    change();
    notifyListeners();
  }

  void toggle(String id) => update(() => open = open == id ? null : id);

  bool get isEvent => live
      ? (category?.name.toLowerCase().contains('event') ?? false)
      : type == IecLeadType.event;

  List<String> get warehouseNames =>
      live ? [for (final w in options!.warehouses) w.name] : iecWarehouses;

  List<String> get itemNames =>
      live ? [for (final i in options!.items) i.name] : iecSourceItems;

  bool _filled(TextEditingController c) => c.text.trim().isNotEmpty;

  /// Whether each card of the form is filled; [complete] needs them all.
  bool get businessComplete =>
      _filled(business) && (live ? category != null : type != null);

  bool get personComplete =>
      _filled(contact) && mobile.text.length == 10 && !emailInvalid;

  // What is typed but cannot be sent. An empty box is not wrong here: the
  // missing line over Submit says it is still to fill.

  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@.]{2,}$');
  static final _gstin = RegExp(r'^\d{2}[A-Z]{5}\d{4}[A-Z][A-Z\d][A-Z][A-Z\d]$');
  static final _pan = RegExp(r'^[A-Z]{5}\d{4}[A-Z]$');

  bool _wrong(TextEditingController c, RegExp pattern) =>
      _filled(c) && !pattern.hasMatch(c.text.trim());

  bool get emailInvalid => _wrong(email, _email);
  bool get gstinInvalid => _wrong(gstin, _gstin);
  bool get panInvalid => _wrong(pan, _pan);

  /// A GSTIN holds its owner's PAN (the server's `GSTIN_PAN_MISMATCH`).
  bool get gstinPanMismatch =>
      _filled(gstin) &&
      _filled(pan) &&
      !gstinInvalid &&
      !panInvalid &&
      gstin.text.trim().substring(2, 12) != pan.text.trim();

  bool get documentsValid => !gstinInvalid && !panInvalid && !gstinPanMismatch;

  bool get upiInvalid => _wrong(upiId, iecUpiPattern);
  bool get accountInvalid => _wrong(accountNumber, iecAccountPattern);
  bool get ifscInvalid => _wrong(ifsc, iecIfscPattern);

  /// The server takes a start of today or later (`DATE_IN_PAST`).
  bool get startPassed => startsOn != null && startsOn!.isBefore(today);

  /// An event pickup point that is not one day only has an end.
  bool get needsEventEnd =>
      isEvent &&
      pattern != IecPickupPattern.oneTime &&
      pattern != IecPickupPattern.onCall;

  /// The end must be after the start and at most [iecEventMaxDays] later.
  bool get eventEndInvalid {
    final start = startsOn, end = eventEndsOn;
    if (!needsEventEnd || start == null || end == null) return false;
    final days = DateTime.utc(
      end.year,
      end.month,
      end.day,
    ).difference(DateTime.utc(start.year, start.month, start.day)).inDays;
    return days < 1 || days > iecEventMaxDays;
  }

  bool get windowInvalid =>
      window == IecTimeWindow.custom &&
      windowFrom != null &&
      windowTo != null &&
      !windowTo!.isAfter(windowFrom!);

  /// An on-call pickup point has no time window.
  bool get needsWindow => pattern != IecPickupPattern.onCall;

  bool get locationComplete =>
      pinned && (!live || area != null) && warehouse != null;

  bool get materialComplete =>
      material != null &&
      (material != IecMaterialMode.sorted || items.isNotEmpty);

  bool get scheduleComplete =>
      pattern != null &&
      !(live && isEvent && pattern == IecPickupPattern.onCall) &&
      (pattern != IecPickupPattern.weekly || days.isNotEmpty) &&
      (!needsWindow ||
          (window != null &&
              (window != IecTimeWindow.custom ||
                  (windowFrom != null &&
                      windowTo != null &&
                      !windowInvalid)))) &&
      startsOn != null &&
      !startPassed &&
      (!needsEventEnd || (eventEndsOn != null && !eventEndInvalid));

  /// The server's limits: a rate per kg, or an amount each payment day.
  double get maxFigure =>
      payment == IecPaymentType.perKg ? iecMaxRate : iecMaxFixedAmount;

  bool get paymentComplete {
    if (payment == IecPaymentType.none) return true;
    final figure = payment == IecPaymentType.perKg ? rate : amount;
    final value = double.tryParse(figure.text.trim()) ?? 0;
    if (value <= 0 || value > maxFigure) return false;
    if (payWhen == null) return false;
    return switch (method) {
      null => false,
      IecPayMethod.cash => true,
      IecPayMethod.upi => _filled(upiId) && !upiInvalid,
      IecPayMethod.bank =>
        _filled(bankName) &&
            _filled(accountName) &&
            _filled(accountNumber) &&
            !accountInvalid &&
            _filled(ifsc) &&
            !ifscInvalid,
    };
  }

  /// Whether "Submit for approval" can be pressed.
  bool get complete =>
      businessComplete &&
      personComplete &&
      locationComplete &&
      scheduleComplete &&
      materialComplete &&
      paymentComplete &&
      documentsValid;

  /// The next [count] pickup days from the start date.
  List<DateTime> nextPickups([int count = 5]) {
    final start = startsOn;
    if (start == null || pattern == null) return const [];
    if (pattern == IecPickupPattern.oneTime) return [start];
    if (pattern == IecPickupPattern.onCall) return const [];
    if (pattern == IecPickupPattern.weekly && days.isEmpty) return const [];
    final found = <DateTime>[];
    for (var i = 0; found.length < count && i < 70; i++) {
      final day = DateTime(start.year, start.month, start.day + i);
      if (eventEndsOn != null && isEvent && day.isAfter(eventEndsOn!)) break;
      if (pattern == IecPickupPattern.daily || days.contains(day.weekday)) {
        found.add(day);
      }
    }
    return found;
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }
}
