import 'package:flutter_test/flutter_test.dart';
import 'package:mehnati/features/requests/domain/service_request.dart';

void main() {
  test('reads a request saved in Firestore, with safe defaults', () {
    final r = ServiceRequest.fromFirestore('r1', {
      'customerId': 'c1',
      'providerId': 'p1',
      'description': 'تسريب مياه تحت المغسلة',
      'preferredTime': 'today',
      'status': 'onTheWay',
    });
    expect(r.preferredTime, PreferredTime.today);
    expect(r.status, RequestStatus.onTheWay);
    expect(r.isActive, isTrue);
    // A just-created request has no server time yet.
    expect(r.createdAt, isNull);
  });

  test('unknown values fall back instead of crashing', () {
    final r = ServiceRequest.fromFirestore('r2', {'status': 'something-new'});
    expect(r.status, RequestStatus.pending);
    expect(r.preferredTime, PreferredTime.asap);
  });

  test('a broadcast request starts open, a direct one pending', () {
    ServiceRequest make(RequestMode mode) => ServiceRequest(
      id: '',
      mode: mode,
      customerId: 'c',
      customerName: '',
      providerId: '',
      providerName: '',
      specializationId: 'plumbing',
      description: 'تسريب مياه',
      governorateId: 'gaza',
      areaId: 'rimal',
      preferredTime: PreferredTime.asap,
      status: RequestStatus.pending,
    );
    expect(make(RequestMode.broadcast).toNewDocument()['status'], 'open');
    expect(make(RequestMode.direct).toNewDocument()['status'], 'pending');
  });

  test('contact details are shared only once booked', () {
    bool booked(RequestStatus s) => ServiceRequest.fromFirestore('x', {'status': s.name}).isBooked;
    expect(booked(RequestStatus.open), isFalse);
    expect(booked(RequestStatus.pending), isFalse);
    expect(booked(RequestStatus.confirmed), isTrue);
    expect(booked(RequestStatus.completed), isTrue);
    expect(booked(RequestStatus.cancelled), isFalse);
  });

  test('declined and completed requests are not active', () {
    for (final status in [
      RequestStatus.declined,
      RequestStatus.completed,
      RequestStatus.cancelled,
    ]) {
      final r = ServiceRequest.fromFirestore('x', {'status': status.name});
      expect(r.isActive, isFalse);
    }
  });

  test('an offer expires after its validity hours', () {
    Offer made(Duration ago, int hours) => Offer(
      providerId: 'p',
      providerName: '',
      price: 120,
      arrival: 'اليوم',
      validHours: hours,
      createdAt: DateTime.now().subtract(ago),
    );
    expect(made(const Duration(hours: 2), 24).isExpired, isFalse);
    expect(made(const Duration(hours: 25), 24).isExpired, isTrue);
    expect(made(const Duration(hours: 25), 48).isExpired, isFalse);
  });

  test('short request number uses the last 4 characters', () {
    final r = ServiceRequest.fromFirestore('abcdef12x9', const {});
    expect(r.shortId, '12X9');
  });

  test('a price change is possible only while the booked work is going on', () {
    ServiceRequest at(String status, {bool split = true, bool pending = false}) =>
        ServiceRequest.fromFirestore('r', {
          'status': status,
          'price': 120,
          if (split) 'laborPrice': 80,
          if (split) 'materialsPrice': 40,
          if (pending) 'proposedPrice': 150,
        });
    expect(at('confirmed').canProposePrice, isTrue);
    expect(at('inProgress').canProposePrice, isTrue);
    expect(at('done').canProposePrice, isFalse); // work finished
    expect(at('open').canProposePrice, isFalse); // not booked yet
    expect(at('confirmed', split: false).canProposePrice, isFalse); // old booking
    expect(at('confirmed', pending: true).canProposePrice, isFalse); // one at a time
    expect(at('confirmed', pending: true).hasPriceProposal, isTrue);
  });

  test('receipt: pending after completion until the provider confirms', () {
    ServiceRequest req(Map<String, dynamic> d) => ServiceRequest.fromFirestore('x', d);
    expect(req({'status': 'completed', 'price': 120}).receiptPending, isTrue);
    expect(req({'status': 'done', 'price': 120}).receiptPending, isFalse);
    final r = req({'status': 'completed', 'price': 120, 'receivedAmount': 100});
    expect(r.receiptPending, isFalse);
    expect(r.receivedAmount, 100);
  });
}
