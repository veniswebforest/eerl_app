/// The periods My collection can show. Home offers all but [yesterday].
enum CustomerPeriod { today, yesterday, week, month, year }

/// One bar of the chart.
class CustomerChartBar {
  const CustomerChartBar({required this.label, this.kg});

  final String label;

  /// Null = nothing collected in it (yet): a flat grey bar and a dash.
  final double? kg;
}

/// Kg of one material.
class CustomerItemKg {
  const CustomerItemKg({required this.name, required this.kg});

  final String name;
  final double kg;
}

/// What the warehouse approved in one period (`GET /source/collection`).
class CustomerCollection {
  const CustomerCollection({
    required this.period,
    required this.from,
    required this.to,
    this.totalKg = 0,
    this.pickups = 0,
    this.changePct,
    this.previousFrom,
    this.chart = const [],
    this.byItem = const [],
    this.waitingBarLabel,
  });

  /// Nothing collected in the period that holds [day].
  CustomerCollection.empty(this.period, DateTime day)
    : from = day,
      to = day,
      totalKg = 0,
      pickups = 0,
      changePct = null,
      previousFrom = null,
      chart = const [],
      byItem = const [],
      waitingBarLabel = null;

  final CustomerPeriod period;
  final DateTime from;
  final DateTime to;
  final double totalKg;
  final int pickups;

  /// Against the whole period before; null when that period had nothing.
  final int? changePct;

  /// The first day of the period before, to name it ("September").
  final DateTime? previousFrom;

  /// Empty for today and yesterday.
  final List<CustomerChartBar> chart;
  final List<CustomerItemKg> byItem;

  /// The running bar with no pickup yet, named under the chart.
  final String? waitingBarLabel;

  bool get isEmpty => pickups == 0;
}

/// The milestone the customer has passed and the one that comes next.
class CustomerMilestone {
  const CustomerMilestone({
    required this.reached,
    required this.since,
    this.next,
  });

  /// As the server words it: "1 tonne", "250 kg".
  final String reached;

  /// The first pickup's month.
  final DateTime since;

  /// "2 tonnes"; null after the last one.
  final String? next;
}
