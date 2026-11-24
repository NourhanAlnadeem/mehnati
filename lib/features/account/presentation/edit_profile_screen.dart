import 'package:flutter/material.dart';

import '../../../app/services.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/widgets/photo_widgets.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/picker_field.dart';
import '../../location/presentation/location_picker_screen.dart';
import '../../profile/domain/user_profile.dart';

/// "تعديل الملف الشخصي": same fields as "أكمل ملفك", pre-filled.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key, required this.profile});

  final UserProfile profile;

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final _name = TextEditingController(text: widget.profile.name);
  late PickedLocation _location = PickedLocation(
    governorateId: widget.profile.governorateId,
    areaId: widget.profile.areaId,
    neighborhood: widget.profile.neighborhood,
    landmark: widget.profile.landmark,
  );
  String? _nameError;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickLocation() async {
    final picked = await Navigator.of(context).push<PickedLocation>(
      MaterialPageRoute(builder: (_) => LocationPickerScreen(initial: _location)),
    );
    if (picked != null) setState(() => _location = picked);
  }

  void _save() {
    final name = _name.text.trim();
    if (name.length < 2) {
      setState(() => _nameError = AppStrings.nameInvalid);
      return;
    }
    final p = widget.profile;
    AppServices.profiles.updateProfile(
      UserProfile(
        uid: p.uid,
        phone: p.phone,
        name: name,
        role: p.role,
        governorateId: _location.governorateId,
        areaId: _location.areaId,
        neighborhood: _location.neighborhood,
        landmark: _location.landmark,
        termsVersion: p.termsVersion,
      ),
      isProvider: p.role == UserRole.provider,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.editProfile)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                children: [
                  // Profile photo: saved at once (separate from «حفظ»).
                  Center(
                    child: Column(
                      children: [
                        AppAvatar(uid: widget.profile.uid, name: widget.profile.name, radius: 44),
                        TextButton.icon(
                          onPressed: () async {
                            final bytes = await pickPhoto(context);
                            if (bytes != null) {
                              AppServices.photos.setAvatar(widget.profile.uid, bytes);
                            }
                          },
                          icon: const Icon(Icons.photo_camera_outlined),
                          label: const Text(AppStrings.changePhoto),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppTextField(
                    label: AppStrings.nameLabel,
                    controller: _name,
                    errorText: _nameError,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    AppStrings.locationLabel,
                    style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  PickerField(text: _location.label, hint: '', onTap: _pickLocation),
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
