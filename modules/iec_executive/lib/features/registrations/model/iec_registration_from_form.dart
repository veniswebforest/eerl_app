import 'package:iec_executive/features/register_source/model/iec_source_draft.dart';
import 'package:iec_executive/features/register_source/widgets/iec_schedule_section.dart';
import 'package:iec_executive/features/registrations/model/iec_registration.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:intl/intl.dart';

/// What a filled form shows in My registrations.
IecRegistration iecRegistrationFromForm(
  IecLocalizations l10n,
  String locale,
  IecSourceDraft form, {
  required IecRegistrationStatus status,
}) {
  String? filled(String text) => text.trim().isEmpty ? null : text.trim();
  final pattern = form.pattern;
  final starts = form.startsOn;
  final till = form.agreementTill;
  final documents = [
    ?filled(form.gstin.text),
    ?filled(form.pan.text),
  ].join(' · ');
  return IecRegistration(
    name: filled(form.business.text) ?? l10n.unnamedSource,
    status: status,
    on: form.today,
    area: form.area,
    fromLead: form.lead?.name,
    type: form.type,
    contact: form.contact.text.trim(),
    role: form.role,
    mobile: form.mobile.text,
    warehouse: form.warehouse,
    schedule: pattern == null
        ? null
        : [
            IecScheduleSection.patternLabel(l10n, pattern),
            if (starts != null) DateFormat('d MMM', locale).format(starts),
          ].join(' · '),
    material: switch (form.material) {
      null => null,
      IecMaterialMode.mixed => l10n.mixed,
      IecMaterialMode.sorted => '${l10n.sorted}: ${form.items.join(', ')}',
    },
    payment: switch (form.payment) {
      IecPaymentType.none => null,
      IecPaymentType.perKg => l10n.perKgFigure(form.rate.text.trim()),
      IecPaymentType.fixed => '₹${form.amount.text.trim()}',
    },
    documents: documents.isEmpty ? null : documents,
    agreement: till == null
        ? null
        : DateFormat('d MMM yyyy', locale).format(till),
    form: form,
  );
}
