import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:flutter_test/flutter_test.dart';

/// QA report, App 11 and App 25 (29 Dec 2026): a sample name stood for the
/// person, and the server's weight-gap mark was held but never shown.
void main() {
  CollectionModel collection(Map<String, Object?> more) =>
      CollectionModel.fromMap({
        'id': 'c-1',
        'center_id': 'center-1',
        'agent_id': 'agent-1',
        'agent_name': 'Amit Sharma',
        'channel': 'D2D',
        'status': 'SUBMITTED',
        'handover_photo_urls': '[]',
        'updated_at': '2026-12-30T05:00:00.000Z',
        'sync_state': 'synced',
        ...more,
      });

  test('the person is the ragpicker at a Ramp, the labourer at an MRF, the '
      'driver Door to door', () {
    expect(
      collection({'channel': 'RAMP', 'ragpicker_name': 'Kamla Ben'}).personName,
      'Kamla Ben',
    );
    expect(
      collection({'channel': 'MRF', 'mrf_person_name': 'Dinesh'}).personName,
      'Dinesh',
    );
    expect(
      collection({'channel': 'D2D', 'given_by_name': ' Ramesh '}).personName,
      'Ramesh',
    );
    // Nobody named: no name, and no sample one.
    expect(collection({'channel': 'MRF'}).personName, isNull);
  });

  test('the weight-gap mark comes from the row', () {
    expect(collection({'weight_gap': 1}).weightGap, isTrue);
    expect(collection({'weight_gap': 0}).weightGap, isFalse);
    expect(collection({}).weightGap, isFalse);
  });
}
