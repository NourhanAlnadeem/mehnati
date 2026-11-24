import '../../location/data/gaza_locations.dart';

/// A named address the customer reuses, e.g. «المنزل» or «بيت أهلي».
class SavedAddress {
  const SavedAddress({
    this.id = '',
    required this.label,
    required this.governorateId,
    required this.areaId,
    this.neighborhood,
    this.landmark,
  });

  final String id;
  final String label;
  final String governorateId;
  final String areaId;
  final String? neighborhood;
  final String? landmark;

  String get description {
    final g = GazaLocations.governorateById(governorateId)?.name ?? '';
    final a = GazaLocations.areaById(governorateId, areaId)?.name ?? '';
    final n = (neighborhood ?? '').isEmpty ? '' : '$neighborhood · ';
    return '$n$a، $g';
  }

  factory SavedAddress.fromFirestore(String id, Map<String, dynamic> d) =>
      SavedAddress(
        id: id,
        label: d['label'] as String? ?? '',
        governorateId: d['governorateId'] as String? ?? '',
        areaId: d['areaId'] as String? ?? '',
        neighborhood: d['neighborhood'] as String?,
        landmark: d['landmark'] as String?,
      );

  Map<String, dynamic> toDocument() => {
    'label': label,
    'governorateId': governorateId,
    'areaId': areaId,
    if ((neighborhood ?? '').isNotEmpty) 'neighborhood': neighborhood,
    if ((landmark ?? '').isNotEmpty) 'landmark': landmark,
  };
}
