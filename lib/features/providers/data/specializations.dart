import 'package:flutter/material.dart';

/// A service specialization. Each provider chooses exactly ONE.
///
/// Like locations: we save the English [id] in Firestore and show the
/// Arabic [name], so names can be corrected without breaking saved data.
class Specialization {
  const Specialization(this.id, this.name, this.icon);

  final String id;
  final String name;
  final IconData icon;
}

/// DRAFT list — please review: add, remove or rename.
abstract final class Specializations {
  static const List<Specialization> all = [
    Specialization('plumbing', 'سباكة', Icons.plumbing),
    Specialization('electrical', 'كهرباء', Icons.electrical_services),
    Specialization('solar', 'طاقة شمسية', Icons.solar_power),
    Specialization('carpentry', 'نجارة', Icons.carpenter),
    Specialization('blacksmith', 'حدادة', Icons.hardware),
    Specialization('painting', 'دهان', Icons.format_paint),
    Specialization('tiling', 'بلاط وسيراميك', Icons.grid_on),
    Specialization('aluminum', 'ألمنيوم وزجاج', Icons.window),
    Specialization('ac', 'تبريد وتكييف', Icons.ac_unit),
    Specialization('appliances', 'صيانة أجهزة منزلية', Icons.kitchen),
    Specialization('phones', 'صيانة جوالات وحواسيب', Icons.phone_android),
    Specialization('construction', 'بناء وترميم', Icons.construction),
  ];

  static Specialization? byId(String? id) {
    for (final s in all) {
      if (s.id == id) return s;
    }
    return null;
  }
}
