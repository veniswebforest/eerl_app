import 'package:intl/intl.dart';
import 'package:pickup_supervisor/core/data/outbound_live_session.dart';
import 'package:pickup_supervisor/features/cash_payments/model/cash_payments_models.dart';

/// Pickup points to pay, from SQLite (`source_dues` and the payment terms
/// in force): what each is owed, its next payment day and how it is paid.
class LivePointsToPay {
  const LivePointsToPay({
    required this.points,
    required this.cashInHand,
    required this.today,
  });

  final List<PickupPointToPay> points;

  /// `sync_meta.outbound_cash_balance`, in whole rupees.
  final int cashInHand;
  final DateTime today;

  static Future<LivePointsToPay> load(OutboundLiveSession session) async {
    final q = session.queries;
    final today = DateTime.parse(session.clock.today);
    final points = <PickupPointToPay>[];
    for (final d in await q.sourceDues()) {
      final owed = ((d['balance'] as num?) ?? 0).round();
      if (owed <= 0) continue;
      final sourceId = d['id']! as String;
      final terms = await q.paymentTermsInForce(sourceId);
      final point = await q.pickupPointDetail(sourceId);
      final due = DateTime.tryParse(d['next_due_on'] as String? ?? '');
      final lastPaid = DateTime.tryParse(d['last_paid_on'] as String? ?? '');
      points.add(
        PickupPointToPay(
          sourceId: sourceId,
          name: d['name'] as String? ?? '',
          type: point?['material_mode'] == 'SORTED' ? 'Sorted' : 'Mixed',
          rate: terms?['type'] == 'FIXED'
              ? PayRate.fixed
              : terms?['per_kg_mode'] == 'PER_ITEM'
              ? PayRate.perItem
              : PayRate.perKg,
          rateAmount:
              ((terms?['rate_per_kg'] ?? terms?['fixed_amount']) as num?)
                  ?.round(),
          schedule: terms?['period'] == 'WEEKLY'
              ? PaySchedule.weekly
              : terms?['due_month_day'] == -1
              ? PaySchedule.monthlyLastDay
              : PaySchedule.monthly30th,
          weekday: (terms?['due_weekday'] as num?)?.toInt(),
          method: switch (terms?['method']) {
            'UPI' => PayMethod.upi,
            'BANK' => PayMethod.bank,
            _ => PayMethod.cash,
          },
          owed: owed,
          due: due == null ? '—' : DateFormat('d MMM').format(due),
          dueToday: due != null && !due.isAfter(today),
          lastPaid: lastPaid == null
              ? null
              : DateFormat('d MMM').format(lastPaid),
        ),
      );
    }
    return LivePointsToPay(
      points: points,
      cashInHand: (await q.cashInHand()).round(),
      today: today,
    );
  }
}
