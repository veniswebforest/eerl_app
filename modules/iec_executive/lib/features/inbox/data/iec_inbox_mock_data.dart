import 'package:iec_executive/features/inbox/model/iec_inbox_data.dart';
import 'package:iec_executive/features/request/model/iec_request_review.dart';

/// Static figures of the two Inbox frames.
abstract final class IecInboxMockData {
  static const _previewFirstDay = bool.fromEnvironment('IEC_FIRST_DAY');

  static IecInboxData get current => _previewFirstDay ? empty : requests;

  static final requests = IecInboxData(
    toApprove: [
      IecInboxRequest(
        kind: IecRequestKind.scheduleChange,
        sourceName: 'Shree Sai Dairy',
        detail: 'Mon, Wed, Fri → Weekdays (Mon–Sat) · Reason: more waste now',
        sentOn: DateTime(2026, 10, 21),
        review: IecRequestReview(
          askedBy: 'Rakesh Shah · Manager · 98765 43214',
          sentAt: DateTime(2026, 10, 21, 18, 10),
          change: IecValueChange(
            now: 'Mon, Wed, Fri · 8–10 am',
            nowCategory: IecScheduleCategory.weekly,
            askedFor: 'Weekdays (Mon–Sat) · 8–10 am',
            askedCategory: IecScheduleCategory.daily,
            reason: 'More waste now',
            note:
                '“We now have waste every day; three days a week is not enough.”',
            from: DateTime(2026, 10, 26),
            supervisorName: 'Kiran Shah',
            routeName: 'Adajan Morning',
          ),
        ),
      ),
      IecInboxRequest(
        kind: IecRequestKind.locationChange,
        sourceName: 'Green Park Society',
        detail: 'New pin and address: gate moved to the back lane',
        sentOn: DateTime(2026, 10, 22),
        review: IecRequestReview(
          askedBy: 'Mehul Patel · Secretary · 98980 45612',
          sentAt: DateTime(2026, 10, 22, 11, 5),
          change: const IecLocationChange(
            roadName: 'Pal Gam Road',
            placeName: 'Green Park Society',
            nowPlace: 'Main gate, Pal Gam Road',
            askedPlace: 'Back lane gate',
            distanceMeters: 80,
            newAddress:
                'Back lane gate, Green Park Society, Pal Gam Road, Pal, Surat 395009',
            areaName: 'Pal',
            supervisorName: 'Kiran Shah',
          ),
        ),
      ),
      IecInboxRequest(
        kind: IecRequestKind.personAtPickupPoint,
        sourceName: 'Shree Sai Dairy',
        detail: 'Mobile 98765 43214 → 98250 11111',
        sentOn: DateTime(2026, 10, 22),
        review: IecRequestReview(
          askedBy: 'Rakesh Shah · Manager · 98765 43214',
          sentAt: DateTime(2026, 10, 22, 9, 30),
          change: const IecValueChange(
            now: 'Rakesh Shah · 98765 43214',
            askedFor: '98250 11111',
          ),
        ),
      ),
    ],
    complaints: 1,
    escalations: 1,
    recommendations: 1,
    done: 12,
  );

  /// A new IEC Executive whose sources have not sent anything yet.
  static const empty = IecInboxData(toApprove: []);
}
