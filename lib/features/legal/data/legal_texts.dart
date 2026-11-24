/// Draft Terms of Use and Privacy Policy for Mehnati (training project).
///
/// IMPORTANT: this is a simple draft written for a training project.
/// It is NOT reviewed legal text. Before a public release, a qualified
/// person must review it.
///
/// The texts live inside the app (not on a website) so they open
/// even without internet.
class LegalSection {
  const LegalSection(this.title, this.body);

  final String title;
  final String body;
}

class LegalDocument {
  const LegalDocument({
    required this.title,
    required this.updated,
    required this.sections,
  });

  final String title;
  final String updated;
  final List<LegalSection> sections;
}

abstract final class LegalTexts {
  /// Change this when the texts change, so we know which version a user accepted.
  static const String version = '2026-11-24';

  static const LegalDocument terms = LegalDocument(
    title: 'شروط الاستخدام',
    updated: 'آخر تحديث: 24 نوفمبر 2026',
    sections: [
      LegalSection(
        'ما هو مِهنتي؟',
        'مِهنتي تطبيق يربط العملاء بالحرفيين ومقدّمي الخدمات في مناطق قطاع غزة. '
            'التطبيق وسيط للتعارف وتنظيم الطلبات فقط، وليس طرفًا في الاتفاق بين العميل والحرفي.',
      ),
      LegalSection(
        'الحساب',
        'يتم إنشاء الحساب وتسجيل الدخول برقم الهاتف ورمز تحقق يصلك برسالة نصية. '
            'أنت مسؤول عن صحة رقمك وعدم مشاركة رمز التحقق مع أي شخص.',
      ),
      LegalSection(
        'مسؤولية الطرفين',
        'يتفق العميل والحرفي مباشرة على تفاصيل العمل والسعر والموعد. '
            'مِهنتي لا يضمن جودة العمل أو التزام أي طرف، لكننا نعمل على عرض التقييمات لمساعدتك على الاختيار.',
      ),
      LegalSection(
        'الاستخدام المقبول',
        'يُمنع نشر معلومات كاذبة أو مسيئة، أو انتحال شخصية الآخرين، أو استخدام التطبيق لأي غرض مخالف للقانون. '
            'يحق لنا إيقاف أي حساب يخالف هذه الشروط.',
      ),
      LegalSection(
        'التعديلات',
        'قد نحدّث هذه الشروط. سنعلمك داخل التطبيق عند أي تغيير مهم.',
      ),
    ],
  );

  static const LegalDocument privacy = LegalDocument(
    title: 'سياسة الخصوصية',
    updated: 'آخر تحديث: 24 نوفمبر 2026',
    sections: [
      LegalSection(
        'البيانات التي نجمعها',
        'رقم الهاتف، والاسم، والمحافظة والمنطقة والحي، ودورك في التطبيق (عميل أو حرفي). '
            'وللحرفي: التخصص ومناطق الخدمة. وكذلك الطلبات والتقييمات التي تنشئها.',
      ),
      LegalSection(
        'لماذا نجمعها',
        'لتسجيل دخولك، وعرض الحرفيين القريبين منك، وإيصال طلبك للحرفي المناسب، وتحسين التطبيق.',
      ),
      LegalSection(
        'من يعالج بياناتك',
        'نستخدم خدمات Google Firebase لتسجيل الدخول وحفظ البيانات. '
            'عند التحقق من رقمك يرسل Firebase رسالة نصية، وتحتفظ Google برقم الهاتف لمنع إساءة الاستخدام والرسائل المزعجة.',
      ),
      LegalSection(
        'ما يراه الآخرون',
        'يرى العميل اسم الحرفي وتخصصه ومناطق خدمته وتقييماته. '
            'لا نعرض رقم هاتفك لأي شخص إلا بعد قبول الطلب بين الطرفين.',
      ),
      LegalSection(
        'حذف بياناتك',
        'يمكنك طلب حذف حسابك وبياناتك في أي وقت من صفحة حسابي أو بالتواصل معنا.',
      ),
    ],
  );
}
