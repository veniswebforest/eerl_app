import 'package:iec_executive/features/approval/model/iec_approval_request.dart';

/// Static values of the "Ask for approval" frame.
abstract final class IecApprovalMockData {
  static final form = IecApprovalFormData(
    today: DateTime(2026, 10, 22),
    from: DateTime(2026, 10, 26),
    collectionHeadName: 'Arvind Desai',
    points: const [
      IecApprovalPoint(
        name: 'Krishna Kirana Store',
        area: 'Adajan',
        supervisorName: 'Kiran Shah',
      ),
      IecApprovalPoint(
        name: 'Shree Sai Dairy',
        area: 'Adajan',
        supervisorName: 'Kiran Shah',
      ),
      IecApprovalPoint(
        name: 'Green Park Society',
        area: 'Pal',
        supervisorName: 'Kiran Shah',
      ),
      IecApprovalPoint(
        name: 'Sunrise School',
        area: 'Vesu',
        supervisorName: 'Kiran Shah',
      ),
    ],
  );
}
