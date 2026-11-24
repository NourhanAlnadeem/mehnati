import 'package:flutter/material.dart';

import '../../../app/services.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/picker_field.dart';
import '../../location/presentation/location_picker_screen.dart';
import '../../profile/domain/saved_address.dart';
import '../../profile/domain/user_profile.dart';

/// "العناوين المحفوظة": add, view and delete named addresses.
class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key, required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.savedAddresses)),
      body: StreamBuilder<List<SavedAddress>>(
        stream: AppServices.profiles.watchAddresses(profile.uid),
        builder: (context, snap) {
          final list = snap.data ?? const <SavedAddress>[];
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            children: [
              if (snap.hasData && list.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: Text(
                    AppStrings.noAddresses,
                    style: AppTextStyles.secondary,
                    textAlign: TextAlign.center,
                  ),
                ),
              for (final a in list)
                Card(
                  elevation: 0,
                  color: AppColors.surface,
                  margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    side: const BorderSide(color: AppColors.divider),
                  ),
                  child: ListTile(
                    leading: const Icon(
                      Icons.location_on_outlined,
                      color: AppColors.primary,
                    ),
                    title: Text(
                      a.label,
                      style: AppTextStyles.body.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(a.description, style: AppTextStyles.caption),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.delete_outline,
                        color: AppColors.error,
                      ),
                      tooltip: AppStrings.delete,
                      onPressed: () =>
                          AppServices.profiles.deleteAddress(profile.uid, a.id),
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: AppStrings.addAddress,
                variant: AppButtonVariant.secondary,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => _AddAddressScreen(profile: profile),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AddAddressScreen extends StatefulWidget {
  const _AddAddressScreen({required this.profile});

  final UserProfile profile;

  @override
  State<_AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<_AddAddressScreen> {
  final _label = TextEditingController();
  PickedLocation? _location;
  bool _showErrors = false;

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  Future<void> _pick() async {
    final picked = await Navigator.of(context).push<PickedLocation>(
      MaterialPageRoute(
        builder: (_) => LocationPickerScreen(initial: _location),
      ),
    );
    if (picked != null) setState(() => _location = picked);
  }

  void _save() {
    setState(() => _showErrors = true);
    if (_label.text.trim().isEmpty || _location == null) return;
    AppServices.profiles.addAddress(
      widget.profile.uid,
      SavedAddress(
        label: _label.text.trim(),
        governorateId: _location!.governorateId,
        areaId: _location!.areaId,
        neighborhood: _location!.neighborhood,
        landmark: _location!.landmark,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.addAddress)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                children: [
                  AppTextField(
                    label: AppStrings.addressLabel,
                    controller: _label,
                    hint: AppStrings.addressLabelHint,
                    errorText: _showErrors && _label.text.trim().isEmpty
                        ? AppStrings.requiredField
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    AppStrings.locationLabel,
                    style: AppTextStyles.body.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  PickerField(
                    text: _location?.label,
                    hint: AppStrings.locationHint,
                    error: _showErrors && _location == null
                        ? AppStrings.locationRequired
                        : null,
                    onTap: _pick,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: AppButton(label: AppStrings.save, onPressed: _save),
            ),
          ],
        ),
      ),
    );
  }
}
