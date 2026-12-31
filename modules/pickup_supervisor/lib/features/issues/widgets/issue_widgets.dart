import 'package:eerl_app/core/theme/app_status_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pickup_supervisor/core/widgets/module_text_fields.dart';
import 'package:pickup_supervisor/core/theme/driver_colors.dart';
import 'package:pickup_supervisor/core/theme/driver_text_styles.dart';
import 'package:pickup_supervisor/core/widgets/module_button.dart';
import 'package:pickup_supervisor/features/issues/model/issue_models.dart';
import 'package:pickup_supervisor/l10n/generated/driver_localizations.dart';

const _package = 'pickup_supervisor';
const _attention = 'assets/icons/supervisor/attention';
const _flags = 'assets/icons/supervisor/flags';

Widget _svg(String asset, double size) =>
    SvgPicture.asset(asset, package: _package, width: size, height: size);

extension IssueText on DriverLocalizations {
  String issueType(IssueType t) => switch (t) {
    IssueType.vehicleBreakdown => attentionVehicleBreakdown,
    IssueType.accident => accident,
    IssueType.sourceProblem => isTypeSourceProblem,
    IssueType.other => otherIssue,
  };

  /// "Vehicle breakdown, Accident".
  String issueTypes(List<IssueType> types) => types.map(issueType).join(', ');

  String issueStatus(IssueStatus s) => switch (s) {
    IssueStatus.open => isOpen,
    IssueStatus.escalated => isEscalated,
    IssueStatus.resolved => isResolved,
  };
}

/// Open (red), Escalated (amber) or Resolved (green) pill.
/// An issue's status colour: open red, escalated amber, resolved green. The
/// chip text and the list card's left strip use it.
Color issueStatusColor(IssueStatus status) => switch (status) {
  IssueStatus.open => DriverColors.red600,
  IssueStatus.escalated => AppStatusColors.pending,
  IssueStatus.resolved => DriverColors.resolvedText,
};

class IssueStatusChip extends StatelessWidget {
  const IssueStatusChip({super.key, required this.status});

  final IssueStatus status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      IssueStatus.open => (DriverColors.red50, DriverColors.red600),
      IssueStatus.escalated => (
        AppStatusColors.pendingSoft,
        AppStatusColors.pendingText,
      ),
      IssueStatus.resolved => (
        DriverColors.primary100,
        DriverColors.resolvedText,
      ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        DriverLocalizations.of(context).issueStatus(status),
        style: DriverTextStyles.semibold12.copyWith(color: fg, height: 1.37),
      ),
    );
  }
}

/// "Raised 10:42 AM"
class IssueRaisedText extends StatelessWidget {
  const IssueRaisedText({super.key, required this.time});

  final String time;

  @override
  Widget build(BuildContext context) => Text(
    DriverLocalizations.of(context).isRaised(time),
    style: DriverTextStyles.medium12.copyWith(
      color: DriverColors.neutral400,
      height: 1.37,
    ),
  );
}

/// Issue in the list. Open issues are highlighted (red icon, green arrow).
class IssueListCard extends StatelessWidget {
  const IssueListCard({super.key, required this.issue, required this.onTap});

  final SupervisorIssue issue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    final open = issue.status == IssueStatus.open;
    return Material(
      color: DriverColors.neutral50,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: DriverColors.cool400),
      ),
      child: InkWell(
        key: Key('issue-card-${issue.id}'),
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: open ? DriverColors.red50 : DriverColors.cool200,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: _svg(
                      open
                          ? '$_attention/issue_red.svg'
                          : '$_attention/issue_muted.svg',
                      24,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.issueTypes(issue.types),
                            style: DriverTextStyles.semibold16.copyWith(
                              color: DriverColors.neutral900,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.isDriverRole(issue.driverName),
                            style: DriverTextStyles.medium14.copyWith(
                              color: DriverColors.neutral600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              IssueStatusChip(status: issue.status),
                              IssueRaisedText(time: issue.raisedAt),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 15,
              right: 15,
              child: _svg('$_flags/arrow_muted.svg', 12),
            ),
            // The status colour as a strip down the left edge.
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 4,
              child: ColoredBox(color: issueStatusColor(issue.status)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Body of the "Mark as resolved" sheet. Pops with the entered text.
class ResolveIssueSheet extends StatefulWidget {
  const ResolveIssueSheet({super.key});

  @override
  State<ResolveIssueSheet> createState() => _ResolveIssueSheetState();
}

class _ResolveIssueSheetState extends State<ResolveIssueSheet> {
  final _text = TextEditingController();

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    final done = _text.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.isSheetTitle,
          style: DriverTextStyles.bold20.copyWith(
            color: DriverColors.neutral950,
            height: 1.37,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.isSheetBody,
          style: DriverTextStyles.medium14.copyWith(
            color: DriverColors.neutral600,
            height: 1.37,
          ),
        ),
        const SizedBox(height: 24),
        ModuleFieldLabel(l10n.isWhatWasDoneLabel, required: true),
        const SizedBox(height: 8),
        Container(
          height: 133,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: DriverColors.neutral50,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: DriverColors.cool400),
          ),
          child: Column(
            children: [
              Expanded(
                child: TextField(
                  key: const Key('issue-resolve-text'),
                  controller: _text,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: 150,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  style: DriverTextStyles.regular14.copyWith(
                    color: DriverColors.neutral950,
                    height: 22 / 14,
                  ),
                  decoration: const InputDecoration(
                    isDense: true,
                    filled: false,
                    counterText: '',
                    contentPadding: EdgeInsets.zero,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    focusedErrorBorder: InputBorder.none,
                  ),
                ),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  l10n.skMaxChars,
                  style: DriverTextStyles.regular12.copyWith(
                    color: DriverColors.neutral400,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: ModuleButton(
                key: const Key('issue-resolve-cancel'),
                label: l10n.apCancel,
                variant: ModuleButtonVariant.neutral,
                height: 52,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ModuleButton(
                key: const Key('issue-resolve-confirm'),
                label: l10n.isMarkResolved,
                height: 52,
                radius: 14,
                onPressed: done.isEmpty
                    ? null
                    : () => Navigator.of(context).pop(done),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Body of the "Escalate this issue?" popup. Pops with true on Escalate.
class EscalateIssuePopup extends StatelessWidget {
  const EscalateIssuePopup({super.key, this.iecTold = true});

  /// False for an issue about the vehicle or the trip: no pickup point, so no
  /// IEC to tell.
  final bool iecTold;

  @override
  Widget build(BuildContext context) {
    final l10n = DriverLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.isEscalateTitle,
          textAlign: TextAlign.center,
          style: DriverTextStyles.bold24.copyWith(
            color: DriverColors.neutral950,
            height: 28 / 24,
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Text(
            iecTold ? l10n.isEscalateBody : l10n.isEscalateBodyOffice,
            textAlign: TextAlign.center,
            style: DriverTextStyles.medium14.copyWith(
              color: DriverColors.neutral600,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: ModuleButton(
                key: const Key('issue-escalate-cancel'),
                label: l10n.apCancel,
                variant: ModuleButtonVariant.neutral,
                height: 52,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ModuleButton(
                key: const Key('issue-escalate-confirm'),
                label: l10n.isEscalate,
                height: 52,
                radius: 14,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
