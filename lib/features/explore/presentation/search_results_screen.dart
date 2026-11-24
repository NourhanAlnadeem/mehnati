import 'package:flutter/material.dart';

import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/arabic_text.dart';
import '../../location/data/gaza_locations.dart';
import '../../profile/domain/user_profile.dart';
import '../../providers/data/provider_repository.dart';
import '../../providers/data/specializations.dart';
import '../../providers/domain/provider_profile.dart';
import '../../providers/presentation/provider_card.dart';
import '../../providers/presentation/provider_details_screen.dart';

/// Search results (Figma Customer 14): search field, filter pills,
/// result count and "your area first" ordering.
///
/// Version 1 filters: "covers my area" and "highest rating".
/// Not included: "available now" (no availability data yet).
class SearchResultsScreen extends StatefulWidget {
  const SearchResultsScreen({
    super.key,
    required this.profile,
    required this.providers,
    this.initialQuery = '',
    this.specializationId,
  });

  final UserProfile profile;
  final ProviderRepository providers;
  final String initialQuery;
  final String? specializationId;

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  late final _queryController = TextEditingController(
    text: widget.initialQuery.isNotEmpty
        ? widget.initialQuery
        : Specializations.byId(widget.specializationId)?.name ?? '',
  );
  late final Future<List<ProviderProfile>> _all = widget.providers.fetchNearby(
    areaId: widget.profile.areaId,
    governorateId: widget.profile.governorateId,
  );

  bool _onlyMyArea = false;
  bool _byRating = false;
  bool _onlyAvailable = false;

  @override
  void dispose() {
    _queryController.dispose();
    super.dispose();
  }

  /// Filtering happens on the phone, so typing does not need internet.
  List<ProviderProfile> _filter(List<ProviderProfile> all) {
    final query = _queryController.text;
    final myArea = widget.profile.areaId;

    final list = all.where((p) {
      final specialization =
          Specializations.byId(p.specializationId)?.name ?? '';
      final matchesText = arabicContains(
        '${p.name} $specialization ${p.bio ?? ''}',
        query,
      );
      final coversMe = p.coverageAreaIds.contains(myArea);
      return matchesText &&
          (!_onlyMyArea || coversMe) &&
          (!_onlyAvailable || p.isAvailable);
    }).toList();

    list.sort((a, b) {
      if (!_byRating) {
        final aCovers = a.coverageAreaIds.contains(myArea) ? 0 : 1;
        final bCovers = b.coverageAreaIds.contains(myArea) ? 0 : 1;
        if (aCovers != bCovers) return aCovers - bCovers;
      }
      return b.ratingAverage.compareTo(a.ratingAverage);
    });
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final governorate =
        GazaLocations.governorateById(widget.profile.governorateId)?.name ?? '';
    final area =
        GazaLocations.areaById(
          widget.profile.governorateId,
          widget.profile.areaId,
        )?.name ??
        '';

    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.searchResults)),
      body: FutureBuilder<List<ProviderProfile>>(
        future: _all,
        builder: (context, snapshot) {
          final results = snapshot.hasData
              ? _filter(snapshot.data!)
              : const <ProviderProfile>[];

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.screenPadding),
            children: [
              TextField(
                controller: _queryController,
                autofocus:
                    widget.initialQuery.isEmpty &&
                    widget.specializationId == null,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: AppStrings.searchHint,
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.primary,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    borderSide: const BorderSide(color: AppColors.inputBorder),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  _FilterPill(
                    label: '$area، $governorate',
                    selected: _onlyMyArea,
                    onTap: () => setState(() => _onlyMyArea = !_onlyMyArea),
                  ),
                  _FilterPill(
                    label: AppStrings.filterRating,
                    selected: _byRating,
                    onTap: () => setState(() => _byRating = !_byRating),
                  ),
                  _FilterPill(
                    label: AppStrings.filterAvailable,
                    selected: _onlyAvailable,
                    onTap: () =>
                        setState(() => _onlyAvailable = !_onlyAvailable),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              if (snapshot.connectionState != ConnectionState.done)
                const Center(child: CircularProgressIndicator())
              else if (snapshot.hasError)
                Text(AppStrings.loadError, style: AppTextStyles.secondary)
              else ...[
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${results.length} ${AppStrings.resultsWord}',
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      _byRating
                          ? AppStrings.sortRating
                          : AppStrings.sortMyAreaFirst,
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                if (results.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xl,
                    ),
                    child: Text(
                      AppStrings.noResults,
                      style: AppTextStyles.secondary,
                      textAlign: TextAlign.center,
                    ),
                  ),
                for (final p in results) ...[
                  ProviderCard(
                    provider: p,
                    customerAreaId: widget.profile.areaId,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ProviderDetailsScreen(
                          provider: p,
                          customer: widget.profile,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.betweenCards),
                ],
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Filter pill: filled teal when selected (Figma Customer 14).
class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.pill),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.inputBorder,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.secondary.copyWith(
            color: selected ? AppColors.onPrimary : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
