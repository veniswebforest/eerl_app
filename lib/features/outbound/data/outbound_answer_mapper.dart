/// Turns the server's API answer for a trip (the shape `/pickup-trips/...`
/// returns: nested `route`, `driver`, `source`, `entry`, `receipt` …) into
/// the flat `pickup_trips` / `trip_stops` columns that `/bootstrap` sends.
///
/// Keys that are already flat pass through, so a table-shaped row is left
/// as it is. Only what the answer carries is set: a column the answer does
/// not mention is not touched, so the phone keeps what it had (a stop's
/// address, contact and map point are not in the trip answer).
class OutboundAnswerMapper {
  const OutboundAnswerMapper._();

  /// The trip row, without its stops (see [tripStops]).
  static Map<String, Object?> trip(Map<String, Object?> answer) {
    final row = <String, Object?>{};
    answer.forEach((key, value) {
      if (value is Map || value is List) return;
      row[key] = value;
    });

    final route = _map(answer['route']);
    if (route != null) {
      _put(row, 'route_id', route['id']);
      _put(row, 'route_name', route['name']);
    }
    final supervisor = _map(answer['supervisor']);
    if (supervisor != null) {
      _put(row, 'supervisor_id', supervisor['userId'] ?? supervisor['id']);
    }
    final warehouse = _map(answer['warehouse']);
    if (warehouse != null) {
      _put(row, 'warehouse_id', warehouse['id']);
      _put(row, 'warehouse_name', warehouse['name']);
    }
    final shift = _map(answer['shift']);
    if (shift != null) {
      _put(row, 'shift_id', shift['id']);
      _put(row, 'shift_name', shift['name']);
      _put(row, 'shift_start', shift['start']);
      _put(row, 'shift_end', shift['end']);
    }
    if (answer.containsKey('vehicle')) {
      final vehicle = _map(answer['vehicle']);
      row['vehicle_id'] = vehicle?['id'];
      row['vehicle_plate'] = vehicle?['plateNumber'] ?? vehicle?['plate'];
    }
    if (answer.containsKey('rented')) {
      final rented = _map(answer['rented']);
      row['rented_vehicle_number'] = rented?['vehicleNumber'];
      row['transporter_name'] = rented?['transporterName'];
      row['rented_driver_name'] = rented?['driverName'];
      row['rented_driver_phone'] = rented?['driverPhone'];
      row['rented_capacity_kg'] = rented?['capacityKg'];
    }
    if (answer.containsKey('driver')) {
      final driver = _map(answer['driver']);
      row['driver_id'] = driver?['userId'] ?? driver?['id'];
      row['driver_name'] = driver?['name'];
      row['driver_phone'] = driver?['phone'];
    }
    if (answer.containsKey('labour')) {
      final labour = _map(answer['labour']);
      row['labour_id'] = labour?['id'];
      row['labour_name'] = labour?['name'];
      row['labour_phone'] = labour?['phone'];
    }
    if (answer.containsKey('change')) {
      final change = _map(answer['change']);
      row['change_reason'] = change?['reason'];
      row['change_note'] = change?['note'];
    }
    if (answer.containsKey('completedBySupervisor')) {
      final done = _map(answer['completedBySupervisor']);
      if (done != null) {
        _put(row, 'completed_at', done['at']);
        _put(row, 'completed_by_name', _map(done['by'])?['name']);
        _put(row, 'complete_note', done['note']);
      }
    }

    final receipt = _map(answer['receipt']);
    if (receipt != null) {
      final handedOver = _map(receipt['handedOver']);
      if (handedOver != null) {
        _put(row, 'handed_over_at', handedOver['at']);
        _put(row, 'bag_count', handedOver['bags']);
      }
      final weighbridge = _map(receipt['weighbridge']);
      if (weighbridge != null) {
        row['gross_kg'] = weighbridge['grossKg'];
        row['empty_kg'] = weighbridge['emptyKg'];
        row['net_kg'] = weighbridge['netKg'];
        row['bags_received'] = weighbridge['bagsReceived'];
        row['slip_photo_urls'] = weighbridge['slipPhotoUrls'] ?? const [];
        row['weighed_at'] = weighbridge['weighedAt'];
        row['weighed_by_name'] = _map(weighbridge['by'])?['name'];
        row['unloading_started_at'] = weighbridge['unloadingStartedAt'];
        row['unloading_done_at'] = weighbridge['unloadingDoneAt'];
      }
      _put(row, 'driver_kg', receipt['driverKg']);
      if (receipt.containsKey('variance')) {
        final variance = receipt['variance'];
        if (variance is Map) {
          row['variance_kg'] = variance['kg'] ?? variance['varianceKg'];
          row['variance_pct'] = variance['pct'] ?? variance['variancePct'];
          row['variance_flagged'] =
              variance['flagged'] ?? variance['isFlagged'] ?? false;
        } else {
          // A bare number is the difference in kg.
          row['variance_kg'] = variance is num ? variance : null;
          row['variance_pct'] = receipt['variancePct'];
          row['variance_flagged'] = receipt['varianceFlagged'] ?? false;
        }
      }
      if (receipt.containsKey('approved')) {
        final approved = _map(receipt['approved']);
        row['approved_at'] = approved?['at'];
        row['approved_by_name'] = _map(approved?['by'])?['name'];
        row['approval_note'] = approved?['note'];
      }
      if (receipt.containsKey('sentBack')) {
        final sentBack = _map(receipt['sentBack']);
        row['sent_back_at'] = sentBack?['at'];
        row['sent_back_note'] = sentBack?['note'];
      }
    }
    return row;
  }

  /// The trip's stops as `trip_stops` rows, or null when the answer has
  /// none (a partial answer such as `{id, status, startedAt}`).
  static List<Map<String, Object?>>? tripStops(Map<String, Object?> answer) {
    final stops = answer['stops'] ?? answer['trip_stops'];
    if (stops is! List) return null;
    return [
      for (final stop in stops)
        if (stop is Map) tripStop(Map<String, Object?>.from(stop)),
    ];
  }

  /// One stop of the trip answer as a `trip_stops` row.
  static Map<String, Object?> tripStop(Map<String, Object?> answer) {
    final row = <String, Object?>{};
    answer.forEach((key, value) {
      if (value is Map || value is List) return;
      row[key] = value;
    });
    // `trip` is {id, number}; the stop's own `lat`/`lng` are the source's.
    final trip = _map(answer['trip']);
    if (trip != null) _put(row, 'trip_id', trip['id']);

    final source = _map(answer['source']);
    if (source != null) {
      _put(row, 'source_id', source['id']);
      _put(row, 'source_name', source['name']);
      _put(row, 'source_address', source['address']);
      _put(row, 'lat', source['lat']);
      _put(row, 'lng', source['lng']);
      final contact = _map(source['contact']);
      if (contact != null) {
        _put(row, 'contact_name', contact['name']);
        _put(row, 'contact_phone', contact['phone']);
        _put(row, 'contact_role', contact['role']);
      }
    }
    final items = answer['items'];
    if (items is List) {
      row['item_ids'] = [
        for (final item in items)
          if (item is Map) item['itemId'] ?? item['id'] else item,
      ];
    } else if (answer['itemIds'] is List || answer['item_ids'] is List) {
      row['item_ids'] = answer['itemIds'] ?? answer['item_ids'];
    }

    if (answer.containsKey('entry')) {
      final entry = _map(answer['entry']);
      if (entry == null) {
        row['entry_id'] = null;
        row['outcome'] = null;
      } else {
        row['entry_id'] = entry['id'];
        row['outcome'] = entry['outcome'];
        row['zero_kg_reason'] = entry['zeroKgReason'];
        row['source_cancel_reason'] = entry['sourceCancelReason'];
        row['total_kg'] = entry['totalKg'];
        row['entry_lines'] = [
          for (final line
              in entry['lines'] is List ? entry['lines'] as List : const [])
            if (line is Map)
              {
                'item_id': line['itemId'] ?? line['item_id'],
                'item_name': line['itemName'] ?? line['item_name'],
                'quantity': line['quantity'],
                'unit': line['unit'],
                'photo_url': line['photoUrl'] ?? line['photo_url'],
              },
        ];
        row['photo_urls'] = entry['photoUrls'] ?? const [];
        row['entry_note'] = entry['note'];
        row['voice_url'] = entry['voiceUrl'];
        row['distance_m'] = entry['distanceM'];
        row['gps_matched'] = entry['gpsMatched'];
        row['picked_by_hand'] = entry['pickedByHand'];
        row['recorded_later'] = entry['recordedLater'];
        row['out_of_order'] = entry['outOfOrder'];
        row['recorded_at'] = entry['recordedAt'];
        row['recorded_by_name'] = _map(entry['recordedBy'])?['name'];
        row['entry_method'] = entry['method'];
        row['driver_estimate_kg'] = entry['driverEstimateKg'];
        row['entry_lat'] = entry['lat'];
        row['entry_lng'] = entry['lng'];
        row['entered_at'] = entry['createdAt'] ?? entry['recordedAt'];
      }
    }
    return row;
  }

  static Map<String, Object?>? _map(Object? value) =>
      value is Map ? Map<String, Object?>.from(value) : null;

  static void _put(Map<String, Object?> row, String key, Object? value) {
    if (value != null) row[key] = value;
  }
}
