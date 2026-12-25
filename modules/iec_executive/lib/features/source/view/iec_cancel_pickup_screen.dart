import 'package:eerl_app/core/local_database/mobile_write_validator.dart';
import 'package:pickup_supervisor/core/widgets/module_toast.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_button.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_choice_chips.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_page_header.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_success_popup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:iec_executive/core/iec_assets.dart';
import 'package:iec_executive/core/iec_layout.dart';
import 'package:iec_executive/features/source/model/iec_source_detail.dart';
import 'package:iec_executive/l10n/generated/iec_localizations.dart';
import 'package:iec_executive/l10n/iec_localization_scope.dart';
import 'package:intl/intl.dart';
import 'package:pickup_supervisor/core/widgets/module_modal.dart';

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

class _IecCancelPickupScreenState extends State<IecCancelPickupScreen> {
  final _note = TextEditingController();
  IecPickupRow? _pickup;
  IecCancelReason? _reason;
  var _saving = false;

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
    final submit = widget.onSubmit;
    if (submit != null) {
      if (_saving) return;
      setState(() => _saving = true);
      final note = _note.text.trim();
      try {
        await submit(_pickup!, _reason!, note.isEmpty ? null : note);
      } catch (error) {
        if (mounted) {
          ModuleToast.show(
            context,
            kind: ModuleToastKind.error,
            title: l10n.pickupNotCancelled,
            message: error is LocalWriteValidationException
                ? error.message
                : l10n.requestNotSentMessage,
          );
        }
        return;
      } finally {
        if (mounted) setState(() => _saving = false);
      }
      if (!mounted) return;
    }
    final message = l10n.pickupCancelledMessage(
      DateFormat('EEE d MMM', locale).format(_pickup!.date),
      source.name,
      source.supervisorName,
    );
    await showModulePopup<void>(
      context,
      builder: (_) => IecLocalizationScope(
        child: Builder(
          builder: (context) => DashboardSuccessPopup(
            key: const Key('iec-pickup-cancelled-popup'),
            tick: IecAssets.successTick,
            title: IecLocalizations.of(context).pickupCancelledTitle,
            message: message,
            actions: [
              DashboardButton(
                key: const Key('iec-back-to-source'),
                label: IecLocalizations.of(context).backToSource,
                radius: 12,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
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
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          padding.top + 18,
          20,
          padding.bottom + 20,
        ),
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
                ),
                gap,
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.warnBackground,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.warnBorder),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SvgPicture.asset(IecAssets.info, width: 18, height: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.cancelInfo(widget.source.supervisorName),
                          style: AppTextStyles.mediumSH9_12.copyWith(
                            color: AppColors.warnText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                gap,
                DashboardButton(
                  key: const Key('iec-cancel-this-pickup'),
                  label: l10n.cancelThisPickup,
                  variant: DashboardButtonVariant.filledDanger,
                  radius: 12,
                  onPressed: _pickup == null || _reason == null
                      ? null
                      : _cancel,
                ),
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
