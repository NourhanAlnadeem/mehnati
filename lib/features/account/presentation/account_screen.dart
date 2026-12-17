import 'package:flutter/material.dart';

import '../../../app/services.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/phone_number.dart';
import '../../../core/widgets/app_button.dart';
import '../../admin/presentation/admin_screen.dart';
import '../../auth/data/auth_service.dart';
import '../../legal/data/legal_texts.dart';
import '../../legal/presentation/legal_page_screen.dart';
import '../../location/data/gaza_locations.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/domain/user_profile.dart';
import '../../providers/domain/provider_profile.dart';
import '../../providers/presentation/provider_card.dart';
import '../../providers/presentation/provider_details_screen.dart';
import '../../payment/presentation/payment_screens.dart';
import '../../reports/presentation/report_screens.dart';
import 'addresses_screen.dart';
import 'edit_profile_screen.dart';
import 'favorites_screen.dart';

/// "حسابي" (Figma Common 11).
///
/// Admins also see «لوحة الإدارة».
class AccountScreen extends StatefulWidget {
  const AccountScreen({
    super.key,
    required this.profile,
    this.provider,
    required this.profiles,
    required this.authService,
  });

  final UserProfile profile;

  /// Only for providers: their public work profile («ملفي المهني»).
  final ProviderProfile? provider;
  final ProfileRepository profiles;
  final AuthService authService;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  bool _busy = false;

  bool get _isProvider => widget.profile.role == UserRole.provider;

  Future<void> _switchRole() async {
    setState(() => _busy = true);
    try {
      await widget.profiles.switchRole(
        widget.profile.uid,
        _isProvider ? UserRole.customer : UserRole.provider,
      );
      // AuthGate reacts to the new role: providers without a work
      // profile are taken to the provider setup automatically.
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteAccount() async {
    // Deleting cannot be undone, so we always ask first.
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.deleteAccountTitle),
        content: const Text(AppStrings.deleteAccountBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text(AppStrings.deleteAccount),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _busy = true);
    try {
      await widget.profiles.deleteUserData(widget.profile.uid);
      await widget.authService.deleteAccount();
    } on AuthFailure catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.message)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _push(Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  void _openLegal() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const _HelpAndLegalScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.profile;
    final governorate = GazaLocations.governorateById(profile.governorateId)?.name ?? '';
    final area = GazaLocations.areaById(profile.governorateId, profile.areaId)?.name ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.tabAccount)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          // Profile card: avatar, name, phone.
          _Card(
            child: Row(
              children: [
                ProviderAvatar(uid: profile.uid, name: profile.name, radius: 28),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(profile.name, style: AppTextStyles.title),
                      Text(
                        PhoneNumber.format(profile.phone),
                        style: AppTextStyles.secondary,
                        textDirection: TextDirection.ltr,
                      ),
                      Text('$area، $governorate', style: AppTextStyles.caption),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            AppStrings.accountSection,
            style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.sm),
          _Card(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _Row(
                  AppStrings.editProfile,
                  () => _push(EditProfileScreen(profile: widget.profile)),
                ),
                const Divider(height: 1),
                _Row(
                  AppStrings.savedAddresses,
                  () => _push(AddressesScreen(profile: widget.profile)),
                ),
                const Divider(height: 1),
                _Row(AppStrings.favorites, () => _push(FavoritesScreen(profile: widget.profile))),
                const Divider(height: 1),
                _Row(AppStrings.paymentMethods, () => _push(const PaymentMethodsScreen())),
                const Divider(height: 1),
                _Row(AppStrings.myReports, () => _push(MyReportsScreen(viewer: widget.profile))),
                if (widget.provider != null) ...[
                  const Divider(height: 1),
                  _Row(
                    AppStrings.myWorkProfile,
                    () => _push(ProviderDetailsScreen(provider: widget.provider!)),
                  ),
                ],
              ],
            ),
          ),
          // Only for users listed in admins/{uid} (checked by the rules too).
          StreamBuilder<bool>(
            stream: AppServices.admin.watchIsAdmin(widget.profile.uid),
            builder: (context, snap) {
              if (snap.data != true) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: AppSpacing.md),
                child: _Card(
                  padding: EdgeInsets.zero,
                  child: _Row(
                    AppStrings.adminPanel,
                    () => _push(AdminScreen(admin: widget.profile)),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.xl),
          Text(
            AppStrings.generalSection,
            style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.sm),
          _Card(
            padding: EdgeInsets.zero,
            child: ListTile(
              title: Text(AppStrings.helpAndLegal, style: AppTextStyles.body),
              trailing: const Icon(Icons.chevron_left, color: AppColors.textMuted),
              onTap: _openLegal,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          // Figma: main action = switch mode, secondary = sign out.
          Row(
            children: [
              Expanded(
                flex: 3,
                child: AppButton(
                  label: _isProvider ? AppStrings.switchToCustomer : AppStrings.switchToProvider,
                  isLoading: _busy,
                  onPressed: _switchRole,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                flex: 2,
                child: AppButton(
                  label: AppStrings.signOut,
                  variant: AppButtonVariant.secondary,
                  onPressed: _busy ? null : widget.authService.signOut,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: _busy ? null : _deleteAccount,
              child: Text(AppStrings.deleteAccount, style: AppTextStyles.secondary),
            ),
          ),
        ],
      ),
    );
  }
}

/// One tappable row in a list card (Figma: text and a small arrow).
class _Row extends StatelessWidget {
  const _Row(this.label, this.onTap);

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(label, style: AppTextStyles.body),
    trailing: const Icon(Icons.chevron_left, color: AppColors.textMuted),
    onTap: onTap,
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.child, this.padding = const EdgeInsets.all(AppSpacing.cardPadding)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    // Material (not a coloured Container) so the rows show their tap ripple.
    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: const BorderSide(color: AppColors.divider),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// "المساعدة والشروط والخصوصية".
class _HelpAndLegalScreen extends StatelessWidget {
  const _HelpAndLegalScreen();

  @override
  Widget build(BuildContext context) {
    void open(LegalDocument d) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => LegalPageScreen(document: d)));

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.helpAndLegal)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          ListTile(
            title: Text(LegalTexts.terms.title, style: AppTextStyles.body),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => open(LegalTexts.terms),
          ),
          ListTile(
            title: Text(LegalTexts.privacy.title, style: AppTextStyles.body),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => open(LegalTexts.privacy),
          ),
        ],
      ),
    );
  }
}
