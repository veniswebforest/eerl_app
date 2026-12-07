import 'package:iec_executive/features/visits/model/iec_lead.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';

String iecLeadTypeLabel(IecLocalizations l10n, IecLeadType type) =>
    switch (type) {
      IecLeadType.hotel => l10n.typeHotel,
      IecLeadType.dairy => l10n.typeDairy,
      IecLeadType.housingSociety => l10n.typeHousingSociety,
      IecLeadType.shop => l10n.typeShop,
      IecLeadType.office => l10n.typeOffice,
      IecLeadType.institution => l10n.typeInstitution,
      IecLeadType.event => l10n.typeEvent,
      IecLeadType.other => l10n.kindOther,
    };

/// The server's category name, else the sample type's.
String iecLeadCategory(IecLocalizations l10n, IecLead lead) =>
    lead.categoryName ?? iecLeadTypeLabel(l10n, lead.type);

String iecRoleLabel(IecLocalizations l10n, IecContactRole role) =>
    switch (role) {
      IecContactRole.owner => l10n.roleOwner,
      IecContactRole.manager => l10n.roleManager,
      IecContactRole.secretary => l10n.roleSecretary,
      IecContactRole.staff => l10n.roleStaff,
      IecContactRole.other => l10n.kindOther,
    };

String iecLeadStateLabel(IecLocalizations l10n, IecLeadState state) =>
    switch (state) {
      IecLeadState.newLead => l10n.leadNew,
      IecLeadState.needsFollowUp => l10n.outcomeNeedsFollowUp,
      IecLeadState.interested => l10n.outcomeInterested,
      IecLeadState.notInterested => l10n.outcomeNotInterested,
    };

String iecOutcomeLabel(IecLocalizations l10n, IecVisitOutcome outcome) =>
    switch (outcome) {
      IecVisitOutcome.interested => l10n.outcomeInterested,
      IecVisitOutcome.needsFollowUp => l10n.outcomeNeedsFollowUp,
      IecVisitOutcome.notInterested => l10n.outcomeNotInterested,
    };

String iecReasonLabel(IecLocalizations l10n, IecNoReason reason) =>
    switch (reason) {
      IecNoReason.hasBuyer => l10n.reasonHasBuyer,
      IecNoReason.betterRate => l10n.reasonBetterRate,
      IecNoReason.tooLittleWaste => l10n.reasonTooLittleWaste,
      IecNoReason.other => l10n.kindOther,
    };
