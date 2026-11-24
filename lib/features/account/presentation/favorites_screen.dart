import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../app/services.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../profile/domain/user_profile.dart';
import '../../providers/domain/provider_profile.dart';
import '../../providers/presentation/provider_card.dart';
import '../../providers/presentation/provider_details_screen.dart';

/// "المفضلة": providers the customer saved with the heart button.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, required this.profile});

  final UserProfile profile;

  /// Loads the providers by id, 10 at a time (Firestore's whereIn limit).
  Future<List<ProviderProfile>> _load(Set<String> ids) async {
    final list = <ProviderProfile>[];
    final all = ids.toList();
    for (var i = 0; i < all.length; i += 10) {
      final chunk = all.sublist(i, i + 10 > all.length ? all.length : i + 10);
      final q = await FirebaseFirestore.instance
          .collection('providers')
          .where(FieldPath.documentId, whereIn: chunk)
          .get();
      list.addAll([
        for (final d in q.docs) ProviderProfile.fromFirestore(d.id, d.data()),
      ]);
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.favorites)),
      body: StreamBuilder<Set<String>>(
        stream: AppServices.profiles.watchFavoriteIds(profile.uid),
        builder: (context, idsSnap) {
          final ids = idsSnap.data;
          if (ids == null)
            return const Center(child: CircularProgressIndicator());
          if (ids.isEmpty) {
            return Center(
              child: Text(
                AppStrings.noFavorites,
                style: AppTextStyles.secondary,
              ),
            );
          }
          return FutureBuilder<List<ProviderProfile>>(
            // A new key reloads when the set of favorites changes.
            key: ValueKey(ids.join(',')),
            future: _load(ids),
            builder: (context, snap) {
              if (!snap.hasData)
                return const Center(child: CircularProgressIndicator());
              return ListView(
                padding: const EdgeInsets.all(AppSpacing.screenPadding),
                children: [
                  for (final p in snap.data!) ...[
                    ProviderCard(
                      provider: p,
                      customerAreaId: profile.areaId,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ProviderDetailsScreen(
                            provider: p,
                            customer: profile,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.betweenCards),
                  ],
                ],
              );
            },
          );
        },
      ),
    );
  }
}
