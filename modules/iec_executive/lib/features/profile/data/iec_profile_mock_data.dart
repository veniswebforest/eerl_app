import 'package:iec_executive/features/profile/model/iec_profile.dart';

/// Static values of the "Profile" frames.
abstract final class IecProfileMockData {
  static const _firstDay = bool.fromEnvironment('IEC_FIRST_DAY');

  static final profile = IecProfile(
    name: 'Nisha Mehta',
    areas: const ['Adajan', 'Vesu', 'Pal'],
    mobile: '+91 98250 11223',
    headName: 'Arvind Desai',
    headPhone: '98250 22233',
    signedInUntil: DateTime(2026, 11, 6),
  );

  static const unsent = _firstDay
      ? IecUnsent()
      : IecUnsent(visits: 2, registrations: 1);

  /// Notification texts arrive from the server as they are.
  static const notifications = _firstDay ? IecNotifications() : _sample;

  static const _sample = IecNotifications(
    today: [
      IecNote(
        kind: IecNoteKind.offline,
        title: 'Offline',
        message: 'What you save is sent when you’re back online.',
        time: 'Just now',
      ),
      IecNote(
        kind: IecNoteKind.done,
        title: 'Kiran Shah answered',
        message:
            'Pause pickups for Sunrise School: approved. “Done. No pickups on '
            'those days.”',
        time: '10 min ago',
        target: IecNoteTarget.myRequests,
      ),
      IecNote(
        kind: IecNoteKind.done,
        title: 'Everything is sent',
        message: '2 visits and 1 registration were sent.',
        time: '9:40 am',
      ),
      IecNote(
        kind: IecNoteKind.due,
        title: '3 follow-ups due today',
        message: 'Hotel Rajdhani and 2 more. Open My visits.',
        time: '8:00 am',
        target: IecNoteTarget.myVisits,
      ),
    ],
    earlier: [
      IecNote(
        kind: IecNoteKind.done,
        title: 'Registration approved',
        message: 'Krishna Kirana Store goes to Kiran Shah (Pickup Supervisor).',
        time: 'Wed 21 Oct, 4:30 pm',
        target: IecNoteTarget.registrations,
      ),
      IecNote(
        kind: IecNoteKind.rejected,
        title: 'Registration rejected',
        message:
            'Vesu Heights Society: “The pin is on the main road. Place it on '
            'the society gate.”',
        time: 'Tue 20 Oct, 6:10 pm',
        target: IecNoteTarget.registrations,
      ),
    ],
  );
}
