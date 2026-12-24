import 'package:customer/core/customer_assets.dart';
import 'package:customer/core/customer_layout.dart';
import 'package:customer/features/home/model/customer_home_data.dart';
import 'package:customer/l10n/generated/customer_localizations.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/features/profile/widgets/profile_action_card.dart';
import 'package:eerl_app/features/profile/widgets/profile_assets.dart';
import 'package:eerl_app/features/profile/widgets/profile_info_card.dart';
import 'package:eerl_app/shared/widgets/app_square_back_button.dart';
import 'package:eerl_app/shared/widgets/app_unread_bell.dart';
import 'package:eerl_app/shared/widgets/cached_app_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// CS-M04 Profile: the pickup point's photo and name on the green header,
/// the address and how the customer signed in, then My pickup point, My
/// requests and Logout.
class CustomerProfileScreen extends StatelessWidget {
  const CustomerProfileScreen({
    super.key,
    required this.data,
    required this.onOpenNotifications,
    required this.onOpenPickupPoint,
    required this.onOpenRequests,
    required this.onLogout,
  });

  final CustomerHomeData data;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenPickupPoint;
  final VoidCallback onOpenRequests;
  final VoidCallback onLogout;

  /// The header's green, fading into the page.
  static const _headerTop = Color(0xFFB4E6BD);
  static const _headerMiddle = Color(0xFFCDEED3);

  @override
  Widget build(BuildContext context) {
    final l10n = CustomerLocalizations.of(context);
    final point = data.point;
    final safe = MediaQuery.paddingOf(context);
    final details = [
      if ((point.addressLine ?? '').isNotEmpty)
        ProfileInfoItem(
          icon: ProfileAssets.facility,
          label: l10n.addressShort,
          value: point.addressLine!,
        ),
      if ((point.signedInWith ?? '').isNotEmpty)
        ProfileInfoItem(
          icon: ProfileAssets.mobile,
          label: l10n.signedInWith,
          value: point.signedInWith!,
        ),
    ];
    Widget page(Widget child) => Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: CustomerLayout.pageMaxWidth,
        ),
        child: child,
      ),
    );
    Widget section(String text) => Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 12),
      child: Text(
        text,
        style: AppTextStyles.semiboldH9_14.copyWith(
          color: AppColors.neutral950,
        ),
      ),
    );
    Widget action({
      required Key key,
      required String icon,
      required String title,
      required String subtitle,
      required VoidCallback onTap,
      bool destructive = false,
    }) => ProfileActionCard(
      key: key,
      icon: icon,
      arrowIcon: ProfileAssets.arrowRight,
      arrowColor: destructive ? AppColors.red600 : AppColors.primary500,
      padding: const EdgeInsets.all(16),
      title: title,
      subtitle: subtitle,
      destructive: destructive,
      onTap: onTap,
    );
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: SingleChildScrollView(
        key: const Key('customer-profile'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The green header runs under the status bar and ends in two
            // round corners, with the photo card inside it.
            DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0, .138, 1],
                  colors: [_headerTop, _headerMiddle, AppColors.cool50],
                ),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(32),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, safe.top + 18, 20, 20),
                child: page(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          AppSquareBackButton(
                            onTap: () => Navigator.of(context).maybePop(),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              l10n.profile,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.semiboldH6_20.copyWith(
                                color: AppColors.neutral950,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Semantics(
                            button: true,
                            label: l10n.notifications,
                            child: InkWell(
                              key: const Key('customer-profile-bell'),
                              onTap: onOpenNotifications,
                              customBorder: const CircleBorder(),
                              child: AppUnreadBell(
                                background: AppColors.neutral50,
                                unread: data.hasUnreadNotifications,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _PhotoCard(
                        name: data.pickupPointName.trim(),
                        photo: point.photo,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, safe.bottom + 24),
              child: page(
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (details.isNotEmpty) ...[
                      section(l10n.yourDetails),
                      ProfileInfoCard(items: details),
                    ],
                    section(l10n.account),
                    action(
                      key: const Key('customer-profile-pickup-point'),
                      icon: CustomerAssets.profilePin,
                      title: l10n.myPickupPoint,
                      subtitle: l10n.myPickupPointBody,
                      onTap: onOpenPickupPoint,
                    ),
                    const SizedBox(height: 12),
                    action(
                      key: const Key('customer-profile-requests'),
                      icon: CustomerAssets.profileList,
                      title: l10n.myRequests,
                      subtitle: l10n.myRequestsBody,
                      onTap: onOpenRequests,
                    ),
                    const SizedBox(height: 12),
                    action(
                      key: const Key('customer-profile-logout'),
                      icon: ProfileAssets.logout,
                      title: l10n.logout,
                      subtitle: l10n.logoutBody,
                      destructive: true,
                      onTap: onLogout,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The white card of the header: the photo in a circle, the name under it,
/// and the two corner drawings.
class _PhotoCard extends StatelessWidget {
  const _PhotoCard({required this.name, required this.photo});

  final String name;
  final String? photo;

  @override
  Widget build(BuildContext context) {
    // With no photo, or while it loads, the first letter stands in.
    final letter = Container(
      width: 120,
      height: 120,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: AppColors.primary100,
        shape: BoxShape.circle,
      ),
      child: Text(
        name.isEmpty ? '' : name.characters.first.toUpperCase(),
        style: AppTextStyles.boldH4_28.copyWith(
          fontSize: 44,
          color: AppColors.primary600,
        ),
      ),
    );
    final source = photo?.trim() ?? '';
    final Widget picture = source.isEmpty
        ? letter
        : ClipOval(
            key: const Key('customer-profile-photo'),
            child: source.startsWith('http')
                ? CachedAppImage(
                    source: source,
                    width: 120,
                    height: 120,
                    placeholder: letter,
                  )
                : Image.asset(
                    source,
                    width: 120,
                    height: 120,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => letter,
                  ),
          );
    return Container(
      constraints: const BoxConstraints(minHeight: 232),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.neutral50,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: 0,
            right: 0,
            child: ExcludeSemantics(
              child: SvgPicture.asset(CustomerAssets.profileDecoTop),
            ),
          ),
          Positioned(
            left: 0,
            bottom: 0,
            child: ExcludeSemantics(
              child: SvgPicture.asset(CustomerAssets.profileDecoBottom),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                picture,
                if (name.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    name,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.semiboldH6_20.copyWith(
                      color: AppColors.neutral950,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
