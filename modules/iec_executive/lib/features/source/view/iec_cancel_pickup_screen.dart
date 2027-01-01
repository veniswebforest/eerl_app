import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_choice_chips.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_page_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/core/iec_layout.dart';
import 'package:iec_executive/core/widgets/iec_save.dart';
import 'package:iec_executive/core/widgets/iec_save_button.dart';
import 'package:iec_executive/features/visits/widgets/iec_lead_page.dart';
import 'package:iec_executive/features/visits/widgets/iec_visit_fields.dart';
import 'package:iec_executive/features/source/model/iec_source_detail.dart';
import 'package:iec_executive/features/source/widgets/iec_plan_parts.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:intl/intl.dart';

enum IecCancelReason { closed, noWaste, renovation, other }

/// IEC-M03 Cancel a Pickup, for a source that called. Pops the cancelled
/// pickup, or nothing on back.
class IecCancelPickupScreen extends StatefulWidget {
  const IecCancelPickupScreen({super.key, required this.source, this.onSubmit});

  final IecSourceDetail source;

  /// Saves the cancellation (the phone's database and outbox, in the main
  /// app) before the popup says it is cancelled. When it throws, its
  /// message is shown and the form stays. Left out on sample data.
  final Future<void> Function(
    IecPickupRow pickup,
    IecCancelReason reason,
    String? note,
  )?
  onSubmit;

  @override
  State<IecCancelPickupScreen> createState() => _IecCancelPickupScreenState();
}

class _IecCancelPickupScreenState extends State<IecCancelPickupScreen>
    with IecSaver {
  final _note = TextEditingController();
  IecPickupRow? _pickup;
  IecCancelReason? _reason;
  var _noteMissing = false;

  @override
  void initState() {
    super.initState();
    _note.addListener(() {
      if (_noteMissing && _note.text.trim().isNotEmpty) {
        setState(() => _noteMissing = false);
      }
    });
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _cancel() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final l10n = IecLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final source = widget.source;
    final note = _note.text.trim();
    // "Other" says nothing without its words.
    if (_reason == IecCancelReason.other && note.isEmpty) {
      setState(() => _noteMissing = true);
      return;
    }
    final submit = widget.onSubmit;
    final saved = await saveFirst(
      submit == null
          ? null
          : () => submit(_pickup!, _reason!, note.isEmpty ? null : note),
      failedTitle: l10n.pickupNotCancelled,
    );
    if (!saved || !mounted) return;
    final message = l10n.pickupCancelledMessage(
      DateFormat('EEE d MMM', locale).format(_pickup!.date),
      source.name,
      source.supervisorName,
    );
    await showIecPlanSavedPopup(
      context,
      id: 'pickup-cancelled',
      title: l10n.pickupCancelledTitle,
      message: message,
    );
    if (mounted) Navigator.of(context).pop(_pickup);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = IecLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final padding = MediaQuery.paddingOf(context);
    const gap = SizedBox(height: 16);
    return Scaffold(
      key: const Key('iec-cancel-pickup-screen'),
      backgroundColor: AppColors.backgroundColor,
      bottomNavigationBar: IecBottomBar(
        children: [
          IecSaveButton(
            saving: saving,
            button: DashboardButton(
              key: const Key('iec-cancel-this-pickup'),
              label: l10n.cancelThisPickup,
              variant: DashboardButtonVariant.filledDanger,
              radius: 12,
              onPressed: _pickup == null || _reason == null ? null : _cancel,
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
                  title: l10n.cancelPickupTitle,
                  subtitle: l10n.theyCalledYou(widget.source.name),
                  onBack: () => Navigator.of(context).maybePop(),
                ),
                gap,
                DashboardFieldLabel(l10n.whichPickup),
                for (final (i, pickup) in widget.source.upcoming.indexed) ...[
                  const SizedBox(height: 8),
                  _PickupOption(
                    key: Key('iec-cancel-pickup-$i'),
                    selected: pickup == _pickup,
                    onTap: () => setState(() => _pickup = pickup),
                    label:
                        [
                          DateFormat('EEE d MMM', locale).format(pickup.date),
                          pickup.time ?? pickup.detail,
                        ].join(' · ') +
                        (pickup.state == IecPickupState.extra
                            ? ' (${l10n.extra})'
                            : ''),
                  ),
                ],
                gap,
                DashboardFieldLabel(l10n.reasonLabel),
                const SizedBox(height: 8),
                DashboardChoiceChips<IecCancelReason?>(
                  checkIcon: IecAssets.choiceCheck,
                  selected: _reason,
                  onSelected: (r) => setState(() => _reason = r),
                  choices: [
                    (IecCancelReason.closed, l10n.cancelClosed),
                    (IecCancelReason.noWaste, l10n.cancelNoWaste),
                    (IecCancelReason.renovation, l10n.cancelRenovation),
                    (IecCancelReason.other, l10n.kindOther),
                  ],
                ),
                const SizedBox(height: 8),
                DashboardTextArea(
                  controller: _note,
                  hint: l10n.detailsHint,
                  maxLength: 150,
                  hasError: _noteMissing,
                ),
                if (_noteMissing) IecFieldError(l10n.fieldRequired),
                gap,
                IecAmberNote(l10n.cancelInfo(widget.source.supervisorName)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One upcoming pickup to choose: green when chosen.
class _PickupOption extends StatelessWidget {
  const _PickupOption({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    child: Material(
      color: selected ? AppColors.primary50 : AppColors.neutral50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? AppColors.primary500 : AppColors.optionBorder,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          // 12px plus the 1px border.
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              SvgPicture.asset(
                selected ? IecAssets.radioOn : IecAssets.radioOff,
                width: 20,
                height: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style:
                      (selected
                              ? AppTextStyles.semiboldH9_14
                              : AppTextStyles.mediumSH8_14)
                          .copyWith(color: AppColors.neutral950),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
