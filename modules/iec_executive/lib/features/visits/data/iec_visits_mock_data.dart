import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/features/visits/model/iec_lead.dart';

/// Static values of the "Log Visit" frames.
abstract final class IecVisitsMockData {
  /// `--dart-define=IEC_FIRST_DAY=true` shows the empty frame.
  static IecVisitsData get current =>
      const bool.fromEnvironment('IEC_FIRST_DAY') ? empty : visits;

  static const _areas = ['Adajan', 'Pal', 'Vesu'];
  static const _knownMobiles = {
    '9825043214': 'Shree Sai Dairy',
    '9825011111': 'Green Park Society',
  };

  /// The pin "Use current location" sets while there is no GPS here.
  static const pin = (lat: 21.1940, lng: 72.7920, area: 'Adajan');

  static final empty = IecVisitsData(
    today: DateTime(2026, 10, 22),
    leads: const [],
    areas: _areas,
    knownMobiles: _knownMobiles,
  );

  static final visits = IecVisitsData(
    today: DateTime(2026, 10, 22),
    areas: _areas,
    knownMobiles: _knownMobiles,
    leads: [
      IecLead(
        name: 'Hotel Rajdhani',
        type: IecLeadType.hotel,
        contact: 'Vikram Joshi',
        role: IecContactRole.manager,
        mobile: '98250 77881',
        address: 'Station Road, Adajan, Surat 395009',
        street: 'Station Road',
        area: 'Adajan',
        recommendedBy: 'Shree Sai Dairy',
        followUpOn: DateTime(2026, 10, 22),
        visits: [
          IecLeadVisit(
            date: DateTime(2026, 10, 19),
            state: IecLeadState.needsFollowUp,
            note: 'Manager wants to see the rate first. Come back Thursday.',
            photoAsset: IecAssets.sampleVisitPhoto,
          ),
          IecLeadVisit(
            date: DateTime(2026, 10, 16),
            state: IecLeadState.newLead,
            note:
                'Recommended by Shree Sai Dairy. The manager was away; left '
                'our number.',
          ),
        ],
      ),
      IecLead(
        name: 'Annapurna Sweets',
        type: IecLeadType.shop,
        contact: 'Meena Patel',
        role: IecContactRole.owner,
        mobile: '98252 61840',
        address: 'VIP Road, Vesu, Surat 395007',
        street: 'VIP Road',
        area: 'Vesu',
        followUpOn: DateTime(2026, 10, 26),
        visits: [
          IecLeadVisit(
            date: DateTime(2026, 10, 22),
            state: IecLeadState.newLead,
            note: 'Cardboard boxes every day. The owner is back on Monday.',
          ),
        ],
      ),
      IecLead(
        name: 'Shanti Nagar Society',
        type: IecLeadType.housingSociety,
        contact: 'Ramesh Iyer',
        role: IecContactRole.secretary,
        mobile: '98251 34567',
        address: 'Pal Gam Road, Pal, Surat 395009',
        street: 'Pal Gam Road',
        area: 'Pal',
        visits: [
          IecLeadVisit(
            date: DateTime(2026, 10, 21),
            state: IecLeadState.notInterested,
            reason: IecNoReason.hasBuyer,
            note: 'Already sells to a local kabadiwala every week.',
          ),
        ],
      ),
    ],
  );
}
