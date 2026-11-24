import 'package:flutter_test/flutter_test.dart';
import 'package:mehnati/features/requests/domain/service_request.dart';

void main() {
  test('reads a request saved in Firestore, with safe defaults', () {
    final r = ServiceRequest.fromFirestore('r1', {
      'customerId': 'c1',
      'providerId': 'p1',
      'description': 'تسريب مياه تحت المغسلة',
      'preferredTime': 'today',
      'status': 'accepted',
    });
    expect(r.preferredTime, PreferredTime.today);
    expect(r.status, RequestStatus.accepted);
    expect(r.isActive, isTrue);
    // A just-created request has no server time yet.
    expect(r.createdAt, isNull);
  });

  test('unknown values fall back instead of crashing', () {
    final r = ServiceRequest.fromFirestore('r2', {'status': 'something-new'});
    expect(r.status, RequestStatus.pending);
    expect(r.preferredTime, PreferredTime.asap);
  });

  test('declined and completed requests are not active', () {
    for (final status in [RequestStatus.declined, RequestStatus.completed, RequestStatus.cancelled]) {
      final r = ServiceRequest.fromFirestore('x', {'status': status.name});
      expect(r.isActive, isFalse);
    }
  });
}
