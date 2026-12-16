/// All user-facing Arabic text in one place.
///
/// Version 1 is Arabic only, so we keep strings here instead of a full
/// translation system. Moving to .arb files later is easy from here.
abstract final class AppStrings {
  // Same spelling as Figma and the phone launcher (no diacritic).
  static const String appName = 'مهنتي';
  static const String appTagline = 'حرفيّك القريب، بضغطة زر';

  // Onboarding (Figma Common 2). Texts describe version 1 features only.
  static const String skip = 'تخطي';
  static const String next = 'التالي';
  static const String start = 'ابدأ';
  static const String onboarding1Title = 'حرفيّون قريبون منك';
  static const String onboarding1Body = 'ابحث حسب التخصص والمنطقة في كل محافظات قطاع غزة.';
  static const String onboarding2Title = 'اطلب أي خدمة بسهولة';
  static const String onboarding2Body =
      'صف مشكلتك وأرسل طلبك لحرفي يغطي منطقتك، وتابع حالته خطوة بخطوة.';
  static const String onboarding3Title = 'ادفع بعد الإنجاز';
  static const String onboarding3Body =
      'السعر متفق عليه قبل الحجز، ولا تدفع قبل أن تتأكد أن العمل سليم.';

  // Phone screen (Figma Common 3)
  static const String phoneTitle = 'أدخل رقم هاتفك';
  static const String phoneSubtitle = 'سنرسل لك رمز تحقق لتسجيل الدخول';
  static const String phoneLabel = 'رقم الهاتف';
  static const String phoneHint = '59 000 0000';
  static const String phoneInvalid = 'أدخل رقم جوال صحيح يبدأ بـ 059 أو 056';
  static const String sendCode = 'إرسال رمز التحقق';
  static const String sendingCode = 'جارٍ الإرسال...';

  // OTP screen (Figma Common 4)
  static const String otpTitle = 'رمز التحقق';
  // Figma said "أدخلنا ... 4 أرقام": fixed to "أرسلنا" and 6 digits.
  static const String otpSubtitle = 'أرسلنا رمزًا مكوّنًا من 6 أرقام إلى الرقم:';
  static const String verify = 'تحقق';
  static const String verifying = 'جارٍ التحقق...';
  static const String resendIn = 'إعادة الإرسال بعد';
  static const String resend = 'إعادة الإرسال';
  static const String changeNumber = 'تعديل الرقم';
  static const String otpNetworkNote =
      'قد تتأخر الرسالة عند ضعف الشبكة. انتظر قليلًا قبل طلب رمز جديد؛ آخر رمز يصلك هو الصالح.';

  // Choose role (Figma Common 5)
  static const String roleTitle = 'اختر نقطة البداية';
  static const String roleSubtitle = 'حساب واحد بوضعين. يمكنك التبديل بينهما في أي وقت من حسابي.';
  static const String roleCustomer = 'أحتاج خدمة';
  static const String roleCustomerDesc = 'تصفّح الحرفيين، اطلب الخدمة، وتابع طلباتك.';
  static const String roleProvider = 'أقدّم خدمة';
  static const String roleProviderDesc = 'استقبل الطلبات في منطقتك وابنِ سمعتك بالتقييمات.';
  static const String continueLabel = 'متابعة';

  // Complete profile (Figma Customer 2)
  static const String completeProfileTitle = 'أكمل ملفك الشخصي';
  static const String nameLabel = 'الاسم الكامل';
  static const String nameHint = 'اكتب اسمك';
  static const String nameInvalid = 'اكتب اسمك (حرفان على الأقل)';
  static const String locationLabel = 'موقعك';
  static const String locationHint = 'المحافظة ← المنطقة ← الحي';
  static const String locationRequired = 'اختر موقعك';
  static const String locationHelp = 'اختر موقعك من القائمة؛ لا نحتاج إلى تحديد موقعك تلقائيًا.';
  static const String saveAndContinue = 'حفظ ومتابعة';

  // Location picker (Figma Location 73–75)
  static const String pickLocationTitle = 'اختر موقعك';
  static const String stepGovernorate = 'المحافظة';
  static const String stepArea = 'المنطقة';
  static const String stepNeighborhood = 'الحي';
  static const String stepNow = 'الآن';
  static const String governorateQuestion = 'في أي محافظة أنت؟';
  static const String governorateHelp = 'اختر من القائمة؛ لا نحتاج إلى تحديد موقعك تلقائيًا.';
  static const String areaSearchHint = 'ابحث عن منطقة في';
  static const String areasOf = 'مناطق محافظة';
  static const String neighborhoodQuestion = 'الحي والمَعلم (اختياري)';
  static const String neighborhoodHelp = 'يساعد الحرفي على الوصول إليك. يمكنك تخطيه الآن.';
  static const String neighborhoodLabel = 'الحي أو الشارع';
  static const String neighborhoodHint = 'مثال: شارع عمر المختار';
  static const String landmarkLabel = 'معلم قريب';
  static const String landmarkHint = 'مثال: قرب مسجد الشفاء';
  static const String confirmLocation = 'تأكيد الموقع';

  // Provider setup (Figma Provider 1)
  static const String providerSetupTitle = 'إكمال ملف المزوّد';
  static const String providerMode = 'وضع المزوّد';
  static const String specializationLabel = 'التخصص (واحد فقط)';
  static const String specializationHint = 'اختر تخصصك';
  static const String experienceLabel = 'سنوات الخبرة';
  static const String experienceHint = 'مثال: 5';
  static const String coverageLabel = 'مناطق التغطية (يمكن اختيار أكثر من منطقة)';
  static const String coverageHint = 'اختر مناطق عملك';
  static const String coverageTitle = 'مناطق التغطية';
  static const String bioLabel = 'نبذة تعريفية';
  static const String bioHint = 'عرّف بنفسك وبخبرتك...';
  static const String requiredField = 'هذا الحقل مطلوب';
  static const String save = 'حفظ';
  static const String done = 'تم';

  // Home tabs (Figma DS 07, without «الرسائل» in version 1)
  static const String tabExplore = 'استكشاف';
  static const String tabRequests = 'طلباتي';
  static const String tabNotifications = 'الإشعارات';
  static const String tabAccount = 'حسابي';
  static const String comingSoon = 'قريبًا';

  // Explore (Figma Customer 13) and search results (Customer 14)
  static const String searchHint = 'ابحث عن خدمة أو حرفي...';
  static const String categories = 'التصنيفات';
  static const String showAll = 'عرض الكل';
  static const String providersInArea = 'حِرفيون في منطقتك';
  static const String noProvidersYet = 'لا يوجد حِرفيون في منطقتك بعد';
  static const String loadError = 'تعذّر التحميل. تحقّق من الاتصال وحاول مجددًا.';
  static const String retry = 'إعادة المحاولة';
  static const String newProvider = 'جديد';
  static const String ratingsWord = 'تقييم';
  static const String coversYourArea = 'يغطي منطقتك';
  static const String nearbyArea = 'منطقة مجاورة';
  static const String searchResults = 'نتائج البحث';
  static const String filterRating = 'الأعلى تقييمًا';
  static const String resultsWord = 'نتيجة';
  static const String sortMyAreaFirst = 'الترتيب: منطقتك أولًا';
  static const String sortRating = 'الترتيب: الأعلى تقييمًا';
  static const String noResults = 'لا توجد نتائج. جرّب كلمة أخرى.';

  // Provider profile seen by customers
  static const String providerProfileTitle = 'ملف الحرفي';
  static const String covers = 'يغطي';
  static const String latestReviews = 'آخر التقييمات';
  static const String noReviewsYet = 'لا توجد تقييمات بعد';
  static const String requestService = 'اطلب الخدمة';

  // Provider home
  static const String myWorkProfile = 'ملفي المهني';
  static const String requestsWillAppear = 'ستظهر هنا طلبات العملاء في منطقتك';

  // Account (Figma Common 11)
  static const String signOut = 'تسجيل الخروج';
  static const String generalSection = 'عام';
  static const String helpAndLegal = 'المساعدة والشروط والخصوصية';
  static const String switchToProvider = 'التبديل إلى وضع المزوّد';
  static const String switchToCustomer = 'التبديل إلى وضع العميل';
  static const String deleteAccount = 'حذف الحساب';
  static const String deleteAccountTitle = 'حذف الحساب نهائيًا؟';
  static const String deleteAccountBody = 'سيتم حذف ملفك وبياناتك ولا يمكن التراجع عن ذلك.';
  static const String cancel = 'إلغاء';

  // Request form (Figma Customer "طلب خدمة")
  static const String requestFormTitle = 'طلب خدمة';
  static const String serviceTypeLabel = 'نوع الخدمة';
  static const String providerLabel = 'الحرفي';
  static const String problemLabel = 'وصف المشكلة';
  static const String problemHint = 'اشرح ما تحتاجه بالتفصيل...';
  static const String problemTooShort = 'اكتب وصفًا أوضح (5 أحرف على الأقل)';
  static const String requestLocationLabel = 'الموقع';
  static const String preferredTimeLabel = 'الموعد المفضّل';
  static const String timeAsap = 'في أقرب وقت';
  static const String timeToday = 'اليوم';
  static const String timeScheduled = 'اختيار موعد';
  static const String scheduleHint = 'مثال: السبت بعد العصر';
  static const String sendRequest = 'إرسال الطلب';
  static const String offlineSaveNote = 'يُحفظ على جهازك، ويمكنك إرساله لاحقًا';

  // Request sent (Figma Customer "تم إرسال الطلب")
  static const String requestSentTitle = 'تم إرسال طلبك';
  static const String requestSentBody = 'أرسلناه إلى';
  static const String requestSentBody2 = 'سنخبرك فور رده.';
  static const String whatNext = 'ماذا يحدث الآن؟';
  static const String next1Title = 'يراجع الحرفي طلبك';
  static const String next1Body = 'يقبله أو يعتذر';
  static const String next2Title = 'يتواصل معك بعد القبول';
  static const String next2Body = 'يظهر رقم كل منكما للآخر بعد القبول فقط';
  static const String next3Title = 'ينجز العمل';
  static const String next3Body = 'الدفع نقدًا للحرفي بعد إنجاز العمل';
  static const String trackRequest = 'متابعة الطلب';
  static const String backHome = 'العودة إلى الرئيسية';

  // Requests lists (Figma "طلباتي" / provider "الطلبات")
  static const String tabActive = 'النشطة';
  static const String tabHistory = 'السجل';
  static const String tabNewRequests = 'طلبات جديدة';
  static const String tabOngoing = 'الأعمال الجارية';
  static const String providerRequestsTitle = 'الطلبات';
  static const String noRequests = 'لا توجد طلبات هنا بعد';
  static const String statusPending = 'بانتظار الرد';
  static const String statusAccepted = 'تم القبول';
  static const String statusDeclined = 'اعتذر الحرفي';
  static const String statusCompleted = 'تم الإنجاز';
  static const String statusCancelled = 'أُلغي';
  static const String waitingSync = 'بانتظار الاتصال للإرسال';

  // Request details
  static const String requestDetailsTitle = 'تفاصيل الطلب';
  static const String customerLabel = 'العميل';
  static const String contactPhone = 'رقم التواصل';
  static const String phoneAfterAccept = 'يظهر الرقم بعد قبول الطلب';
  static const String accept = 'قبول الطلب';
  static const String decline = 'اعتذار';
  static const String markCompleted = 'تم إنجاز العمل';
  static const String cancelRequest = 'إلغاء الطلب';
  static const String copied = 'تم نسخ الرقم';

  // Notifications (texts the other party receives)
  static const String notifNewRequest = 'طلب جديد';
  static const String notifAccepted = 'قبل الحرفي طلبك';
  static const String notifDeclined = 'اعتذر الحرفي عن طلبك';
  static const String notifCompleted = 'أنهى الحرفي العمل';
  static const String notifCancelled = 'ألغى العميل الطلب';
  static const String noNotifications = 'لا توجد إشعارات بعد';

  // Availability (Figma provider home)
  static const String availableForRequests = "متاح لاستقبال الطلبات";
  static const String availableOn = "يظهر للعملاء أنك متاح الآن";
  static const String availableOff = "لن تصلك طلبات جديدة حتى تفعّله";
  static const String filterAvailable = "متاح الآن";
  static const String notAvailableNow = "غير متاح حاليًا";
  static const String providerUnavailableNote = "هذا الحرفي غير متاح حاليًا لاستقبال طلبات جديدة.";

  // Account rows (Figma Common 11)
  static const String accountSection = "الحساب";
  static const String editProfile = "تعديل الملف الشخصي";
  static const String savedAddresses = "العناوين المحفوظة";
  static const String favorites = "المفضلة";
  static const String noFavorites = "لم تضف أي حرفي إلى المفضلة بعد";
  static const String noAddresses = "لا توجد عناوين محفوظة بعد";
  static const String addAddress = "إضافة عنوان";
  static const String addressLabel = "اسم العنوان";
  static const String addressLabelHint = "مثال: المنزل، بيت أهلي";
  static const String delete = "حذف";
  static const String useSavedAddress = "اختر من العناوين المحفوظة";

  // Location picker buttons (Figma Location 73–74)
  static const String nextArea = "التالي: المنطقة";
  static const String nextNeighborhood = "التالي: الحي";
  static const String areaNotFound = "لم تجد منطقتك؟ اختر الأقرب، وصِف المكان في الخطوة التالية.";

  // Offers and full request stages (Figma Customer/Provider)
  static const String sendTo = "إرسال الطلب إلى";
  static const String toThisProvider = "هذا الحرفي فقط";
  static const String toSeveral = "عدة حرفيين";
  static const String saveDraft = "حفظ كمسودة";
  static const String draftSavedAt = "حُفظ تلقائيًا على جهازك";
  static const String drafts = "ما ينتظر الإرسال";
  static const String draftsNote = "مسودات محفوظة على جهازك · لم تُرسل بعد";
  static const String view = "عرض";
  static const String describeAndGetOffers = "صف مشكلتك واستلم عروضًا";
  static const String describeAndGetOffersSub = "من حرفيين في منطقتك خلال دقائق";
  static const String requestNow = "اطلب الآن";
  static const String chooseServiceType = "اختر نوع الخدمة";
  static const String sentToSeveral =
      "أرسلناه إلى الحرفيين الذين يغطون منطقتك. سنخبرك فور وصول أول عرض.";
  static const String offerStep1 = "يراجع الحرفيون طلبك";
  static const String offerStep1Sub = "عادةً خلال 30 دقيقة";
  static const String offerStep2 = "تصلك العروض وتقارن بينها";
  static const String offerStep2Sub = "السعر · التقييم · موعد الوصول";
  static const String offerStep3 = "تختار عرضًا ويتأكد الحجز";
  static const String offerStep3Sub = "الدفع نقدًا للحرفي بعد إنجاز العمل";
  static const String viewOffers = "عرض العروض";
  static const String receivedOffers = "العروض المستلمة";
  static const String offersWord = "عروض";
  static const String cheapestFirst = "الأقل سعرًا";
  static const String choose = "اختيار";
  static const String noOffersYet = "لم تصل عروض بعد. سنخبرك فور وصول أول عرض.";
  static const String bookingConfirmed = "تم تأكيد الحجز";
  static const String bookingConfirmedTitle = "تم تأكيد حجزك";
  static const String bookingConfirmedBody =
      "أبلغنا الحرفي. الدفع نقدًا للحرفي بعد إنجاز العمل فقط.";
  static const String agreedPrice = "السعر المتفق";
  static const String nextSteps = "الخطوات التالية";
  static const String stageOnTheWay = "الحرفي في الطريق";
  static const String stageOnTheWaySub = "يظهر آخر تحديث منه في صفحة الطلب";
  static const String stageInProgress = "ينفّذ العمل";
  static const String stageInProgressSub = "يمكنك التواصل معه برقم الهاتف";
  static const String stageDone = "تؤكد الإنجاز وتدفع نقدًا";
  static const String stageDoneSub = "أو تبلّغ عن مشكلة قبل الدفع";
  static const String yourOffer = "عرضك";
  static const String sendOffer = "إرسال عرض";
  static const String updateOffer = "تحديث العرض";
  static const String priceLabel = "السعر (₪)";
  static const String priceHint = "مثال: 120";
  static const String arrivalLabel = "موعد الوصول";
  static const String arrivalHint = "مثال: اليوم خلال ساعتين";
  static const String offerNoteLabel = "ملاحظة (اختياري)";
  static const String offerSentNote = "أُرسل عرضك. ننتظر اختيار العميل.";
  static const String imOnTheWay = "أنا في الطريق";
  static const String startWork = "بدأت العمل";
  static const String finishWork = "أنهيت العمل";
  static const String confirmCompletion = "تأكيد الإنجاز";
  static const String payCashNote = "ادفع للحرفي نقدًا بعد التأكد من إنجاز العمل.";
  static const String statusOpen = "بانتظار العروض";
  static const String statusPendingDirect = "بانتظار عرض الحرفي";
  static const String statusConfirmed = "تم تأكيد الحجز";
  static const String statusOnTheWay = "في الطريق";
  static const String statusInProgress = "قيد التنفيذ";
  static const String statusDone = "بانتظار تأكيدك";
  static const String newOffer = "وصل عرض جديد لطلبك";
  static const String offerChosen = "اختار العميل عرضك · تم تأكيد الحجز";
  static const String notifOnTheWay = "الحرفي في الطريق إليك";
  static const String notifInProgress = "بدأ الحرفي العمل";
  static const String notifDone = "أنهى الحرفي العمل · أكّد الإنجاز";
  static const String notifCompletedByCustomer = "أكّد العميل إنجاز العمل";
  static const String exactAddress = "العنوان التفصيلي";
  static const String addressAfterBooking = "يظهر بعد تأكيد الحجز";
  static const String sentToSeveralShort = "أُرسل لعدة حرفيين";

  // Chat, provider home and schedule (Figma Common chat, Provider home)
  static const String tabMessages = "الرسائل";
  static const String tabSchedule = "الجدول";
  static const String tabHome = "الرئيسية";
  static const String chat = "محادثة";
  static const String requestNo = "طلب #";
  static const String writeMessage = "اكتب رسالة...";
  static const String noChats = "لا توجد محادثات بعد. تبدأ المحادثة بعد تأكيد الحجز.";
  static const String chatEmpty = "ابدأ المحادثة: اتفقا على الموعد وتفاصيل العمل.";
  static const String chatClosedNote = "المحادثة متاحة بعد تأكيد الحجز فقط.";
  static const String todaySummary = "ملخص اليوم";
  static const String ongoingJobs = "أعمال جارية";
  static const String earningsToday = "أرباح اليوم";
  static const String earningsMonth = "أرباح هذا الشهر";
  static const String earningsCashNote = "نقدًا من العملاء بعد الإنجاز";
  static const String todayJobs = "أعمال اليوم";
  static const String noJobsToday = "لا أعمال محجوزة اليوم.";
  static const String scheduleNow = "جارية الآن";
  static const String scheduleBooked = "محجوزة";
  static const String scheduleAwaiting = "بانتظار تأكيد العميل";
  static const String scheduleDone = "منجزة مؤخرًا";
  static const String noSchedule = "لا أعمال محجوزة بعد. تظهر هنا بعد أن يختار العميل عرضك.";
  static const String laborPrice = "الأجرة (₪)";
  static const String materialsPrice = "المواد والرسوم (₪)";
  static const String offerTotal = "سعر العرض · يصلك كاملًا";
  static const String offerTotalNote = "بدون عمولة · يصلك المبلغ كاملًا";
  static const String arrivalIn2h = "خلال ساعتين";
  static const String arrivalToday = "اليوم";
  static const String arrivalTomorrow = "غدًا";
  static const String offerValidity = "صلاحية العرض";
  static const String hours = "ساعة";
  static const String labor = "أجرة";
  static const String materials = "مواد";

  // Approval, reports and admin (Figma Provider approval, Common reports)
  static const String sendForReview = "إرسال للمراجعة";
  static const String reviewNote =
      "تُراجع الإدارة بياناتك قبل اعتمادك. لا استقبال للطلبات قبل الاعتماد.";
  static const String approvalStatus = "حالة الاعتماد";
  static const String underReview = "طلبك قيد المراجعة";
  static const String underReviewSub = "سنخبرك فور اتخاذ القرار. غالبًا خلال 48 ساعة.";
  static const String rejectedTitle = "لم يُعتمد ملفك";
  static const String rejectedSub = "عدّل ملفك حسب السبب وأرسله للمراجعة من جديد.";
  static const String fixAndResend = "تعديل الملف وإعادة الإرسال";
  static const String availableWhileWaiting = "المتاح لك أثناء الانتظار";
  static const String waitBrowse = "تصفّح التطبيق وطلب الخدمات كعميل";
  static const String waitEdit = "تعديل بيانات ملفك";
  static const String waitLocked = "استقبال الطلبات وإرسال العروض";
  static const String reviewStages = "مراحل المراجعة";
  static const String stageReceived = "استلمنا بياناتك";
  static const String stageChecking = "التحقق من البيانات والتخصص";
  static const String stageChecking2 = "جارٍ الآن";
  static const String stageDecision = "القرار";
  static const String stageDecisionSub = "اعتماد، أو رفض مع ذكر السبب";
  static const String browseAsCustomer = "تصفّح التطبيق كعميل أثناء الانتظار";
  static const String rejectReasonLabel = "السبب";
  static const String notifApproved = "تم اعتماد ملفك المهني · يمكنك استقبال الطلبات";
  static const String notifRejected = "لم يُعتمد ملفك المهني · راجع السبب";
  static const String reportTitle = "إبلاغ أو نزاع";
  static const String reportProblem = "إبلاغ عن مشكلة";
  static const String myReports = "بلاغاتي";
  static const String reportRequest = "الطلب";
  static const String reportType = "نوع البلاغ";
  static const String typeDispute = "نزاع على الطلب";
  static const String typeBehavior = "سلوك غير لائق";
  static const String typeFraud = "احتيال";
  static const String typeOther = "أخرى";
  static const String reportReason = "السبب";
  static const String chooseReason = "اختر السبب";
  static const String reportDetails = "التفاصيل";
  static const String reportDetailsHint = "اشرح ما حدث...";
  static const String reportNote =
      "أبلغ قبل الدفع، ولا يُطلب منك الدفع حتى قرار الإدارة. يصلك إشعار بالنتيجة.";
  static const String sendReport = "إرسال البلاغ";
  static const String reportSent = "وصل بلاغك. سنخبرك بالنتيجة.";
  static const String noReports = "لا توجد بلاغات.";
  static const String reportStatesNote = "الحالات: مستلم ← قيد المراجعة ← تم الحل";
  static const String reportReceived = "مستلم";
  static const String reportReviewing = "قيد المراجعة";
  static const String reportResolved = "تم الحل";
  static const String reasonNotDone = "لم يُنجز العمل كما اتُّفق";
  static const String reasonPrice = "خلاف على السعر";
  static const String reasonNoShow = "لم يحضر في الموعد";
  static const String reasonCustomerAbsent = "العميل غير موجود في العنوان";
  static const String reasonDamage = "ضرر أو تلف";
  static const String reasonRude = "كلام أو تصرف مسيء";
  static const String reasonFakeProfile = "ملف أو بيانات مزيفة";
  static const String reasonPaymentOutside = "طلب دفع مسبق أو خارج الاتفاق";
  static const String reasonOther = "سبب آخر";
  static const String changeTime = "تغيير الموعد";
  static const String customerAbsent = "العميل غير موجود";
  static const String cancelBooking = "إلغاء";
  static const String cancelBookingConfirm = "إلغاء الحجز؟ سيصل إشعار للطرف الآخر.";
  static const String newTimeHint = "مثال: غدًا الساعة 10 صباحًا";
  static const String proposeTime = "اقتراح موعد جديد";
  static const String proposeTimeMsg = "أقترح موعدًا جديدًا:";
  static const String notifBookingCancelled = "أُلغي الحجز";
  static const String adminPanel = "لوحة الإدارة";
  static const String adminApprovals = "الاعتماد";
  static const String adminReports = "البلاغات";
  static const String adminRegions = "المناطق";
  static const String approve = "اعتماد";
  static const String reject = "رفض";
  static const String noPendingProviders = "لا طلبات اعتماد جديدة.";
  static const String adminNoteLabel = "ملاحظة للمُبلِّغ (اختياري)";
  static const String markReviewing = "قيد المراجعة";
  static const String markResolved = "تم الحل";
  static const String providersCount = "حرفيين";
  static const String noProvidersArea = "لا حرفيين معتمدين";
  static const String regionsNote = "عدد الحرفيين المعتمدين في كل منطقة، لتعرف أين ينقصون.";
  static const String notifReportUpdate = "تحديث على بلاغك";
  static const String against = "ضد";
  static const String back = "تراجع";

  // Photos and payment (29/11)
  static const String takePhoto = "التقاط صورة";
  static const String fromGallery = "من المعرض";
  static const String photoTooBig = "الصورة كبيرة جدًا. جرّب صورة أخرى.";
  static const String changePhoto = "تغيير الصورة";
  static const String idPhoto = "صورة الهوية (للتحقق)";
  static const String uploadId = "رفع الهوية";
  static const String idPhotoNote = "تراها الإدارة فقط، ولا تظهر للعملاء.";
  static const String viewId = "عرض الهوية";
  static const String noIdPhoto = "لم تُرفع صورة هوية.";
  static const String portfolio = "أعمالي";
  static const String addWorkPhoto = "إضافة صورة";
  static const String noPortfolio = "لا صور أعمال بعد.";
  static const String requestPhotos = "صور المشكلة (اختياري)";
  static const String addPhoto = "صور أو لقطات";
  static const String photos = "الصور";
  static const String photoMessage = "📷 صورة";
  static const String payment = "الدفع";
  static const String paymentMethods = "وسائل الدفع";
  static const String payCash = "نقدًا للحرفي";
  static const String payCashSub = "تدفع المبلغ المتفق عليه يدًا بيد بعد إنجاز العمل";
  static const String payCard = "بطاقة بنكية";
  static const String payWallet = "محفظة إلكترونية";
  static const String amountDue = "المبلغ المستحق";
  static const String paidAndConfirm = "دفعت نقدًا · تأكيد الإنجاز";
  static const String paymentNote =
      "لا تدفع قبل التأكد من إنجاز العمل. إن وجدت مشكلة، أبلغ قبل الدفع.";
  static const String paymentMethodsNote = "الدفع حاليًا نقدًا فقط. الدفع الإلكتروني قريبًا.";

  // Status words for the provider, and the neighborhood at request time
  static const String statusOpenProvider = "مفتوح للعروض";
  static const String statusPendingProvider = "بانتظار عرضك";
  static const String statusDoneProvider = "بانتظار تأكيد العميل";
  static const String noExactAddress = "لم يحدد العميل الحي · اسأله في المحادثة";
  static const String neighborhoodRequired = "أضف الحي ليعرف الحرفي مكانك";

  // Price change after seeing the work
  static const String materialsEstimate = "المواد · تقديري (₪)";
  static const String materialsEstimateNote = "تتغير المواد بعد المعاينة بموافقة العميل فقط.";
  static const String estimated = "تقديري";
  static const String changeMaterialsPrice = "تعديل سعر المواد";
  static const String newMaterialsLabel = "سعر المواد الجديد (₪)";
  static const String changeReasonLabel = "السبب";
  static const String changeReasonHint = "مثال: الأنبوب كله مهترئ ويحتاج تغيير";
  static const String laborFixedNote = "أجرة العمل ثابتة ولا تتغير.";
  static const String newTotal = "السعر الجديد";
  static const String sendProposal = "إرسال للعميل";
  static const String proposalWaiting = "بانتظار موافقة العميل على السعر الجديد";
  static const String proposalTitle = "اقترح الحرفي تعديل السعر";
  static const String acceptProposal = "موافق";
  static const String rejectProposal = "رفض";
  static const String decideProposalFirst = "قرّر بشأن السعر الجديد قبل تأكيد الإنجاز.";
  static const String notifPriceProposal = "اقترح الحرفي تعديل السعر · راجعه";
  static const String notifPriceAccepted = "وافق العميل على السعر الجديد";
  static const String notifPriceRejected = "رفض العميل تعديل السعر · السعر السابق ساري";
  static const String priceBreakdown = "أجرة";

  // Request steps written for the provider
  static const String providerStepChosen = "يختار العميل عرضك";
  static const String providerStepConfirmedSub = "يدفع لك العميل نقدًا بعد إنجاز العمل";
  static const String providerStepOnTheWay = "أنت في الطريق";
  static const String providerStepOnTheWaySub = "اضغط «أنا في الطريق» عند الانطلاق";
  static const String providerStepWorking = "تنفّذ العمل";
  static const String providerStepWorkingSub = "يمكنك مراسلة العميل من هنا";
  static const String providerStepDone = "يؤكد العميل ويدفع";
  static const String providerStepDoneSub = "نقدًا بعد التأكد من إنجاز العمل";

  // Request details (simplified layout): one hint per status, and the short
  // names of the five steps in the progress bar.
  static const String hintOpen = "تصلك عروض من حرفيي منطقتك، وتختار الأنسب.";
  static const String hintPending = "بانتظار رد الحرفي على طلبك.";
  static const String hintConfirmed = "الحجز مؤكد، والدفع نقدًا بعد إنجاز العمل.";
  static const String hintOnTheWay = "الحرفي في طريقه إليك.";
  static const String hintInProgress = "الحرفي ينفّذ العمل الآن.";
  static const String hintDone = "تأكّد من العمل، ثم ادفع وأكّد الإنجاز.";
  static const String hintCompleted = "تم العمل. شكرًا لاستخدامك مهنتي.";
  static const String hintOpenProvider = "أرسل عرضك قبل غيرك.";
  static const String hintPendingProvider = "العميل اختارك مباشرة: أرسل عرضك أو اعتذر.";
  static const String hintConfirmedProvider = "اضغط «أنا في الطريق» عند الانطلاق.";
  static const String hintOnTheWayProvider = "عند الوصول اضغط «بدأت العمل».";
  static const String hintInProgressProvider = "عند الانتهاء اضغط «أنهيت العمل».";
  static const String hintDoneProvider = "بانتظار تأكيد العميل والدفع نقدًا.";
  static const String hintCompletedProvider = "تم العمل واستلمت المبلغ.";
  static const List<String> progressSteps = ["العرض", "الحجز", "الطريق", "العمل", "الإنجاز"];
  static const String moreOptions = "خيارات أخرى";
  static const String phoneAfterBooking = "الرقم يظهر بعد تأكيد الحجز";

  // Receipt confirmation (provider, after the customer pays cash).
  static const String receiptQuestion = "هل استلمت المبلغ المتفق؟";
  static const String receiptYes = "نعم، استلمت";
  static const String receiptLess = "استلمت أقل";
  static const String receiptAmountTitle = "كم استلمت؟";
  static const String receiptAmountHint = "المبلغ بالشيكل";
  static const String receiptDone = "استلمت المبلغ كاملًا";
  static const String receiptShort = "استلمت أقل من المتفق · أُرسل بلاغ للإدارة";
  static const String receiptConfirmedByProvider = "الحرفي أكّد استلام المبلغ";
  static const String receiptReason = "مبلغ أقل من المتفق";
  static const String notifReceiptShort = "الحرفي أبلغ أنه استلم مبلغًا أقل من المتفق";
  static const String hintCompletedReceipt = "أكّد أنك استلمت المبلغ المتفق.";

  static const String arrivalOther = "موعد آخر";
  static const String addNote = "إضافة ملاحظة";
  static const String earningsMonthShort = "أرباح الشهر";
  static const String coveredOf = "مغطاة من";
  static const String noneShort = "لا يوجد";
  static const String oneProvider = "حرفي واحد";
  static const String twoProviders = "حرفيان";
}
