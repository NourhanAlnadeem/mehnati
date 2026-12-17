// Renders every main screen of Mehnati with demo data, as 1080×2340 PNG
// images for the UI file (Figma). No phone or sign-in needed.
//
// Run:  flutter test test_screens --update-goldens
// The images land in test_screens/out/.
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mehnati/app/services.dart';
import 'package:mehnati/core/theme/app_text_styles.dart';
import 'package:mehnati/core/theme/app_theme.dart';
import 'package:mehnati/features/account/presentation/account_screen.dart';
import 'package:mehnati/features/admin/presentation/admin_screen.dart';
import 'package:mehnati/features/auth/presentation/choose_role_screen.dart';
import 'package:mehnati/features/auth/presentation/otp_screen.dart';
import 'package:mehnati/features/auth/presentation/phone_screen.dart';
import 'package:mehnati/features/auth/presentation/splash_screen.dart';
import 'package:mehnati/features/chat/presentation/chat_screen.dart';
import 'package:mehnati/features/home/presentation/home_shell.dart';
import 'package:mehnati/features/notifications/presentation/notifications_screen.dart';
import 'package:mehnati/features/onboarding/presentation/onboarding_screen.dart';
import 'package:mehnati/features/payment/presentation/payment_screens.dart';
import 'package:mehnati/features/profile/domain/user_profile.dart';
import 'package:mehnati/features/provider_home/presentation/approval_status_view.dart';
import 'package:mehnati/features/providers/domain/provider_profile.dart';
import 'package:mehnati/features/providers/presentation/provider_details_screen.dart';
import 'package:mehnati/features/requests/domain/service_request.dart';
import 'package:mehnati/features/requests/presentation/offers_screen.dart';
import 'package:mehnati/features/requests/presentation/request_details_screen.dart';
import 'package:mehnati/features/requests/presentation/request_form_screen.dart';
import 'package:mehnati/features/reviews/presentation/rate_screen.dart';
import 'package:mehnati/features/location/presentation/location_picker_screen.dart';

const _iconFont = 'C:/src/flutter/bin/cache/artifacts/material_fonts/materialicons-regular.otf';

late FakeFirebaseFirestore db;

final customer = UserProfile(
  uid: 'c1',
  phone: '+970590000001',
  name: 'أحمد الحلو',
  role: UserRole.customer,
  governorateId: 'gaza',
  areaId: 'rimal',
  neighborhood: 'الرمال الشمالي',
  termsVersion: '1',
);
final providerUser = UserProfile(
  uid: 'p1',
  phone: '+970590000002',
  name: 'محمد الأسطل',
  role: UserRole.provider,
  governorateId: 'gaza',
  areaId: 'rimal',
  termsVersion: '1',
);

final adminUser = UserProfile(uid: 'a1', phone: '+970590000009', name: 'إدارة مهنتي', role: UserRole.customer, governorateId: 'gaza', areaId: 'rimal', termsVersion: '1');

Timestamp ago(Duration d) => Timestamp.fromDate(DateTime.now().subtract(d));

Future<void> seed() async {
  db = FakeFirebaseFirestore();
  AppServices.useFirestore(db);

  final providers = {
    'p1': {'name': 'محمد الأسطل', 'specializationId': 'plumbing', 'ratingAverage': 4.8, 'ratingCount': 12,
      'coverageAreaIds': ['rimal', 'tal_al_hawa', 'sheikh_radwan', 'nasr', 'sabra', 'shati_camp'],
      'bio': 'تمديدات مياه وصيانة تسريبات، خبرة 7 سنوات.', 'yearsExperience': 7},
    'p2': {'name': 'خالد أبو عمرة', 'specializationId': 'plumbing', 'ratingAverage': 4.6, 'ratingCount': 8,
      'coverageAreaIds': ['rimal', 'zeitoun']},
    'p3': {'name': 'يوسف الشمالي', 'specializationId': 'plumbing', 'ratingAverage': 4.4, 'ratingCount': 5,
      'coverageAreaIds': ['tal_al_hawa']},
    'p4': {'name': 'سامي حلس', 'specializationId': 'electrical', 'ratingAverage': 4.7, 'ratingCount': 9,
      'coverageAreaIds': ['rimal', 'daraj']},
  };
  for (final e in providers.entries) {
    await db.collection('providers').doc(e.key).set({
      ...e.value,
      'governorateId': 'gaza',
      'areaId': 'rimal',
      'isAvailable': true,
      'verificationStatus': 'approved',
    });
  }
  await db.collection('providers').doc('p9').set({
    'name': 'رامي النجار', 'specializationId': 'carpentry', 'governorateId': 'gaza', 'areaId': 'daraj',
    'coverageAreaIds': ['daraj'], 'verificationStatus': 'pending', 'yearsExperience': 4,
  });
  await db.collection('users').doc('c1').set({'name': customer.name, 'phone': customer.phone, 'role': 'customer'});

  Map<String, dynamic> req(String status, {String provider = 'p1', String mode = 'direct', int? price, int? labor, int? materials, String desc = 'تسريب مياه من الأنبوب تحت مغسلة المطبخ'}) => {
    'mode': mode, 'customerId': 'c1', 'customerName': customer.name,
    'providerId': provider, 'providerName': provider.isEmpty ? '' : providers[provider]!['name'],
    'specializationId': 'plumbing', 'description': desc, 'governorateId': 'gaza', 'areaId': 'rimal',
    'preferredTime': 'asap', 'status': status,
    'price': ?price, 'laborPrice': ?labor, 'materialsPrice': ?materials,
    'createdAt': ago(const Duration(hours: 3)), 'updatedAt': ago(const Duration(minutes: 20)),
  };
  // r1: on the way (customer and provider views).
  await db.collection('requests').doc('r1').set(req('onTheWay', price: 120, labor: 80, materials: 40));
  await db.collection('requests').doc('r1').collection('contact').doc('p1').set({'phone': '+970590000002'});
  await db.collection('requests').doc('r1').collection('contact').doc('c1').set({'phone': '+970590000001', 'neighborhood': 'الرمال الشمالي', 'landmark': 'قرب دوار الكويت'});
  // r2: broadcast, waiting for offers (three offers).
  await db.collection('requests').doc('r2').set(req('open', provider: '', mode: 'broadcast', desc: 'الحنفية بتنقّط وفي مي تحت المغسلة'));
  final offers = [['p1', 120, 80, 40, 'اليوم'], ['p2', 150, 100, 50, 'غدًا'], ['p3', 180, 120, 60, 'غدًا']];
  for (final o in offers) {
    final p = providers[o[0]]!;
    await db.collection('requests').doc('r2').collection('offers').doc(o[0] as String).set({
      'providerName': p['name'], 'price': o[1], 'laborPrice': o[2], 'materialsPrice': o[3], 'arrival': o[4],
      'validHours': 24, 'ratingAverage': p['ratingAverage'], 'ratingCount': p['ratingCount'], 'createdAt': ago(const Duration(minutes: 30)),
    });
  }
  // r3: work done, with a materials price proposal.
  await db.collection('requests').doc('r3').set({
    ...req('done', price: 120, labor: 80, materials: 40),
    'proposedMaterials': 70, 'proposedPrice': 150, 'proposedReason': 'الأنبوب كله بدّه تغيير',
  });
  // r4: completed and paid: the provider confirms the cash.
  await db.collection('requests').doc('r4').set(req('completed', price: 120, labor: 80, materials: 40));
  // r5: a new open request in the provider's area (offer form).
  await db.collection('requests').doc('r5').set({...req('open', provider: '', mode: 'broadcast', desc: 'خزان المي بيسرّب من الأسفل'), 'customerName': 'نور محمد'});

  // Chat on r1.
  final msgs = [['c1', 'متى بتقدر تيجي؟', 40], ['p1', 'اليوم بعد العصر إن شاء الله', 35], ['c1', 'تمام، بستنّاك', 30], ['p1', 'أنا بالطريق، عشر دقايق', 5]];
  for (final m in msgs) {
    await db.collection('requests').doc('r1').collection('messages').add({'senderId': m[0], 'text': m[1], 'createdAt': ago(Duration(minutes: m[2] as int))});
  }
  await db.collection('requests').doc('r1').update({'lastMessage': 'أنا بالطريق، عشر دقايق', 'lastMessageAt': ago(const Duration(minutes: 5)), 'lastSenderId': 'p1'});

  // Notifications.
  final notes = [['الحرفي في الطريق إليك', 'سباكة', 'r1', 20, false], ['وصل عرض جديد لطلبك', 'محمد الأسطل: 120 ₪', 'r2', 120, false], ['تم تأكيد الحجز', 'سباكة', 'r1', 180, true], ['اقترح الحرفي سعرًا جديدًا للمواد', 'المجموع: 150 ₪', 'r3', 60 * 26, true]];
  for (final n in notes) {
    await db.collection('notifications').doc('c1').collection('items').add({'fromUid': 'p1', 'title': n[0], 'body': n[1], 'requestId': n[2], 'read': n[4], 'createdAt': ago(Duration(minutes: n[3] as int))});
  }
  // Reviews of p1.
  for (final r in [['نور محمد', 5, 'إتقان العمل والتزام بالموعد'], ['أبو سامي', 5, 'شغل نظيف وسعر واضح']]) {
    await db.collection('reviews').add({'providerId': 'p1', 'customerId': 'x', 'customerName': r[0], 'stars': r[1], 'comment': r[2], 'createdAt': ago(const Duration(days: 3))});
  }
  // Reports for the admin.
  await db.collection('reports').add({'reporterId': 'p1', 'reporterName': 'محمد الأسطل', 'requestId': 'r4', 'requestTitle': 'سباكة', 'againstUid': 'c1', 'type': 'dispute', 'reason': 'مبلغ أقل من المتفق', 'details': 'المتفق: 120 ₪ · المستلم: 100 ₪', 'status': 'received', 'createdAt': ago(const Duration(hours: 2))});
}

Widget app(Widget home) => MaterialApp(
  debugShowCheckedModeBanner: false,
  // ₪ and ★ are not in Cairo: on a phone the system fills them in; here a
  // symbol font does.
  theme: AppTheme.light.copyWith(
    textTheme: AppTheme.light.textTheme.apply(fontFamilyFallback: const ['Sym', 'Ar']),
    elevatedButtonTheme: ElevatedButtonThemeData(style: AppTheme.light.elevatedButtonTheme.style!.copyWith(textStyle: WidgetStatePropertyAll(AppTextStyles.button.copyWith(fontFamilyFallback: const ['Sym', 'Ar'])))),
    outlinedButtonTheme: OutlinedButtonThemeData(style: AppTheme.light.outlinedButtonTheme.style!.copyWith(textStyle: WidgetStatePropertyAll(AppTextStyles.button.copyWith(fontFamilyFallback: const ['Sym', 'Ar'])))),
  ),
  locale: const Locale('ar'),
  supportedLocales: const [Locale('ar')],
  localizationsDelegates: const [
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: home,
);

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> shot(WidgetTester tester, String name, Widget screen, {Future<void> Function()? then}) async {
  await tester.pumpWidget(app(screen));
  await settle(tester);
  if (then != null) {
    await then();
    await settle(tester);
  }
  await expectLater(find.byType(MaterialApp), matchesGoldenFile('out/$name.png'));
}

Future<ProviderProfile> loadProvider(String uid) async {
  final d = await db.collection('providers').doc(uid).get();
  return ProviderProfile.fromFirestore(uid, d.data()!);
}

Future<ServiceRequest> loadRequest(String id) async {
  final d = await db.collection('requests').doc(id).get();
  return ServiceRequest.fromFirestore(id, d.data()!);
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final cairo = FontLoader('Cairo')..addFont(rootBundle.load('assets/fonts/Cairo-VF.ttf'));
    await cairo.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(Future.value(ByteData.sublistView(File(_iconFont).readAsBytesSync())));
    await icons.load();
    final sym = FontLoader('Sym')
      ..addFont(Future.value(ByteData.sublistView(File('C:/Windows/Fonts/seguisym.ttf').readAsBytesSync())));
    await sym.load();
    final ar = FontLoader('Ar')
      ..addFont(Future.value(ByteData.sublistView(File('C:/Windows/Fonts/arial.ttf').readAsBytesSync())));
    await ar.load();
  });

  setUp(() async {
    await seed();
  });

  void phoneSize(WidgetTester tester) {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  testWidgets('01 start', (tester) async {
    phoneSize(tester);
    await shot(tester, '01-splash', const SplashScreen());
    await shot(tester, '02-onboarding-1', OnboardingScreen(onDone: () {}));
    await shot(tester, '03-onboarding-3', OnboardingScreen(onDone: () {}), then: () async {
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.text('التالي'));
        await tester.pumpAndSettle();
      }
    });
    await shot(tester, '04-phone', PhoneScreen(authService: AppServices.auth));
    await shot(tester, '05-otp', OtpScreen(authService: AppServices.auth, phoneE164: '+970590000001', verificationId: 'x'));
    await shot(tester, '06-choose-role', ChooseRoleScreen(onContinue: (_) {}));
    await shot(tester, '07-location', const LocationPickerScreen());
  });

  testWidgets('02 customer', (tester) async {
    phoneSize(tester);
    final p1 = await tester.runAsync(() => loadProvider('p1'));
    final providers = await tester.runAsync(() async => [for (final id in ['p1', 'p2', 'p3', 'p4']) await loadProvider(id)]);
    await shot(tester, '10-explore', HomeShell(profile: customer, providers: AppServices.providers, profiles: AppServices.profiles, authService: AppServices.auth));
    await shot(tester, '11-provider-profile', ProviderDetailsScreen(provider: p1!, customer: customer));
    await shot(tester, '12-request-form', RequestFormScreen(customer: customer, provider: p1, requests: AppServices.requests, notifications: AppServices.notifications));
    // For the film: sent to several craftsmen, with the problem written.
    await shot(tester, '12b-request-filled', RequestFormScreen(customer: customer, provider: p1, requests: AppServices.requests, notifications: AppServices.notifications), then: () async {
      await tester.tap(find.text('عدة حرفيين'));
      await tester.pump();
      await tester.enterText(find.byType(TextField).first, 'تسريب مياه تحت مغسلة المطبخ، والأرض كلها مي');
      FocusManager.instance.primaryFocus?.unfocus();
    });
    final r2 = await tester.runAsync(() => loadRequest('r2'));
    await shot(tester, '13-offers', OffersScreen(request: r2!, viewer: customer, requests: AppServices.requests, notifications: AppServices.notifications));
    await shot(tester, '14-details-waiting', RequestDetailsScreen(requestId: 'r2', viewer: customer, requests: AppServices.requests, notifications: AppServices.notifications));
    await shot(tester, '15-details-on-the-way', RequestDetailsScreen(requestId: 'r1', viewer: customer, requests: AppServices.requests, notifications: AppServices.notifications));
    await shot(tester, '16-details-price-change', RequestDetailsScreen(requestId: 'r3', viewer: customer, requests: AppServices.requests, notifications: AppServices.notifications));
    await shot(tester, '17-payment', PaymentScreen(providerName: 'محمد الأسطل', amount: 120, onPaid: () {}));
    final r4 = await tester.runAsync(() => loadRequest('r4'));
    await shot(tester, '18-rate', RateScreen(request: r4!, customer: customer));
    final r1 = await tester.runAsync(() => loadRequest('r1'));
    await shot(tester, '19-chat', ChatScreen(request: r1!, myUid: 'c1'));
    await shot(tester, '20-notifications', NotificationsScreen(viewer: customer, notifications: AppServices.notifications, requests: AppServices.requests));
    await shot(tester, '21-account', AccountScreen(profile: customer, profiles: AppServices.profiles, authService: AppServices.auth));
    expect(providers, hasLength(4));
  });

  testWidgets('03 provider', (tester) async {
    phoneSize(tester);
    final p1 = await tester.runAsync(() => loadProvider('p1'));
    final p9 = await tester.runAsync(() => loadProvider('p9'));
    await shot(tester, '30-provider-home', HomeShell(profile: providerUser, provider: p1, providers: AppServices.providers, profiles: AppServices.profiles, authService: AppServices.auth));
    await shot(tester, '31-offer-form', RequestDetailsScreen(requestId: 'r5', viewer: providerUser, requests: AppServices.requests, notifications: AppServices.notifications));
    // For the film: the offer filled in.
    await shot(tester, '31b-offer-filled', RequestDetailsScreen(requestId: 'r5', viewer: providerUser, requests: AppServices.requests, notifications: AppServices.notifications), then: () async {
      await tester.enterText(find.byType(TextField).at(0), '80');
      await tester.enterText(find.byType(TextField).at(1), '40');
      await tester.tap(find.textContaining('غد'));
      FocusManager.instance.primaryFocus?.unfocus();
    });
    await shot(tester, '32-job-on-the-way', RequestDetailsScreen(requestId: 'r1', viewer: providerUser, requests: AppServices.requests, notifications: AppServices.notifications));
    await shot(tester, '33-receipt', RequestDetailsScreen(requestId: 'r4', viewer: providerUser, requests: AppServices.requests, notifications: AppServices.notifications));
    await shot(tester, '34-approval', ApprovalStatusView(viewer: providerUser, provider: p9!));
    await shot(tester, '35-provider-profile', ProviderDetailsScreen(provider: p1!));
  });

  testWidgets('04 admin', (tester) async {
    phoneSize(tester);
    await shot(tester, '40-admin-approvals', AdminScreen(admin: adminUser));
    await shot(tester, '41-admin-reports', AdminScreen(admin: adminUser), then: () async {
      await tester.tap(find.text('البلاغات'));
      await tester.pumpAndSettle();
    });
    await shot(tester, '42-admin-regions', AdminScreen(admin: adminUser), then: () async {
      await tester.tap(find.text('المناطق'));
      await tester.pumpAndSettle();
    });
  });
}
