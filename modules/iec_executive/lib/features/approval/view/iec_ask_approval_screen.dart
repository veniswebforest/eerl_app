import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_choice_chips.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_page_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/features/approval/model/iec_approval_request.dart';
import 'package:iec_executive/features/approval/widgets/iec_request_sent_popup.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:intl/intl.dart';
import 'package:iec_executive/core/iec_layout.dart';
import 'package:iec_executive/core/widgets/iec_error_on_leave.dart';
import 'package:iec_executive/core/widgets/iec_save.dart';
import 'package:iec_executive/core/widgets/iec_save_button.dart';
import 'package:iec_executive/features/visits/widgets/iec_lead_page.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_fields.dart';

/// IEC-M01 Ask for Approval. Opens from Home › New request; back returns
/// there. Pops true when the executive asks to see their requests.
class IecAskApprovalScreen extends StatefulWidget {
  const IecAskApprovalScreen({super.key, required this.data, this.onSubmit});

  final IecApprovalFormData data;

  /// Saves the request (the phone's database and outbox, in the main app).
  /// When it throws, its message is shown and the form stays as filled:
  /// "Request sent" is never shown for something that was not saved. Left
  /// out on sample data.
  final Future<void> Function(IecApprovalRequest request)? onSubmit;

  @override
  State<IecAskApprovalScreen> createState() => _IecAskApprovalScreenState();
}

class _IecAskApprovalScreenState extends State<IecAskApprovalScreen>
    with IecSaver {
  late var _point = widget.data.points.first;
  late var _from = widget.data.from;
  DateTime? _to;
  var _sendTo = IecSendTo.supervisor;
  var _kind = IecApprovalKind.startPickups;
  final _details = TextEditingController();

  /// Send is grey until the details are written.
  var _detailsMissing = true;

  @override
  void initState() {
    super.initState();
    _details.addListener(() {
      final missing = _details.text.trim().isEmpty;
      if (missing != _detailsMissing) setState(() => _detailsMissing = missing);
    });
  }

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  String get _receiver => _sendTo == IecSendTo.supervisor
      ? _point.supervisorName
      : widget.data.collectionHeadName;

  Future<void> _pickPoint() async {
    final picked = await showModalBottomSheet<IecApprovalPoint>(
      context: context,
      backgroundColor: AppColors.neutral50,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final point in widget.data.points)
              ListTile(
                title: Text(
                  point.label,
                  style: AppTextStyles.mediumSH8_14.copyWith(
                    color: AppColors.neutral950,
                  ),
                ),
                selected: point == _point,
                onTap: () => Navigator.of(sheet).pop(point),
              ),
          ],
        ),
      ),
    );
    if (picked != null && mounted) setState(() => _point = picked);
  }

  Future<DateTime?> _pickDate(DateTime initial, DateTime first) =>
      showDatePicker(
        context: context,
        initialDate: initial,
        firstDate: first,
        lastDate: widget.data.today.add(const Duration(days: 365)),
      );

  Future<void> _pickFrom() async {
    final day = await _pickDate(_from, widget.data.today);
    if (day == null || !mounted) return;
    setState(() {
      _from = day;
      if (_to != null && _to!.isBefore(day)) _to = null;
    });
  }

  Future<void> _pickTo() async {
    final day = await _pickDate(_to ?? _from, _from);
    if (day != null && mounted) setState(() => _to = day);
  }

  Future<void> _send() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final l10n = IecLocalizations.of(context);
    final submit = widget.onSubmit;
    final saved = await saveFirst(
      submit == null
          ? null
          : () => submit(
              IecApprovalRequest(
                point: _point,
                sendTo: _sendTo,
                kind: _kind,
                from: _from,
                to: _kind == IecApprovalKind.pausePickups ? _to : null,
                details: _details.text.trim(),
              ),
            ),
      failedTitle: l10n.requestNotSent,
    );
    if (!saved || !mounted) return;
    final seeRequests = await showIecRequestSentPopup(
      context,
      message: _sendTo == IecSendTo.supervisor
          ? l10n.requestSentToSupervisor(_receiver)
          : l10n.requestSentToHead(_receiver),
    );
    if (mounted) Navigator.of(context).pop(seeRequests ?? false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final day = DateFormat('EEE d MMM', locale);
    final padding = MediaQuery.paddingOf(context);
    const gap = SizedBox(height: 16);

    return Scaffold(
      key: const Key('iec-ask-approval-screen'),
      backgroundColor: AppColors.backgroundColor,
      bottomNavigationBar: IecBottomBar(
        children: [
          IecSaveButton(
            saving: saving,
            button: DashboardButton(
              key: const Key('iec-send-request'),
              label: l10n.sendRequest,
              variant: _detailsMissing
                  ? DashboardButtonVariant.muted
                  : DashboardButtonVariant.filled,
              radius: 12,
              onPressed: _detailsMissing ? null : _send,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, padding.top + 18, 20, 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: IecLayout.pageMaxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DashboardPageHeader(
                  title: l10n.askForApproval,
                  subtitle: l10n.askApprovalSubtitle,
                  onBack: () => Navigator.of(context).maybePop(),
                ),
                gap,
                DashboardFieldLabel(l10n.pickupPointLabel),
                gap,
                DashboardPickerBox(
                  key: const Key('iec-approval-point'),
                  value: _point.label,
                  icon: IecAssets.dropdown,
                  iconQuarterTurns: 1,
                  onTap: _pickPoint,
                ),
                gap,
                DashboardFieldLabel(l10n.sendToLabel),
                gap,
                DashboardChoiceChips<IecSendTo>(
                  checkIcon: IecAssets.choiceCheck,
                  selected: _sendTo,
                  onSelected: (value) => setState(() => _sendTo = value),
                  choices: [
                    (
                      IecSendTo.supervisor,
                      '${l10n.pickupSupervisor} · ${_point.supervisorName}',
                    ),
                    (
                      IecSendTo.collectionHead,
                      '${l10n.collectionHead} · ${widget.data.collectionHeadName}',
                    ),
                  ],
                ),
                gap,
                DashboardFieldLabel(l10n.whatForLabel),
                gap,
                DashboardChoiceChips<IecApprovalKind>(
                  checkIcon: IecAssets.choiceCheck,
                  selected: _kind,
                  onSelected: (value) => setState(() => _kind = value),
                  choices: [
                    (IecApprovalKind.startPickups, l10n.kindStartPickups),
                    (
                      IecApprovalKind.scheduleChange,
                      l10n.requestScheduleChange,
                    ),
                    (IecApprovalKind.pausePickups, l10n.kindPausePickups),
                    (IecApprovalKind.routeOrVehicle, l10n.kindRouteOrVehicle),
                    (IecApprovalKind.other, l10n.kindOther),
                  ],
                ),
                gap,
                DashboardFieldLabel(l10n.fromLabel),
                gap,
                DashboardPickerBox(
                  key: const Key('iec-approval-from'),
                  value: day.format(_from),
                  icon: IecAssets.calendar,
                  onTap: _pickFrom,
                ),
                // Only a pause has an end date, and it may be left open.
                if (_kind == IecApprovalKind.pausePickups) ...[
                  gap,
                  DashboardFieldLabel(l10n.toLabel, required: false),
                  gap,
                  DashboardPickerBox(
                    key: const Key('iec-approval-to'),
                    value: _to == null ? l10n.selectDate : day.format(_to!),
                    icon: IecAssets.calendar,
                    onTap: _pickTo,
                  ),
                ],
                gap,
                DashboardFieldLabel(l10n.detailsAndReasonLabel),
                gap,
                IecErrorOnLeave(
                  atFirst: false,
                  error: _detailsMissing ? l10n.detailsRequired : null,
                  builder: (error) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DashboardTextArea(
                        key: const Key('iec-approval-details'),
                        controller: _details,
                        hint: l10n.detailsHint,
                        hasError: error != null,
                      ),
                      if (error != null) IecFieldError(error),
                    ],
                  ),
                ),
                gap,
                _Info(
                  text: _sendTo == IecSendTo.supervisor
                      ? l10n.supervisorGetsIt(_receiver)
                      : l10n.headGetsIt(_receiver),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  const _Info({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    decoration: BoxDecoration(
      color: AppColors.warnBackground,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppColors.warnBorder),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SvgPicture.asset(IecAssets.info, width: 20, height: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.mediumSH9_12.copyWith(
              color: AppColors.warnText,
            ),
          ),
        ),
      ],
    ),
  );
}
