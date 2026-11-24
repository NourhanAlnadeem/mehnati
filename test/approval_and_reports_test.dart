import 'package:flutter_test/flutter_test.dart';
import 'package:mehnati/features/providers/domain/provider_profile.dart';
import 'package:mehnati/features/reports/data/report_repository.dart';

void main() {
  test('a provider without a review status is not approved', () {
    // Old profiles (before the admin review existed) must be reviewed too.
    final p = ProviderProfile.fromFirestore('p1', const {'name': 'أحمد'});
    expect(p.verificationStatus, VerificationStatus.pending);
    expect(p.isApproved, isFalse);
  });

  test('approved and rejected profiles are read correctly', () {
    final ok = ProviderProfile.fromFirestore('p', const {'verificationStatus': 'approved'});
    final no = ProviderProfile.fromFirestore('p', const {
      'verificationStatus': 'rejected',
      'rejectReason': 'التخصص غير واضح',
    });
    expect(ok.isApproved, isTrue);
    expect(no.verificationStatus, VerificationStatus.rejected);
    expect(no.rejectReason, 'التخصص غير واضح');
  });

  test('every report type has at least one reason', () {
    for (final t in ReportType.values) {
      expect(t.reasons, isNotEmpty, reason: t.name);
    }
  });

  test('unknown report values fall back safely', () {
    final r = Report.fromFirestore('r', const {'type': 'new-type', 'status': 'x'});
    expect(r.type, ReportType.other);
    expect(r.status, ReportStatus.received);
  });
}
