import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../app/services.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/utils/phone_number.dart';
import '../../../core/widgets/app_button.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../chat/presentation/chat_screen.dart';
import '../../location/data/gaza_locations.dart';
import '../../notifications/data/notification_repository.dart';
import '../../profile/domain/user_profile.dart';
import '../../providers/data/specializations.dart';
import '../../reviews/presentation/rate_screen.dart';
import '../data/request_repository.dart';
import '../domain/service_request.dart';
import 'offers_screen.dart';
import 'request_widgets.dart';

/// One request, for the customer or a provider (the same screen, with
/// different buttons depending on who is looking and on the status).
class RequestDetailsScreen extends StatelessWidget {
  const RequestDetailsScreen({
    super.key,
    required this.requestId,
    required this.viewer,
    required this.requests,
    required this.notifications,
  });

  final String requestId;
  final UserProfile viewer;
  final RequestRepository requests;
  final NotificationRepository notifications;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(AppStrings.requestDetailsTitle)),
      body: StreamBuilder<ServiceRequest?>(
        stream: requests.watch(requestId),
        builder: (context, snapshot) {
          final r = snapshot.data;
          if (r == null) {
            // An error here usually means: a broadcast request that another
            // provider got, so it is no longer visible to this provider.
            if (snapshot.hasError) {
              return Center(child: Text(AppStrings.loadError, style: AppTextStyles.secondary));
            }
            return const Center(child: CircularProgressIndicator());
          }
          return _Body(
            request: r,
            viewer: viewer,
            requests: requests,
            notifications: notifications,
          );
        },
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.request,
    required this.viewer,
    required this.requests,
    required this.notifications,
  });

  final ServiceRequest request;
  final UserProfile viewer;
  final RequestRepository requests;
  final NotificationRepository notifications;

  bool get _isCustomer => viewer.uid == request.customerId;

  /// The chosen provider (direct requests have one from the start).
  bool get _isChosenProvider => viewer.uid == request.providerId;

  /// Changes the status and tells the other party.
  void _move(RequestStatus to, String title) {
    requests.setStatus(request.id, to);
    final toUid = _isCustomer ? request.providerId : request.customerId;
    if (toUid.isEmpty) return; // broadcast cancelled before any choice
    notifications.send(
      toUid: toUid,
      fromUid: viewer.uid,
      title: title,
      body: Specializations.byId(request.specializationId)?.name ?? '',
      requestId: request.id,
    );
  }

  /// Timeline position: choose an offer → confirmed → on the way →
  /// in progress → done and confirmed.
  int get _timelineStep => switch (request.status) {
    RequestStatus.open || RequestStatus.pending => 0,
    RequestStatus.confirmed => 1,
    RequestStatus.onTheWay => 2,
    RequestStatus.inProgress => 3,
    RequestStatus.done => 4,
    RequestStatus.completed => 5,
    _ => 0,
  };

  @override
  Widget build(BuildContext context) {
    final r = request;
    final specialization = Specializations.byId(r.specializationId)?.name ?? '';
    final governorate = GazaLocations.governorateById(r.governorateId)?.name ?? '';
    final area = GazaLocations.areaById(r.governorateId, r.areaId)?.name ?? '';
    final finished = r.status == RequestStatus.declined || r.status == RequestStatus.cancelled;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      children: [
        Row(
          children: [
            Expanded(child: Text(specialization, style: AppTextStyles.headline)),
            StatusPill(r.status),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (_isCustomer)
          _Info(
            AppStrings.providerLabel,
            r.providerName.isEmpty ? AppStrings.sentToSeveralShort : r.providerName,
          )
        else
          _Info(AppStrings.customerLabel, r.customerName),
        _Info(AppStrings.problemLabel, r.description),
        _Info(AppStrings.requestLocationLabel, '$area، $governorate'),
        _Info(AppStrings.preferredTimeLabel, preferredTimeLabel(r)),
        if (r.price != null) _Info(AppStrings.agreedPrice, '${r.price} ₪'),

        _ContactSection(request: r, isCustomer: _isCustomer, requests: requests),

        // Chat with the other party, once booked (Figma «محادثة»).
        if (r.isBooked && (_isCustomer || _isChosenProvider)) ...[
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: AppStrings.chat,
            variant: AppButtonVariant.secondary,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ChatScreen(request: r, myUid: viewer.uid),
              ),
            ),
          ),
        ],

        if (!finished) ...[
          const SizedBox(height: AppSpacing.xl),
          StepsTimeline(
            current: _timelineStep,
            steps: const [
              (AppStrings.offerStep3, AppStrings.offerStep2Sub),
              (AppStrings.bookingConfirmed, AppStrings.offerStep3Sub),
              (AppStrings.stageOnTheWay, AppStrings.stageOnTheWaySub),
              (AppStrings.stageInProgress, AppStrings.stageInProgressSub),
              (AppStrings.stageDone, AppStrings.stageDoneSub),
            ],
          ),
        ],

        const SizedBox(height: AppSpacing.lg),
        ..._actions(context),
      ],
    );
  }

  /// Buttons allowed for this viewer and status (the rules enforce the same).
  List<Widget> _actions(BuildContext context) {
    final r = request;

    // ----- Provider -----
    if (!_isCustomer) {
      if (r.isWaitingForOffers) {
        return [
          _OfferForm(request: r, viewer: viewer, requests: requests, notifications: notifications),
          if (r.status == RequestStatus.pending && _isChosenProvider) ...[
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              label: AppStrings.decline,
              variant: AppButtonVariant.danger,
              onPressed: () => _move(RequestStatus.declined, AppStrings.notifDeclined),
            ),
          ],
        ];
      }
      if (!_isChosenProvider) return const [];
      return switch (r.status) {
        RequestStatus.confirmed => [
          AppButton(
            label: AppStrings.imOnTheWay,
            onPressed: () => _move(RequestStatus.onTheWay, AppStrings.notifOnTheWay),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: AppStrings.startWork,
            variant: AppButtonVariant.secondary,
            onPressed: () => _move(RequestStatus.inProgress, AppStrings.notifInProgress),
          ),
        ],
        RequestStatus.onTheWay => [
          AppButton(
            label: AppStrings.startWork,
            onPressed: () => _move(RequestStatus.inProgress, AppStrings.notifInProgress),
          ),
        ],
        RequestStatus.inProgress => [
          AppButton(
            label: AppStrings.finishWork,
            onPressed: () => _move(RequestStatus.done, AppStrings.notifDone),
          ),
        ],
        _ => const [],
      };
    }

    // ----- Customer -----
    if (r.isWaitingForOffers) {
      return [
        StreamBuilder<List<Offer>>(
          stream: requests.watchOffers(r.id),
          builder: (context, snap) {
            final count = (snap.data ?? const <Offer>[]).where((o) => !o.isExpired).length;
            return AppButton(
              label: count == 0 ? AppStrings.viewOffers : '${AppStrings.viewOffers} ($count)',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => OffersScreen(
                    request: r,
                    viewer: viewer,
                    requests: requests,
                    notifications: notifications,
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: AppStrings.cancelRequest,
          variant: AppButtonVariant.danger,
          onPressed: () => _move(RequestStatus.cancelled, AppStrings.notifCancelled),
        ),
      ];
    }
    if (r.status == RequestStatus.done) {
      return [
        Text(AppStrings.payCashNote, style: AppTextStyles.secondary, textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: AppStrings.confirmCompletion,
          onPressed: () => _move(RequestStatus.completed, AppStrings.notifCompletedByCustomer),
        ),
      ];
    }
    if (r.status == RequestStatus.completed) {
      // Rate once: the button disappears after the review exists.
      return [
        StreamBuilder<bool>(
          stream: AppServices.reviews.watchExists(r.id),
          builder: (context, snap) {
            if (snap.data != false) return const SizedBox.shrink();
            return AppButton(
              label: 'قيّم الحرفي',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => RateScreen(request: r, customer: viewer),
                ),
              ),
            );
          },
        ),
      ];
    }
    return const [];
  }
}

/// Phone (and, for the provider, the exact address) of the other party.
///
/// Two locks: the server rules refuse it before the booking, AND the
/// screen does not even ask for it before the booking. The second lock
/// matters when two accounts use the same phone: Firestore's local cache
/// may still hold data written by the other account.
class _ContactSection extends StatelessWidget {
  const _ContactSection({required this.request, required this.isCustomer, required this.requests});

  final ServiceRequest request;
  final bool isCustomer;
  final RequestRepository requests;

  @override
  Widget build(BuildContext context) {
    final r = request;
    final otherUid = isCustomer ? r.providerId : r.customerId;
    return StreamBuilder<ContactInfo?>(
      stream: r.isBooked && otherUid.isNotEmpty
          ? requests.watchContact(r.id, otherUid)
          : Stream<ContactInfo?>.value(null),
      builder: (context, snap) {
        final c = snap.data;
        final address = c == null
            ? ''
            : [c.neighborhood, c.landmark].where((s) => (s ?? '').isNotEmpty).join(' · ');
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isCustomer)
              _Info(
                AppStrings.exactAddress,
                c == null ? AppStrings.addressAfterBooking : (address.isEmpty ? '—' : address),
              ),
            Text(AppStrings.contactPhone, style: AppTextStyles.caption),
            if (c == null)
              Text(AppStrings.addressAfterBooking, style: AppTextStyles.secondary)
            else
              InkWell(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: c.phone));
                  ScaffoldMessenger.of(context)
                      .showSnackBar(const SnackBar(content: Text(AppStrings.copied)));
                },
                child: Row(
                  children: [
                    Text(
                      PhoneNumber.format(c.phone),
                      style: AppTextStyles.title.copyWith(color: AppColors.primary),
                      textDirection: TextDirection.ltr,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    const Icon(Icons.copy, size: 18, color: AppColors.primary),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Provider: send or update an offer (Figma «إرسال عرض»): labor + materials
/// = the price the customer sees, arrival time, validity, note.
class _OfferForm extends StatefulWidget {
  const _OfferForm({
    required this.request,
    required this.viewer,
    required this.requests,
    required this.notifications,
  });

  final ServiceRequest request;
  final UserProfile viewer;
  final RequestRepository requests;
  final NotificationRepository notifications;

  @override
  State<_OfferForm> createState() => _OfferFormState();
}

class _OfferFormState extends State<_OfferForm> {
  final _labor = TextEditingController();
  final _materials = TextEditingController();
  final _arrival = TextEditingController();
  final _note = TextEditingController();
  late final Stream<Offer?> _mine = widget.requests.watchMyOffer(
    widget.request.id,
    widget.viewer.uid,
  );
  int _validHours = 24;
  bool _filled = false;
  bool _editing = false;
  bool _sending = false;
  String? _priceError;
  String? _arrivalError;

  int get _laborValue => int.tryParse(_labor.text.trim()) ?? 0;
  int get _materialsValue => int.tryParse(_materials.text.trim()) ?? 0;
  int get _total => _laborValue + _materialsValue;

  @override
  void dispose() {
    _labor.dispose();
    _materials.dispose();
    _arrival.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _send(bool isUpdate) async {
    final arrival = _arrival.text.trim();
    final total = _total;
    setState(() {
      _priceError = (_laborValue < 1 || total > 100000) ? AppStrings.priceHint : null;
      // The rules accept up to 60 characters (keep the screen in step).
      _arrivalError = (arrival.isEmpty || arrival.length > 60) ? AppStrings.arrivalHint : null;
    });
    if (_priceError != null || _arrivalError != null) return;

    setState(() => _sending = true);
    // The offer shows the provider's current rating to the customer.
    final me = await AppServices.providers.watchProvider(widget.viewer.uid).first;
    final r = widget.request;
    widget.requests.sendOffer(
      r.id,
      Offer(
        providerId: widget.viewer.uid,
        providerName: me?.name ?? widget.viewer.name,
        price: total,
        laborPrice: _laborValue,
        materialsPrice: _materialsValue,
        arrival: arrival,
        validHours: _validHours,
        note: _note.text.trim(),
        ratingAverage: me?.ratingAverage ?? 0,
        ratingCount: me?.ratingCount ?? 0,
      ),
      providerPhone: widget.viewer.phone,
    );
    if (!isUpdate) {
      widget.notifications.send(
        toUid: r.customerId,
        fromUid: widget.viewer.uid,
        title: AppStrings.newOffer,
        body: '${me?.name ?? widget.viewer.name}: $total ₪',
        requestId: r.id,
      );
    }
    if (mounted) {
      setState(() {
        _sending = false;
        _editing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Offer?>(
      stream: _mine,
      builder: (context, snap) {
        final offer = snap.data;
        if (offer != null && !_filled) {
          _filled = true;
          _labor.text = '${offer.laborPrice ?? offer.price}';
          _materials.text = '${offer.materialsPrice ?? 0}';
          _arrival.text = offer.arrival;
          _note.text = offer.note ?? '';
          _validHours = offer.validHours;
        }

        // Already sent: show it, with "update".
        if (offer != null && !_editing) {
          return Container(
            padding: const EdgeInsets.all(AppSpacing.cardPadding),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(AppRadius.lg),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppStrings.yourOffer, style: AppTextStyles.caption),
                Text(
                  '${offer.price} ₪ · ${offer.arrival}',
                  style: AppTextStyles.title.copyWith(color: AppColors.primary),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(AppStrings.offerSentNote, style: AppTextStyles.secondary),
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: AppStrings.updateOffer,
                  variant: AppButtonVariant.secondary,
                  onPressed: () => setState(() => _editing = true),
                ),
              ],
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.yourOffer,
              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(
              label: AppStrings.laborPrice,
              controller: _labor,
              hint: AppStrings.priceHint,
              errorText: _priceError,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: AppStrings.materialsPrice,
              controller: _materials,
              hint: '0',
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.md),
            // Figma: the total the customer will see.
            Container(
              padding: const EdgeInsets.all(AppSpacing.cardPadding),
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.offerTotal,
                          style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
                        ),
                        Text(AppStrings.offerTotalNote, style: AppTextStyles.caption),
                      ],
                    ),
                  ),
                  Text('$_total ₪', style: AppTextStyles.title),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: AppStrings.arrivalLabel,
              controller: _arrival,
              hint: AppStrings.arrivalHint,
              errorText: _arrivalError,
            ),
            const SizedBox(height: AppSpacing.sm),
            // Quick choices fill the field (Figma chips); free text still works.
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final a in const [
                  AppStrings.arrivalIn2h,
                  AppStrings.arrivalToday,
                  AppStrings.arrivalTomorrow,
                ])
                  ChoiceChip(
                    label: Text(a),
                    selected: _arrival.text == a,
                    shape: const StadiumBorder(),
                    onSelected: (_) => setState(() => _arrival.text = a),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              AppStrings.offerValidity,
              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                for (final h in const [24, 48, 72])
                  ChoiceChip(
                    label: Text('$h ${AppStrings.hours}'),
                    selected: _validHours == h,
                    shape: const StadiumBorder(),
                    onSelected: (_) => setState(() => _validHours = h),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(label: AppStrings.offerNoteLabel, controller: _note, maxLines: 2),
            const SizedBox(height: AppSpacing.md),
            AppButton(
              label: offer == null ? AppStrings.sendOffer : AppStrings.updateOffer,
              isLoading: _sending,
              onPressed: () => _send(offer != null),
            ),
          ],
        );
      },
    );
  }
}

class _Info extends StatelessWidget {
  const _Info(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.caption),
        Text(value, style: AppTextStyles.body),
      ],
    ),
  );
}
