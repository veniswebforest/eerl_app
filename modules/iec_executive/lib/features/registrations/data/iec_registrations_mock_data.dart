import 'package:iec_executive/features/registrations/model/iec_registration.dart';
import 'package:iec_executive/features/visits/model/iec_lead.dart';

/// Static values of the "Registration" frames.
abstract final class IecRegistrationsMockData {
  /// `--dart-define=IEC_FIRST_DAY=true` shows the empty frame.
  static List<IecRegistration> get current =>
      const bool.fromEnvironment('IEC_FIRST_DAY') ? const [] : all;

  static final all = [
    IecRegistration(
      name: 'Hotel Rajdhani',
      status: IecRegistrationStatus.waiting,
      on: DateTime(2026, 10, 22),
      area: 'Adajan',
      number: 'SUR-SRC-0142',
      fromLead: 'Hotel Rajdhani',
      type: IecLeadType.hotel,
      contact: 'Vikram Joshi',
      role: IecContactRole.manager,
      mobile: '98250 77881',
      warehouse: 'Sachin Warehouse',
      schedule: 'Every Mon and Thu, 8 am–12 pm, from Mon 26 Oct',
      material: 'Sorted: Cardboard, Milk pouch, PET bottles',
      payment: 'Paid ₹12 per kg, every Monday, in cash',
      agreement: 'Till 31 Mar 2027',
    ),
    IecRegistration(
      name: 'Krishna Kirana Store',
      status: IecRegistrationStatus.approved,
      on: DateTime(2026, 10, 21),
      area: 'Adajan',
      number: 'SUR-SRC-0141',
      fromLead: 'Krishna Kirana Store',
      type: IecLeadType.shop,
      contact: 'Mahesh Agarwal',
      role: IecContactRole.owner,
      mobile: '98250 66771',
      warehouse: 'Sachin Warehouse',
      schedule: 'Every Mon and Thu, 9–11 am, from Mon 26 Oct',
      material: 'Mixed',
      supervisorName: 'Kiran Shah',
    ),
    IecRegistration(
      name: 'Annapurna Sweets',
      status: IecRegistrationStatus.draft,
      on: DateTime(2026, 10, 22),
      area: 'Vesu',
      fromLead: 'Annapurna Sweets',
      type: IecLeadType.shop,
      contact: 'Sunil Shah',
      role: IecContactRole.owner,
      mobile: '98251 22334',
    ),
    IecRegistration(
      name: 'Vesu Heights Society',
      status: IecRegistrationStatus.rejected,
      on: DateTime(2026, 10, 20),
      area: 'Vesu',
      number: 'SUR-SRC-0139',
      fromLead: 'Vesu Heights Society',
      type: IecLeadType.housingSociety,
      contact: 'Neha Desai',
      role: IecContactRole.secretary,
      mobile: '98250 44112',
      warehouse: 'Sachin Warehouse',
      schedule: 'Every Wed and Sat, 8 am–12 pm, from Mon 26 Oct',
      material: 'Mixed',
      rejectionReason:
          'The pin is on the main road. Place it on the society gate.',
    ),
  ];
}
