import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../location/data/gaza_locations.dart';
import '../../profile/domain/user_profile.dart';
import '../../providers/data/provider_repository.dart';
import '../../providers/data/specializations.dart';
import '../../providers/domain/provider_profile.dart';
import '../../providers/presentation/provider_card.dart';

/// Customer "Explore" tab: pick a specialization, see providers who
/// cover the customer's area.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, required this.profile, required this.providers});

  final UserProfile profile;
  final ProviderRepository providers;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  String _specializationId = Specializations.all.first.id;

  @override
  Widget build(BuildContext context) {
    final areaName =
        GazaLocations.areaById(widget.profile.governorateId, widget.profile.areaId)?.name ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.appName)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        children: [
          Text(AppStrings.exploreTitle, style: AppTextStyles.headline),
          Text('📍 $areaName', style: AppTextStyles.secondary),
          const SizedBox(height: AppSpacing.lg),

          // Specialization chips (pill shape, Figma DS 03 "دائرية بالكامل").
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final s in Specializations.all)
                ChoiceChip(
                  avatar: Icon(s.icon, size: 18),
                  label: Text(s.name),
                  selected: _specializationId == s.id,
                  showCheckmark: false,
                  selectedColor: AppColors.surfaceMuted,
                  side: BorderSide(
                    color: _specializationId == s.id ? AppColors.primary : AppColors.divider,
                  ),
                  shape: const StadiumBorder(),
                  onSelected: (_) => setState(() => _specializationId = s.id),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),

          Text(AppStrings.providersInArea, style: AppTextStyles.title),
          const SizedBox(height: AppSpacing.md),

          StreamBuilder<List<ProviderProfile>>(
            // A new key per specialization starts a new query when it changes.
            key: ValueKey(_specializationId),
            stream: widget.providers.watchProvidersFor(
              specializationId: _specializationId,
              areaId: widget.profile.areaId,
            ),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Text('${snapshot.error}', style: AppTextStyles.caption);
              }
              if (!snapshot.hasData) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.xl),
                    child: CircularProgressIndicator(),
                  ),
                );
              }
              final list = snapshot.data!;
              if (list.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: Text(AppStrings.noProviders,
                      style: AppTextStyles.secondary, textAlign: TextAlign.center),
                );
              }
              return Column(
                children: [
                  for (final p in list) ...[
                    ProviderCard(provider: p, showCoversArea: true),
                    const SizedBox(height: AppSpacing.betweenCards),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
