/// All user-facing Arabic text in one place.
///
/// Version 1 is Arabic only, so we keep strings here instead of a full
/// translation system. Moving to .arb files later is easy from here.
abstract final class AppStrings {
  static const String appName = 'مِهنتي';
  static const String appTagline = 'سوق المهارات المحلي في قطاع غزة';

  // Phone screen (Figma Common 3)
  static const String phoneTitle = 'أدخل رقم هاتفك';
  static const String phoneSubtitle = 'سنرسل لك رمز تحقق لتسجيل الدخول أو إنشاء حساب';
  static const String phoneLabel = 'رقم الهاتف';
  static const String phoneHint = '59 123 4567';
  static const String phoneInvalid = 'أدخل رقم جوال صحيح يبدأ بـ 059 أو 056';
  static const String sendCode = 'إرسال رمز التحقق';
  static const String sendingCode = 'جارٍ الإرسال...';

  // OTP screen (Figma Common 4)
  static const String otpTitle = 'رمز التحقق';
  static const String otpSubtitle = 'أدخل الرمز المكوّن من 6 أرقام المرسل إلى';
  static const String verify = 'تحقق';
  static const String verifying = 'جارٍ التحقق...';
  static const String resendIn = 'إعادة الإرسال خلال';
  static const String resend = 'إعادة إرسال الرمز';
  static const String changeNumber = 'تغيير الرقم';

  // Choose role (Figma Common 5)
  static const String roleTitle = 'اختر نقطة البداية';
  static const String roleSubtitle = 'يمكنك التبديل لاحقًا من حسابك';
  static const String roleCustomer = 'أحتاج خدمة';
  static const String roleCustomerDesc = 'اطلب حرفيًا موثوقًا قريبًا منك';
  static const String roleProvider = 'أقدّم خدمة';
  static const String roleProviderDesc = 'استقبل طلبات العمل في منطقتك';
  static const String continueLabel = 'متابعة';

  // Onboarding: name and location (Figma Location 73–74)
  static const String nameTitle = 'اسمك';
  static const String nameSubtitle = 'يظهر اسمك للطرف الآخر عند الطلب';
  static const String nameLabel = 'الاسم الكامل';
  static const String nameHint = 'مثال: محمد الأسطل';
  static const String nameInvalid = 'اكتب اسمك (حرفان على الأقل)';
  static const String governorateTitle = 'المحافظة';
  static const String governorateSubtitle = 'اختر المحافظة التي تسكن فيها';
  static const String areaTitle = 'المنطقة';
  static const String finishSetup = 'إنهاء الإعداد';

  // Provider setup (Figma DS 06 + Location 78)
  static const String specializationTitle = 'تخصصك';
  static const String specializationSubtitle = 'اختر تخصصًا واحدًا يظهر للعملاء';
  static const String coverageTitle = 'مناطق عملك';
  static const String coverageSubtitle = 'اختر كل المناطق التي تستطيع الوصول إليها';
  static const String bioTitle = 'نبذة عنك';
  static const String bioSubtitle = 'اختياري: سطر يساعد العملاء على اختيارك';
  static const String bioLabel = 'النبذة';
  static const String bioHint = 'مثال: خبرة 10 سنوات في تمديدات المياه';

  // Home tabs (Figma DS 07, without «الرسائل» in version 1)
  static const String tabExplore = 'استكشاف';
  static const String tabRequests = 'طلباتي';
  static const String tabNotifications = 'الإشعارات';
  static const String tabAccount = 'حسابي';
  static const String comingSoon = 'قريبًا';

  // Explore
  static const String exploreTitle = 'ماذا تحتاج اليوم؟';
  static const String providersInArea = 'حِرفيون يغطون منطقتك';
  static const String noProviders = 'لا يوجد حِرفيون لهذا التخصص في منطقتك بعد';
  static const String newProvider = 'جديد';
  static const String coversYourArea = 'يغطي منطقتك';

  // Provider home
  static const String myWorkProfile = 'ملفي المهني';
  static const String requestsWillAppear = 'ستظهر هنا طلبات العملاء في منطقتك';

  // Account
  static const String signOut = 'تسجيل الخروج';
}
