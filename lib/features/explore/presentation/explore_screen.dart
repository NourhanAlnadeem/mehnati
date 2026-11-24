import 'package:flutter/material.dart';

import '../../../app/services.dart';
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
import '../../providers/presentation/provider_details_screen.dart';
import '../../requests/presentation/request_form_screen.dart';
import 'category_tile.dart';
import 'search_results_screen.dart';

/// Customer home "استكشاف" (Figma Customer 13):
/// location pill, search, "describe your problem and get offers" banner,
/// 4 categories + "show all", providers in the area.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({
    super.key,
    required this.profile,
    required this.providers,
  });

  final UserProfile profile;
  final ProviderRepository providers;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  late Future<List<ProviderProfile>> _nearby = _load();

  Future<List<ProviderProfile>> _load() => widget.providers.fetchNearby(
    areaId: widget.profile.areaId,
    governorateId: widget.profile.governorateId,
  );

  Future<void> _refresh() async {
    setState(() => _nearby = _load());
    await _nearby;
  }

  void _openSearch({String query = '', String? specializationId}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SearchResultsScreen(
          profile: widget.profile,
          providers: widget.providers,
          initialQuery: query,
          specializationId: specializationId,
        ),
      ),
    );
  }

  void _openProvider(ProviderProfile provider) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            ProviderDetailsScreen(provider: provider, customer: widget.profile),
      ),
    );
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
      appBar: AppBar(
        title: const Text(AppStrings.appName),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(
              end: AppSpacing.screenPadding,
            ),
            child: PillTag('$area، $governorate'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refresh, // pull down to reload
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          children: [
            // Search field: opens the results screen.
            TextField(
              readOnly: true,
              onTap: _openSearch,
              decoration: InputDecoration(
                hintText: AppStrings.searchHint,
                prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  borderSide: const BorderSide(color: AppColors.inputBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  borderSide: const BorderSide(color: AppColors.inputBorder),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),

            // Figma banner: one request, offers from several providers.
            _OffersBanner(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => RequestFormScreen(
                    customer: widget.profile,
                    requests: AppServices.requests,
                    notifications: AppServices.notifications,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            _SectionHeader(
              title: AppStrings.categories,
              action: AppStrings.showAll,
              onAction: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => _AllCategoriesScreen(
                    onSelect: (s) => _openSearch(specializationId: s.id),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                for (final s in Specializations.all.take(4))
                  Expanded(
                    child: CategoryTile(
                      specialization: s,
                      onTap: () => _openSearch(specializationId: s.id),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            // "Top providers" in Figma; at launch nobody has ratings yet,
            // so the honest title is "providers in your area" sorted by rating.
            const _SectionHeader(title: AppStrings.providersInArea),
            const SizedBox(height: AppSpacing.sm),
            FutureBuilder<List<ProviderProfile>>(
              future: _nearby,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const Padding(
                    padding: EdgeInsets.all(AppSpacing.xl),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                if (snapshot.hasError) {
                  return _Message(AppStrings.loadError, onRetry: _refresh);
                }
                final list = [...snapshot.data!]
                  // Providers covering my area first, then by rating.
                  ..sort((a, b) {
                    final aCovers =
                        a.coverageAreaIds.contains(widget.profile.areaId)
                        ? 0
                        : 1;
                    final bCovers =
                        b.coverageAreaIds.contains(widget.profile.areaId)
                        ? 0
                        : 1;
                    if (aCovers != bCovers) return aCovers - bCovers;
                    return b.ratingAverage.compareTo(a.ratingAverage);
                  });
                if (list.isEmpty)
                  return const _Message(AppStrings.noProvidersYet);
                return Column(
                  children: [
                    for (final p in list.take(10)) ...[
                      ProviderCard(
                        provider: p,
                        customerAreaId: widget.profile.areaId,
                        onTap: () => _openProvider(p),
                      ),
                      const SizedBox(height: AppSpacing.betweenCards),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _OffersBanner extends StatelessWidget {
  const _OffersBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.describeAndGetOffers,
                  style: AppTextStyles.title.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
                Text(
                  AppStrings.describeAndGetOffersSub,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          FilledButton(
            onPressed: onTap,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.surface,
              foregroundColor: AppColors.primary,
              shape: const StadiumBorder(),
            ),
            child: const Text(AppStrings.requestNow),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(title, style: AppTextStyles.title)),
        if (action != null)
          TextButton(
            onPressed: onAction,
            child: Text(action!, style: AppTextStyles.secondary),
          ),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message(this.text, {this.onRetry});

  final String text;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
      child: Column(
        children: [
          Text(
            text,
            style: AppTextStyles.secondary,
            textAlign: TextAlign.center,
          ),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: const Text(AppStrings.retry)),
        ],
      ),
    );
  }
}

/// "عرض الكل": every category in a 3-column grid.
class _AllCategoriesScreen extends StatelessWidget {
  const _AllCategoriesScreen({required this.onSelect});

  final ValueChanged<Specialization> onSelect;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.categories)),
      body: GridView.count(
        crossAxisCount: 3,
        padding: const EdgeInsets.all(AppSpacing.screenPadding),
        mainAxisSpacing: AppSpacing.md,
        childAspectRatio: 0.9,
        children: [
          for (final s in Specializations.all)
            CategoryTile(
              specialization: s,
              onTap: () {
                Navigator.of(context).pop();
                onSelect(s);
              },
            ),
        ],
      ),
    );
  }
}
