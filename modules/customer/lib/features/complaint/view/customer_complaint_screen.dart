import 'package:customer/core/customer_assets.dart';
import 'package:customer/core/customer_format.dart';
import 'package:customer/core/widgets/customer_form_page.dart';
import 'package:customer/core/widgets/customer_submit_button.dart';
import 'package:customer/features/complaint/model/customer_complaint.dart';
import 'package:customer/features/home/model/customer_home_data.dart';
import 'package:customer/features/schedule/widgets/customer_schedule_widgets.dart';
import 'package:customer/l10n/customer_localization_scope.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:eerl_app/core/constants/shared_icons.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/dashboard/dashboard_form_fields.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:pickup_supervisor/core/widgets/module_modal.dart';

/// CS-M03 Complaint or feedback: who it goes to, what it is about, the
/// pickup it concerns, what happened, and a photo.
class CustomerComplaintScreen extends StatefulWidget {
  const CustomerComplaintScreen({
    super.key,
    this.supervisorName,
    this.iecName,
    this.pickups = const [],
    required this.onSubmit,
    this.onSent,
    this.onAddPhoto,
  });

  final String? supervisorName;
  final String? iecName;

  /// Recent pickups, newest first.
  final List<CustomerPickupRef> pickups;
  final Future<void> Function(CustomerComplaint complaint) onSubmit;

  /// Called once [onSubmit] has answered, with who it was sent to.
  final void Function(BuildContext context, CustomerComplaintTo? sentTo)?
  onSent;

  /// Opens the camera or the gallery. The photo needs the network to upload,
  /// which the host does.
  final VoidCallback? onAddPhoto;

  @override
  State<CustomerComplaintScreen> createState() =>
      _CustomerComplaintScreenState();
}

class _CustomerComplaintScreenState extends State<CustomerComplaintScreen> {
  static const _max = 150;

  final _details = TextEditingController();
  CustomerComplaintTo? _to;
  CustomerComplaintAbout? _about;
  CustomerPickupRef? _pickup;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    _details.addListener(() => setState(() {}));
    // With one person to send to, that person is picked.
    final people = _people;
    if (people.length == 1) _to = people.single;
  }

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  bool _has(String? name) => name != null && name.trim().isNotEmpty;

  List<CustomerComplaintTo> get _people => [
    if (_has(widget.supervisorName)) CustomerComplaintTo.supervisor,
    if (_has(widget.iecName)) CustomerComplaintTo.iec,
  ];

  /// With nobody named to choose from, only what it is about is needed.
  /// The docs: a complaint's `details` are required.
  bool get _valid =>
      (_to != null || _people.isEmpty) &&
      _about != null &&
      _details.text.trim().isNotEmpty;

  String _pickupLabel(CustomerPickupRef pickup) =>
      '${CustomerFormat.day(context, pickup.date)} · ${pickup.outcome}';

  Future<void> _choosePickup() async {
    final picked = await showModuleSheet<Object>(
      context,
      builder: (_) => CustomerLocalizationScope(
        child: Builder(
          builder: (context) {
            final l10n = CustomerLocalizations.of(context);
            Widget row(String key, String label, Object value) => ListTile(
              key: Key('customer-complaint-pickup-$key'),
              contentPadding: EdgeInsets.zero,
              title: Text(
                label,
                style: AppTextStyles.regularB7_14.copyWith(
                  color: AppColors.neutral950,
                ),
              ),
              onTap: () => Navigator.of(context).pop(value),
            );
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.choosePickup,
                  style: AppTextStyles.semiboldH7_18.copyWith(
                    color: AppColors.neutral950,
                  ),
                ),
                const SizedBox(height: 8),
                row('none', l10n.noPickupChosen, false),
                for (final pickup in widget.pickups)
                  row(pickup.id, _pickupLabel(pickup), pickup),
              ],
            );
          },
        ),
      ),
    );
    if (!mounted || picked == null) return;
    setState(() => _pickup = picked is CustomerPickupRef ? picked : null);
  }

  Future<void> _submit() async {
    final to = _to, about = _about;
    if (about == null || !_valid || _saving) return;
    final details = _details.text.trim();
    setState(() => _saving = true);
    try {
      await widget.onSubmit(
        CustomerComplaint(
          sendTo: to,
          about: about,
          pickupId: _pickup?.id,
          details: details.isEmpty ? null : details,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    if (mounted) widget.onSent?.call(context, to);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    final people = _people;
    final pickup = _pickup;
    const gap = SizedBox(height: 24);
    String aboutLabel(CustomerComplaintAbout about) => switch (about) {
      CustomerComplaintAbout.missedPickup => l10n.aboutMissed,
      CustomerComplaintAbout.staffBehaviour => l10n.aboutStaff,
      CustomerComplaintAbout.wrongWeight => l10n.aboutWeight,
      CustomerComplaintAbout.feedback => l10n.aboutFeedback,
      CustomerComplaintAbout.other => l10n.reasonOther,
    };
    return CustomerFormPage(
      title: l10n.complaint,
      subtitle: '',
      scrollKey: const Key('customer-complaint-scroll'),
      button: CustomerSubmitButton(
        buttonKey: const Key('customer-complaint-submit'),
        label: l10n.send,
        enabled: _valid,
        saving: _saving,
        onPressed: _submit,
      ),
      children: [
        if (people.isNotEmpty) ...[
          DashboardFieldLabel(l10n.sendTo),
          for (final person in people) ...[
            const SizedBox(height: 8),
            CustomerRadioRow(
              key: Key('customer-complaint-to-${person.name}'),
              label: person == CustomerComplaintTo.supervisor
                  ? l10n.sendToSupervisor(widget.supervisorName!.trim())
                  : l10n.sendToIec(widget.iecName!.trim()),
              selected: _to == person,
              onTap: () => setState(() => _to = person),
            ),
          ],
          gap,
        ],
        DashboardFieldLabel(l10n.aboutLabel),
        for (final about in CustomerComplaintAbout.values) ...[
          const SizedBox(height: 8),
          CustomerRadioRow(
            key: Key('customer-complaint-about-${about.name}'),
            label: aboutLabel(about),
            selected: _about == about,
            onTap: () => setState(() => _about = about),
          ),
        ],
        if (widget.pickups.isNotEmpty) ...[
          gap,
          DashboardFieldLabel(l10n.whichPickup, required: false),
          const SizedBox(height: 8),
          DashboardPickerBox(
            key: const Key('customer-complaint-pickup'),
            value: pickup == null ? l10n.choosePickup : _pickupLabel(pickup),
            placeholder: pickup == null,
            icon: CustomerAssets.dateField,
            onTap: _choosePickup,
          ),
        ],
        gap,
        DashboardFieldLabel(l10n.whatHappened),
        const SizedBox(height: 8),
        DashboardTextArea(
          key: const Key('customer-complaint-details'),
          controller: _details,
          hint: l10n.whatHappenedHint,
          height: 104,
          maxLength: _max,
          footnote: l10n.noteCount(_details.text.characters.length, _max),
        ),
        if (widget.onAddPhoto != null) ...[
          gap,
          _AddPhoto(label: l10n.addPhoto, onTap: widget.onAddPhoto!),
        ],
        gap,
        Text(
          l10n.escalateNote,
          style: AppTextStyles.regularB7_14.copyWith(
            fontSize: 13,
            height: 22 / 13,
            color: AppColors.mutedText,
          ),
        ),
      ],
    );
  }
}

/// The light green box that opens the camera.
class _AddPhoto extends StatelessWidget {
  const _AddPhoto({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DottedBorder(
      options: const RoundedRectDottedBorderOptions(
        radius: Radius.circular(12),
        color: AppColors.primary500,
        dashPattern: [4, 3],
        strokeWidth: 1,
        padding: EdgeInsets.zero,
      ),
      child: Material(
        color: AppColors.primary50,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: const Key('customer-complaint-photo'),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  CustomerAssets.camera,
                  width: 20,
                  height: 20,
                  colorFilter: SharedIcons.tint(AppColors.primary500),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    style: AppTextStyles.mediumSH8_14.copyWith(
                      color: AppColors.neutral950,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
