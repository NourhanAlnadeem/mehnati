/// Governorates and areas of the Gaza Strip.
///
/// Stored inside the app (not downloaded) so the location screens work
/// with no internet. The neighborhood is typed by the user, because
/// neighborhood names vary a lot.
///
/// DRAFT: please review names and add missing areas.
/// Each item has a stable English [id] saved in Firestore, and an Arabic
/// [name] shown on screen. If a name is corrected later, the id stays the
/// same, so saved users are not affected.
class Area {
  const Area(this.id, this.name);

  final String id;
  final String name;
}

class Governorate {
  const Governorate(this.id, this.name, this.areas);

  final String id;
  final String name;
  final List<Area> areas;
}

abstract final class GazaLocations {
  static const List<Governorate> governorates = [
    Governorate('north_gaza', 'شمال غزة', [
      Area('jabalia', 'جباليا البلد'),
      Area('jabalia_camp', 'مخيم جباليا'),
      Area('beit_lahia', 'بيت لاهيا'),
      Area('beit_hanoun', 'بيت حانون'),
      Area('um_al_nasser', 'أم النصر'),
    ]),
    Governorate('gaza', 'غزة', [
      Area('rimal', 'الرمال'),
      Area('shujaiya', 'الشجاعية'),
      Area('zeitoun', 'الزيتون'),
      Area('tuffah', 'التفاح'),
      Area('daraj', 'الدرج'),
      Area('sheikh_radwan', 'الشيخ رضوان'),
      Area('nasr', 'النصر'),
      Area('tal_al_hawa', 'تل الهوى'),
      Area('sabra', 'الصبرة'),
      Area('shati_camp', 'مخيم الشاطئ'),
      Area('sheikh_ijlin', 'الشيخ عجلين'),
    ]),
    Governorate('deir_al_balah', 'دير البلح (الوسطى)', [
      Area('deir_al_balah_city', 'دير البلح'),
      Area('nuseirat', 'النصيرات'),
      Area('bureij', 'البريج'),
      Area('maghazi', 'المغازي'),
      Area('zawaida', 'الزوايدة'),
    ]),
    Governorate('khan_younis', 'خانيونس', [
      Area('khan_younis_city', 'خانيونس البلد'),
      Area('khan_younis_camp', 'مخيم خانيونس'),
      Area('bani_suhaila', 'بني سهيلا'),
      Area('abasan_kabira', 'عبسان الكبيرة'),
      Area('abasan_saghira', 'عبسان الصغيرة'),
      Area('khuzaa', 'خزاعة'),
      Area('qarara', 'القرارة'),
      Area('mawasi_khan_younis', 'المواصي'),
    ]),
    Governorate('rafah', 'رفح', [
      Area('rafah_city', 'رفح البلد'),
      Area('tal_al_sultan', 'تل السلطان'),
      Area('shaboura', 'الشابورة'),
      Area('jenina', 'الجنينة'),
      Area('khirbet_al_adas', 'خربة العدس'),
    ]),
  ];

  static Governorate? governorateById(String? id) {
    for (final g in governorates) {
      if (g.id == id) return g;
    }
    return null;
  }

  static Area? areaById(String? governorateId, String? areaId) {
    final governorate = governorateById(governorateId);
    if (governorate == null) return null;
    for (final a in governorate.areas) {
      if (a.id == areaId) return a;
    }
    return null;
  }
}
