import 'package:customer/features/account/widgets/customer_pin_map.dart';
import 'package:customer/core/customer_assets.dart';
import 'package:customer/core/widgets/customer_info_note.dart';
import 'package:customer/features/home/model/customer_home_data.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/core/constants/shared_icons.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/core/utils/phone_dialer.dart';
import 'package:eerl_app/shared/widgets/detail/app_detail_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';

/// CS-M04 My pickup point: what it is, the team that looks after it, the
/// person there and where it is.
class CustomerPickupPointScreen extends StatelessWidget {
  const CustomerPickupPointScreen({
    super.key,
    required this.data,
    required this.onEditPerson,
    required this.onEditAddress,
  });

  final CustomerHomeData data;
  final VoidCallback onEditPerson;
  final VoidCallback onEditAddress;

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    final point = data.point;
    String? date(DateTime? d) =>
        d == null ? null : DateFormat('d MMM yyyy', locale).format(d);
    String? join(List<String?> parts, String by) {
      final text = parts.whereType<String>().where((p) => p.isNotEmpty);
      return text.isEmpty ? null : text.join(by);
    }

    final about = <(String, String?)>[
      (l10n.categoryLabel, point.category),
      (l10n.scheduleLabel, data.scheduleSummary),
      // Approved, not started yet: the words of the request with its day.
      if (data.scheduleToCome != null && data.scheduleToComeFrom != null)
        (
          l10n.scheduleFrom(date(data.scheduleToComeFrom)!),
          data.scheduleToCome,
        ),
      (l10n.materialLabel, point.materialSummary),
      (l10n.zoneAndArea, join([point.zone, data.area], ' · ')),
      (l10n.registeredOn, date(point.registeredOn)),
      (l10n.agreementTill, date(point.agreementTill)),
    ];
    final tags = <(String?, IconData)>[
      (point.category, Icons.category_outlined),
      (point.materialMode, Icons.recycling_rounded),
      // The schedule is said once, in the facts below.
    ];
    final lat = point.lat, lng = point.lng;
    final facts = <(String, String)>[
      for (final (label, value) in about)
        if (value != null && value.isNotEmpty) (label, value),
    ];
    final person = <(String, String)>[
      if (join([point.contactName, point.contactRole], ' · ') != null)
        (
          l10n.nameAndRole,
          join([point.contactName, point.contactRole], ' · ')!,
        ),
      if ((point.contactPhone ?? '').isNotEmpty)
        (l10n.mobileLabel, point.contactPhone!),
    ];
    // The shared detail page: header, the pickup point as the main block
    // with its tags, then one card per topic with its facts in a grid.
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        child: AppDetailBody(
          scrollKey: const Key('customer-pickup-point'),
          header: AppDetailHeader(title: l10n.myPickupPoint),
          children: [
            AppDetailHero(
              icon: Icons.storefront_outlined,
              label: l10n.aboutTitle,
              value: data.pickupPointName,
              chips: [
                for (final (text, icon) in tags)
                  if (text != null && text.isNotEmpty)
                    AppDetailChip(icon: icon, label: text),
              ],
            ),
            if (facts.isNotEmpty)
              DetailSection(child: DetailInfoGrid(entries: facts)),
            _Card(
              title: l10n.ourTeam,
              children: [
                if ((data.iecName ?? '').isNotEmpty)
                  _Person(
                    keyName: 'iec',
                    role: l10n.roleIec,
                    name: data.iecName!,
                    phone: point.iecPhone,
                  ),
                if ((data.supervisorName ?? '').isNotEmpty)
                  _Person(
                    keyName: 'supervisor',
                    role: l10n.roleSupervisor,
                    name: data.supervisorName!,
                    phone: point.supervisorPhone,
                  ),
                if (join([point.usualVehicle, point.routeName], ' · ') != null)
                  _Fact(
                    label: l10n.usualVehicleLabel,
                    value: join([point.usualVehicle, point.routeName], ' · ')!,
                  ),
              ],
            ),
            _Card(
              title: l10n.personAtPoint,
              children: [
                if (person.isNotEmpty) DetailInfoGrid(entries: person),
                // An email is long: it gets the card's full width.
                if ((point.contactEmail ?? '').isNotEmpty)
                  _Fact(label: l10n.emailLabel, value: point.contactEmail!),
                if ((point.pendingChange ?? '').isNotEmpty)
                  CustomerInfoNote(
                    key: const Key('customer-point-pending'),
                    svgIcon: SharedIcons.clock,
                    bordered: false,
                    text: l10n.waitingToBeConfirmed(point.pendingChange!),
                  ),
                _EditButton(
                  key: const Key('customer-edit-person'),
                  label: l10n.editPerson,
                  onTap: onEditPerson,
                ),
              ],
            ),
            _Card(
              title: l10n.addressAndLocation,
              children: [
                if ((point.address ?? '').isNotEmpty)
                  _Fact(label: l10n.addressShort, value: point.address!),
                if (lat != null && lng != null)
                  CustomerPointMap(
                    key: const Key('customer-point-pin'),
                    lat: lat,
                    lng: lng,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SvgPicture.asset(
                          CustomerAssets.pin,
                          width: 32,
                          height: 32,
                        ),
                        const SizedBox(height: 6),
                        // On a white pill, so it reads over the map.
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.neutral50.withValues(alpha: .85),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${lat.abs().toStringAsFixed(4)}° ${lat >= 0 ? 'N' : 'S'}, '
                            '${lng.abs().toStringAsFixed(4)}° ${lng >= 0 ? 'E' : 'W'}',
                            style: AppTextStyles.mediumSH9_12.copyWith(
                              color: AppColors.neutral700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                _EditButton(
                  key: const Key('customer-edit-address'),
                  label: l10n.editAddress,
                  onTap: onEditAddress,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    // A topic card of the shared detail kit, its rows 12 px apart.
    return DetailSection(
      title: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0) const SizedBox(height: 12),
            child,
          ],
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.mediumSH9_12.copyWith(
            color: AppColors.neutral500,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: AppTextStyles.semiboldH9_14.copyWith(
            color: AppColors.neutral950,
          ),
        ),
      ],
    );
  }
}

/// One of the team: the role, the name and number, and Call.
class _Person extends StatelessWidget {
  const _Person({
    required this.keyName,
    required this.role,
    required this.name,
    this.phone,
  });

  final String keyName;
  final String role;
  final String name;
  final String? phone;

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    final phone = this.phone;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                role,
                style: AppTextStyles.mediumSH9_12.copyWith(
                  color: AppColors.neutral500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                name,
                style: AppTextStyles.semiboldH9_14.copyWith(
                  color: AppColors.neutral950,
                ),
              ),
              if (phone != null && phone.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  phone,
                  style: AppTextStyles.mediumSH9_12.copyWith(
                    color: AppColors.neutral600,
                  ),
                ),
              ],
            ],
          ),
        ),
        // Call shows only when there is a number to call.
        if (phone != null && phone.isNotEmpty)
          // The green pill is as small as the design draws it; the space
          // around it is part of the button, so it is still easy to tap.
          InkWell(
            key: Key('customer-call-$keyName'),
            onTap: () => PhoneDialer.call(context, phone),
            borderRadius: BorderRadius.circular(8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44, minWidth: 61),
              child: Center(
                widthFactor: 1,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 28),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary500,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvgPicture.asset(SharedIcons.call, width: 14, height: 14),
                      const SizedBox(width: 4),
                      Text(
                        l10n.call,
                        style: AppTextStyles.semiboldH10_12.copyWith(
                          color: AppColors.neutral50,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The outlined green "Edit …" button with a pencil.
class _EditButton extends StatelessWidget {
  const _EditButton({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.neutral50,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: AppColors.primary500),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset(CustomerAssets.edit, width: 20, height: 20),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.boldH8_14.copyWith(
                    color: AppColors.primary500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
