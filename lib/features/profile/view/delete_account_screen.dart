import 'package:eerl_app/core/extensions/app_localization_scope.dart';
import 'package:eerl_app/core/extensions/context_extensions.dart';
import 'package:eerl_app/core/theme/app_colors.dart';
import 'package:eerl_app/core/theme/app_text_styles.dart';
import 'package:eerl_app/core/utils/phone_dialer.dart';
import 'package:eerl_app/features/local_data/data/eerl_local_repository.dart';
import 'package:eerl_app/shared/widgets/detail/app_detail_kit.dart';
import 'package:flutter/material.dart';

/// Who to call, and what is still waiting on this phone.
class DeleteAccountInfo {
  const DeleteAccountInfo({this.phone, this.contactName, this.unsent = 0});

  final String? phone;

  /// The reporting manager's name; null when [phone] is the office's number.
  final String? contactName;
  final int unsent;

  bool get canCall => PhoneDialer.cleanNumber(phone).isNotEmpty;

  static Future<DeleteAccountInfo> load() async {
    final repository = EerlLocalRepository.instance;
    final phone = await repository.getSupportPhone();
    final profile = await repository.getProfile();
    final status = await repository.getSyncStatus();
    final name = profile.supervisorName?.trim() ?? '';
    return DeleteAccountInfo(
      phone: phone,
      contactName: phone == profile.supervisorPhone && name.isNotEmpty
          ? name
          : null,
      unsent: status.outboxCount,
    );
  }
}

/// Delete Account for every role: what is lost, then a call to the office.
///
/// The server has no call that deletes an account, and the office makes the
/// accounts, so the office deletes them. The app never says "deleted" itself.
class DeleteAccountScreen extends StatefulWidget {
  const DeleteAccountScreen({super.key, this.load = DeleteAccountInfo.load});

  final Future<DeleteAccountInfo> Function() load;

  static Future<void> open(BuildContext context) => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const DeleteAccountScreen()));

  @override
  State<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends State<DeleteAccountScreen> {
  /// Null while loading; the screen is readable without it.
  DeleteAccountInfo? _info;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    DeleteAccountInfo info;
    try {
      info = await widget.load();
    } catch (_) {
      // Before the first sync: the card says there is no number yet.
      info = const DeleteAccountInfo();
    }
    if (mounted) setState(() => _info = info);
  }

  @override
  Widget build(BuildContext context) =>
      AppLocalizationScope(child: Builder(builder: _page));

  Widget _page(BuildContext context) {
    final l10n = context.l10n;
    final info = _info;
    return Scaffold(
      key: const Key('delete-account-screen'),
      backgroundColor: AppColors.backgroundColor,
      body: SafeArea(
        bottom: false,
        child: AppDetailBody(
          header: AppDetailHeader(
            title: l10n.profileDeleteAccount,
            backKey: const Key('delete-account-back'),
          ),
          actions: AppDetailActionBar(
            children: [
              OutlinedButton(
                key: const Key('delete-account-keep'),
                onPressed: () => Navigator.of(context).maybePop(),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary500,
                  side: const BorderSide(color: AppColors.primary500),
                  shape: _buttonShape,
                ),
                child: _ButtonText(l10n.deleteAccountKeep),
              ),
              FilledButton(
                key: const Key('delete-account-call'),
                onPressed: info == null || !info.canCall
                    ? null
                    : () => PhoneDialer.call(context, info.phone),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.red600,
                  foregroundColor: AppColors.neutral50,
                  shape: _buttonShape,
                ),
                child: _ButtonText(l10n.deleteAccountCall),
              ),
            ],
          ),
          children: [
            AppDetailStatusBanner(
              tone: AppDetailTone.rejected,
              icon: Icons.delete_outline_rounded,
              title: l10n.deleteAccountQuestion,
              subtitle: l10n.deleteAccountPermanent,
            ),
            DetailSectionCardShell(
              child: Column(
                children: [
                  _Line(
                    icon: Icons.phonelink_erase_rounded,
                    text: l10n.deleteAccountLoseAccess,
                  ),
                  const Divider(height: 24, color: AppColors.cool200),
                  _Line(
                    icon: Icons.person_off_outlined,
                    text: l10n.deleteAccountDataRemoved,
                  ),
                  const Divider(height: 24, color: AppColors.cool200),
                  _Line(
                    icon: Icons.history_toggle_off_rounded,
                    text: l10n.deleteAccountCannotUndo,
                  ),
                ],
              ),
            ),
            if (info != null && info.unsent > 0) ...[
              AppDetailStatusBanner(
                key: const Key('delete-account-unsent'),
                tone: AppDetailTone.pending,
                title: l10n.syncPendingItems(info.unsent),
                subtitle: l10n.deleteAccountSyncFirst,
              ),
            ],
            DetailSectionCardShell(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.deleteAccountHowTitle,
                    style: AppTextStyles.semiboldH8_16.copyWith(
                      color: AppColors.neutral950,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.deleteAccountHowMessage,
                    style: AppTextStyles.mediumSH8_14.copyWith(
                      color: AppColors.neutral600,
                    ),
                  ),
                  if (info != null) ...[
                    const SizedBox(height: 12),
                    _Line(
                      key: const Key('delete-account-contact'),
                      icon: Icons.call_outlined,
                      color: AppColors.primary500,
                      text: info.canCall
                          ? '${info.contactName ?? l10n.deleteAccountOffice}'
                                ' · ${info.phone!.trim()}'
                          : l10n.deleteAccountNoPhone,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final _buttonShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.circular(12),
);

class _ButtonText extends StatelessWidget {
  const _ButtonText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(text, style: AppTextStyles.boldH8_14),
  );
}

class _Line extends StatelessWidget {
  const _Line({
    super.key,
    required this.icon,
    required this.text,
    this.color = AppColors.red600,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 22, color: color),
      const SizedBox(width: 12),
      Expanded(
        child: Text(
          text,
          style: AppTextStyles.mediumSH8_14.copyWith(
            color: AppColors.neutral950,
          ),
        ),
      ),
    ],
  );
}
