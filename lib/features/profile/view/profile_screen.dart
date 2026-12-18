import 'package:flutter/material.dart';

import 'package:eerl_app/features/home/widgets/home_styles.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/providers/locale_provider.dart';
import 'package:eerl_app/core/router/app_routes.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/shared/widgets/app_language_selector.dart';
import 'package:eerl_app/shared/widgets/app_screen_header.dart';
import 'package:eerl_app/shared/widgets/cached_app_image.dart';
import 'package:go_router/go_router.dart';
import '../widgets/profile_actions_section.dart';
import '../widgets/profile_assets.dart';
import '../widgets/profile_info_card.dart';
import '../widgets/assigned_centers_dialog.dart';
import '../widgets/logout_confirmation_dialog.dart';
import '../widgets/sync_data_dialog.dart';
import 'package:intl/intl.dart';
import 'package:eerl_app/core/utils/ist_date_time.dart';
import 'package:eerl_app/features/auth/data/auth_session_storage.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/features/local_data/model/eerl_models.dart';
import 'package:eerl_app/features/local_data/presentation/local_query_controller.dart';
import 'package:eerl_app/core/theme/app_layout.dart';
import 'package:eerl_app/shared/widgets/app_version_label.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.isSupervisor = false});

  final bool isSupervisor;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final LocalQueryController<
    ({ProfileModel profile, List<CenterModel> centers, List<MyRoleModel> roles})
  >
  _controller;

  bool get isSupervisor => widget.isSupervisor;

  @override
  void initState() {
    super.initState();
    _controller =
        LocalQueryController(() async {
            final values = await Future.wait([
              EerlLocalRepository.instance.getProfile(),
              EerlLocalRepository.instance.getCenters(),
              EerlLocalRepository.instance.getRoles(),
              AuthSessionStorage().getSessionExpiresAt(),
            ]);
            var profile = values[0] as ProfileModel;
            final authSessionExpiresAt = values[3] as DateTime?;
            if ((profile.sessionExpiresAt == null ||
                    profile.sessionExpiresAt!.trim().isEmpty) &&
                authSessionExpiresAt != null) {
              profile = ProfileModel(
                userName: profile.userName,
                userPhone: profile.userPhone,
                userPhotoUrl: profile.userPhotoUrl,
                supervisorName: profile.supervisorName,
                supervisorPhone: profile.supervisorPhone,
                supervisorPhotoUrl: profile.supervisorPhotoUrl,
                sessionExpiresAt: authSessionExpiresAt.toIso8601String(),
              );
            }
            return (
              profile: profile,
              centers: values[1] as List<CenterModel>,
              roles: values[2] as List<MyRoleModel>,
            );
          })
          ..addListener(_refresh)
          ..load();
  }

  String _formatSessionExpiry(String? value) {
    if (value == null || value.trim().isEmpty) return '';
    final trimmed = value.trim();
    final parsed = DateTime.tryParse(trimmed);
    if (parsed == null) return value;
    final displayDate = parsed.isUtc ? IstDateTime.fromUtc(parsed) : parsed;
    return DateFormat('dd MMM yyyy, hh:mm a').format(displayDate);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_refresh);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final localeProvider = context.watch<LocaleProvider>();
    final profile = _controller.data?.profile;
    final centers = _controller.data?.centers ?? const <CenterModel>[];
    final roles = _controller.data?.roles ?? const <MyRoleModel>[];
    final role = roles.where(
      (item) =>
          item.roleKey.toUpperCase() == (isSupervisor ? 'SUPERVISOR' : 'AGENT'),
    );
    final roleName = role.isEmpty ? '' : role.first.roleName;

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Container(
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.primary200,
              AppColors.primary100,
              AppColors.cool50,
              AppColors.cool50,
            ],
            stops: [0, .25, .45, 1],
          ),
        ),

        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.only(
              top: AppScreenHeaderMetrics.topInset,
              bottom: 112,
            ),
            children: [
              _ProfileHeader(
                localeProvider: localeProvider,
                isSupervisor: isSupervisor,
                profile: profile,
                roleName: roleName,
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppLayout.pageMaxWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SectionTitle(l10n.profileAccountInformation),
                        const SizedBox(height: 12),
                        ProfileInfoCard(
                          items: [
                            ProfileInfoItem(
                              icon: ProfileAssets.facility,
                              label: l10n.profileAssignedFacility,
                              value: isSupervisor
                                  ? centers
                                        .map((center) => center.name)
                                        .join(', ')
                                  : (centers.isEmpty ? '' : centers.first.name),
                              trailingIcon: isSupervisor
                                  ? ProfileAssets.arrowRight
                                  : null,
                              onTap: isSupervisor
                                  ? () => showAssignedCentersDialog(
                                      context,
                                      centers: centers,
                                    )
                                  : null,
                            ),
                            ProfileInfoItem(
                              icon: ProfileAssets.mobile,
                              label: l10n.profileMobileNumber,
                              value: profile?.userPhone ?? '',
                            ),
                            ProfileInfoItem(
                              icon: ProfileAssets.role,
                              label: l10n.profileRole,
                              value: roleName,
                              iconColor: AppColors.primary500,
                            ),
                            ProfileInfoItem(
                              icon: ProfileAssets.sessionExpiry,
                              label: l10n.profileSessionExpires,
                              value: _formatSessionExpiry(
                                profile?.sessionExpiresAt,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        ProfileActionsSection(
                          onSync: () => showSyncDataDialog(context),
                          onLogout: () => showDialog<void>(
                            context: context,
                            barrierColor: Colors.black.withValues(alpha: 0.56),
                            builder: (_) => const LogoutConfirmationDialog(),
                          ),
                        ),
                        const AppVersionLabel(),
                      ],
                    ),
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

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.localeProvider,
    required this.isSupervisor,
    required this.profile,
    required this.roleName,
  });

  final LocaleProvider localeProvider;
  final bool isSupervisor;
  final ProfileModel? profile;
  final String roleName;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppLayout.pageMaxWidth),
          child: Column(
            children: [
              AppScreenHeader(
                title: context.l10n.profileUserProfile,
                subtitle: context.l10n.profileSubtitle,
                actions: [
                  AppLanguageSelector(provider: localeProvider),
                  InkWell(
                    key: const Key('profile-notification-button'),
                    onTap: () => context.push(AppRoutes.notifications),
                    borderRadius: BorderRadius.circular(24),
                    child: SvgPicture.asset(
                      ProfileAssets.notification,
                      width: 45,
                      height: 45,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // One compact row: photo, then the name and the role under it.
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.neutral50,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [HomeStyles.cardShadow],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: AppColors.primary100,
                      child: profile?.userPhotoUrl?.isNotEmpty == true
                          ? ClipOval(
                              child: CachedAppImage(
                                source: profile!.userPhotoUrl,
                                width: 64,
                                height: 64,
                                fit: BoxFit.cover,
                                placeholder: Center(child: _initial()),
                              ),
                            )
                          : _initial(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile?.userName ?? '',
                            style: AppTextStyles.semiboldH7_18.copyWith(
                              color: AppColors.neutral950,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              roleName,
                              style: AppTextStyles.boldH9_12.copyWith(
                                color: AppColors.primary400,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The first letter of the name, when there is no photo.
  Widget _initial() => Text(
    (profile?.userName?.isNotEmpty == true ? profile!.userName![0] : '?')
        .toUpperCase(),
    style: AppTextStyles.boldH5_24.copyWith(color: AppColors.primary500),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: AppTextStyles.semiboldH9_14.copyWith(color: AppColors.neutral950),
  );
}
