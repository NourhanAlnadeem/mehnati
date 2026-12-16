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
import '../../../core/widgets/photo_widgets.dart';
import '../../chat/presentation/chat_screen.dart';
import '../../location/data/gaza_locations.dart';
import '../../notifications/data/notification_repository.dart';
import '../../payment/presentation/payment_screens.dart';
import '../../photos/data/photo_repository.dart';
import '../../profile/domain/user_profile.dart';
import '../../providers/data/specializations.dart';
import '../../reports/data/report_repository.dart';
import '../../reports/presentation/report_screens.dart';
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

  /// What this status means for the reader, in one sentence.
  String get _hint => _isCustomer
      ? switch (request.status) {
          RequestStatus.open => AppStrings.hintOpen,
          RequestStatus.pending => AppStrings.hintPending,
          RequestStatus.confirmed => AppStrings.hintConfirmed,
          RequestStatus.onTheWay => AppStrings.hintOnTheWay,
          RequestStatus.inProgress => AppStrings.hintInProgress,
          RequestStatus.done => AppStrings.hintDone,
          RequestStatus.completed => AppStrings.hintCompleted,
          _ => '',
        }
      : switch (request.status) {
          RequestStatus.open => AppStrings.hintOpenProvider,
          RequestStatus.pending => AppStrings.hintPendingProvider,
          RequestStatus.confirmed => AppStrings.hintConfirmedProvider,
          RequestStatus.onTheWay => AppStrings.hintOnTheWayProvider,
          RequestStatus.inProgress => AppStrings.hintInProgressProvider,
          RequestStatus.done => AppStrings.hintDoneProvider,
          RequestStatus.completed =>
            request.receiptPending
                ? AppStrings.hintCompletedReceipt
                : AppStrings.hintCompletedProvider,
          _ => '',
        };

  @override
  Widget build(BuildContext context) {
    final r = request;
    final specialization = Specializations.byId(r.specializationId)?.name ?? '';
    final governorate = GazaLocations.governorateById(r.governorateId)?.name ?? '';
    final area = GazaLocations.areaById(r.governorateId, r.areaId)?.name ?? '';
    final finished = r.status == RequestStatus.declined || r.status == RequestStatus.cancelled;
    final primary = _primaryActions(context);
    final more = _moreActions(context);

    // Order of the screen: where the request stands → what to do now →
    // who is on the other side → the essentials → the problem → other options.
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenPadding),
      children: [
        _StatusCard(
          status: r.status,
          forProvider: !_isCustomer,
          specialization: specialization,
          hint: _hint,
          step: finished ? null : _timelineStep,
        ),
        if (r.hasPriceProposal) ...[
          const SizedBox(height: AppSpacing.md),
          _PriceProposalCard(request: r, isCustomer: _isCustomer, onAnswer: _answerProposal),
        ],
        if (primary.isNotEmpty) ...[const SizedBox(height: AppSpacing.lg), ...primary],
        const SizedBox(height: AppSpacing.lg),
        _PartyCard(
          request: r,
          isCustomer: _isCustomer,
          requests: requests,
          onChat: r.isBooked && (_isCustomer || _isChosenProvider)
              ? () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ChatScreen(request: r, myUid: viewer.uid),
                  ),
                )
              : null,
        ),
        const SizedBox(height: AppSpacing.md),
        _Card(
          children: [
            _Line(Icons.place_outlined, '$area، $governorate'),
            _Line(Icons.schedule, preferredTimeLabel(r)),
            if (r.price != null)
              _Line(
                Icons.payments_outlined,
                r.laborPrice == null
                    ? '${r.price} ₪'
                    : '${r.price} ₪  ·  ${AppStrings.labor} ${r.laborPrice} + ${AppStrings.materials} ${r.materialsPrice ?? 0}',
                strong: true,
              ),
            if (r.receivedAmount != null)
              _Line(
                r.receivedAmount! >= (r.price ?? 0)
                    ? Icons.verified_outlined
                    : Icons.report_outlined,
                r.receivedAmount! >= (r.price ?? 0)
                    ? (_isCustomer ? AppStrings.receiptConfirmedByProvider : AppStrings.receiptDone)
                    : AppStrings.receiptShort,
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _Card(
          children: [
            Text(AppStrings.problemLabel, style: AppTextStyles.caption),
            const SizedBox(height: AppSpacing.xs),
            Text(r.description, style: AppTextStyles.body),
            StreamBuilder<List<StoredPhoto>>(
              stream: AppServices.photos.watchRequestPhotos(r.id),
              builder: (context, snap) {
                final photos = snap.data ?? const <StoredPhoto>[];
                if (photos.isEmpty) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [for (final p in photos) PhotoThumb(bytes: p.bytes, size: 72)],
                  ),
                );
              },
            ),
          ],
        ),
        if (more.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          Text(AppStrings.moreOptions, style: AppTextStyles.caption),
          const SizedBox(height: AppSpacing.xs),
          Wrap(spacing: AppSpacing.xs, runSpacing: AppSpacing.xs, children: more),
        ],
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }

  /// The one or two things to do now (the rules enforce the same).
  List<Widget> _primaryActions(BuildContext context) {
    final r = request;

    // ----- Provider -----
    if (!_isCustomer) {
      if (r.isWaitingForOffers) {
        return [
          _OfferForm(request: r, viewer: viewer, requests: requests, notifications: notifications),
        ];
      }
      if (!_isChosenProvider) return const [];
      if (r.receiptPending) {
        return [
          _ReceiptCard(
            request: r,
            viewer: viewer,
            requests: requests,
            notifications: notifications,
          ),
        ];
      }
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
        _ => const <Widget>[],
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
      ];
    }
    if (r.status == RequestStatus.done && r.hasPriceProposal) {
      return [
        Text(
          AppStrings.decideProposalFirst,
          style: AppTextStyles.secondary,
          textAlign: TextAlign.center,
        ),
      ];
    }
    if (r.status == RequestStatus.done) {
      return [
        AppButton(
          label: AppStrings.confirmCompletion,
          // Payment first (cash), then the request is completed.
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => PaymentScreen(
                providerName: r.providerName,
                amount: r.price,
                onPaid: () => _move(RequestStatus.completed, AppStrings.notifCompletedByCustomer),
              ),
            ),
          ),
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

  /// Less frequent options, as small buttons at the end of the screen.
  List<Widget> _moreActions(BuildContext context) {
    final r = request;
    Widget chip(IconData icon, String label, VoidCallback onTap, {bool danger = false}) {
      final color = danger ? AppColors.error : AppColors.primary;
      return TextButton.icon(
        onPressed: onTap,
        style: TextButton.styleFrom(minimumSize: const Size(0, 44)),
        icon: Icon(icon, size: 20, color: color),
        label: Text(
          label,
          style: AppTextStyles.body.copyWith(color: color, fontWeight: FontWeight.w700),
        ),
      );
    }

    Widget report({String? reason}) => chip(
      Icons.flag_outlined,
      reason == null ? AppStrings.reportProblem : AppStrings.customerAbsent,
      () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ReportFormScreen(
            request: r,
            viewer: viewer,
            initialType: ReportType.dispute,
            initialReason: reason,
          ),
        ),
      ),
      danger: reason == null,
    );

    // ----- Provider -----
    if (!_isCustomer) {
      if (r.isWaitingForOffers) {
        return [
          if (r.status == RequestStatus.pending && _isChosenProvider)
            chip(
              Icons.close,
              AppStrings.decline,
              () => _move(RequestStatus.declined, AppStrings.notifDeclined),
              danger: true,
            ),
        ];
      }
      final working =
          r.status == RequestStatus.confirmed ||
          r.status == RequestStatus.onTheWay ||
          r.status == RequestStatus.inProgress;
      if (!_isChosenProvider || !working) return const [];
      return [
        if (r.canProposePrice)
          chip(Icons.edit_outlined, AppStrings.changeMaterialsPrice, () => _proposePrice(context)),
        chip(Icons.schedule, AppStrings.changeTime, () => _proposeTime(context)),
        report(reason: AppStrings.reasonCustomerAbsent),
        if (r.status != RequestStatus.inProgress)
          chip(Icons.close, AppStrings.cancelBooking, () => _confirmCancel(context), danger: true),
        report(),
      ];
    }

    // ----- Customer -----
    if (r.isWaitingForOffers) {
      return [
        chip(
          Icons.close,
          AppStrings.cancelRequest,
          () => _move(RequestStatus.cancelled, AppStrings.notifCancelled),
          danger: true,
        ),
      ];
    }
    return switch (r.status) {
      RequestStatus.confirmed => [
        chip(Icons.schedule, AppStrings.changeTime, () => _proposeTime(context)),
        chip(Icons.close, AppStrings.cancelBooking, () => _confirmCancel(context), danger: true),
        report(),
      ],
      RequestStatus.onTheWay => [
        chip(Icons.schedule, AppStrings.changeTime, () => _proposeTime(context)),
        report(),
      ],
      RequestStatus.inProgress || RequestStatus.done || RequestStatus.completed => [report()],
      _ => const <Widget>[],
    };
  }
}

extension on _Body {
  /// Cancelling a booking cannot be undone, so we always ask first.
  Future<void> _confirmCancel(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: const Text(AppStrings.cancelBookingConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(AppStrings.back),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(AppStrings.cancelBooking, style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (ok == true) _move(RequestStatus.cancelled, AppStrings.notifBookingCancelled);
  }

  /// Provider: new materials amount + reason; the customer must agree.
  Future<void> _proposePrice(BuildContext context) async {
    final r = request;
    final result = await showDialog<(int, String)>(
      context: context,
      builder: (context) => _ProposePriceDialog(laborPrice: r.laborPrice!),
    );
    if (result == null) return;
    requests.proposePrice(r, result.$1, result.$2);
    notifications.send(
      toUid: r.customerId,
      fromUid: viewer.uid,
      title: AppStrings.notifPriceProposal,
      body: '${AppStrings.newTotal}: ${r.laborPrice! + result.$1} ₪',
      requestId: r.id,
    );
  }

  /// Customer: accept or reject the proposed price, and tell the provider.
  void _answerProposal(bool accept) {
    final r = request;
    if (accept) {
      requests.acceptPrice(r);
    } else {
      requests.rejectPrice(r);
    }
    notifications.send(
      toUid: r.providerId,
      fromUid: viewer.uid,
      title: accept ? AppStrings.notifPriceAccepted : AppStrings.notifPriceRejected,
      body: '${r.proposedPrice} ₪',
      requestId: r.id,
    );
  }

  /// «تغيير الموعد»: the new time goes to the other party as a chat message.
  Future<void> _proposeTime(BuildContext context) async {
    final controller = TextEditingController();
    final time = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.proposeTime),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: AppStrings.newTimeHint),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(AppStrings.back),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text(AppStrings.sendRequest),
          ),
        ],
      ),
    );
    controller.dispose();
    if (time == null || time.isEmpty) return;
    AppServices.chat.send(request.id, viewer.uid, '${AppStrings.proposeTimeMsg} $time');
    if (context.mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ChatScreen(request: request, myUid: viewer.uid),
        ),
      );
    }
  }
}

/// Top of the screen: the current stage, one sentence, and a 5-step bar.
class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.status,
    required this.forProvider,
    required this.specialization,
    required this.hint,
    required this.step,
  });

  final RequestStatus status;
  final bool forProvider;
  final String specialization;
  final String hint;

  /// 0–5, or null for a cancelled or declined request (no bar).
  final int? step;

  @override
  Widget build(BuildContext context) {
    final s = statusStyle(status, forProvider: forProvider);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(color: s.bg, borderRadius: BorderRadius.circular(AppRadius.lg)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(specialization, style: AppTextStyles.caption.copyWith(color: s.fg)),
          Text(s.label, style: AppTextStyles.headline.copyWith(color: s.fg)),
          if (hint.isNotEmpty)
            Text(hint, style: AppTextStyles.secondary.copyWith(color: AppColors.textPrimary)),
          if (step != null) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                for (var i = 0; i < 5; i++) ...[
                  if (i > 0) const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 6,
                          decoration: BoxDecoration(
                            color: i < step! || (i == step && step == 5)
                                ? AppColors.primary
                                : i == step
                                ? AppColors.primary.withValues(alpha: 0.45)
                                : AppColors.surface,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          AppStrings.progressSteps[i],
                          style: AppTextStyles.caption.copyWith(
                            fontWeight: i == step ? FontWeight.w700 : FontWeight.w400,
                            color: i <= step! ? AppColors.textPrimary : AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// The other party: name, phone (only after the booking), chat.
///
/// Two locks on the phone: the server rules refuse it before the booking,
/// AND the screen does not even ask for it before the booking (Firestore's
/// local cache may still hold data written by another account).
class _PartyCard extends StatelessWidget {
  const _PartyCard({
    required this.request,
    required this.isCustomer,
    required this.requests,
    required this.onChat,
  });

  final ServiceRequest request;
  final bool isCustomer;
  final RequestRepository requests;
  final VoidCallback? onChat;

  @override
  Widget build(BuildContext context) {
    final r = request;
    final otherUid = isCustomer ? r.providerId : r.customerId;
    final name = isCustomer
        ? (r.providerName.isEmpty ? AppStrings.sentToSeveralShort : r.providerName)
        : r.customerName;
    return StreamBuilder<ContactInfo?>(
      stream: r.isBooked && otherUid.isNotEmpty
          ? requests.watchContact(r.id, otherUid)
          : Stream<ContactInfo?>.value(null),
      builder: (context, snap) {
        final c = snap.data;
        final address = c == null
            ? ''
            : [c.neighborhood, c.landmark].where((s) => (s ?? '').isNotEmpty).join(' · ');
        return _Card(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.surfaceMuted,
                  child: Text(
                    name.characters.first,
                    style: AppTextStyles.title.copyWith(color: AppColors.primary),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isCustomer ? AppStrings.providerLabel : AppStrings.customerLabel,
                        style: AppTextStyles.caption,
                      ),
                      Text(name, style: AppTextStyles.title),
                    ],
                  ),
                ),
                if (onChat != null)
                  IconButton.filledTonal(
                    onPressed: onChat,
                    tooltip: AppStrings.chat,
                    icon: const Icon(Icons.chat_bubble_outline),
                  ),
              ],
            ),
            const Divider(height: AppSpacing.xl),
            if (c == null)
              _Line(Icons.lock_outline, AppStrings.phoneAfterBooking)
            else ...[
              InkWell(
                onTap: () {
                  Clipboard.setData(ClipboardData(text: c.phone));
                  ScaffoldMessenger.of(context)
                      .showSnackBar(const SnackBar(content: Text(AppStrings.copied)));
                },
                child: Row(
                  children: [
                    const Icon(Icons.phone_outlined, size: 20, color: AppColors.primary),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      PhoneNumber.format(c.phone),
                      style: AppTextStyles.title.copyWith(color: AppColors.primary),
                      textDirection: TextDirection.ltr,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    const Icon(Icons.copy, size: 16, color: AppColors.primary),
                  ],
                ),
              ),
              if (!isCustomer) ...[
                const SizedBox(height: AppSpacing.sm),
                _Line(Icons.home_outlined, address.isEmpty ? AppStrings.noExactAddress : address),
              ],
            ],
          ],
        );
      },
    );
  }
}

/// Provider, after the customer paid: «هل استلمت المبلغ المتفق؟».
/// Less than agreed records the amount and sends a report to the admin,
/// with the agreed price (written at booking) as the reference.
class _ReceiptCard extends StatelessWidget {
  const _ReceiptCard({
    required this.request,
    required this.viewer,
    required this.requests,
    required this.notifications,
  });

  final ServiceRequest request;
  final UserProfile viewer;
  final RequestRepository requests;
  final NotificationRepository notifications;

  Future<void> _less(BuildContext context) async {
    final r = request;
    final controller = TextEditingController();
    final amount = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(AppStrings.receiptAmountTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(
            hintText: AppStrings.receiptAmountHint,
            suffixText: '₪',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text(AppStrings.back),
          ),
          TextButton(
            onPressed: () {
              final v = int.tryParse(controller.text.trim());
              if (v != null && v < (r.price ?? 0)) Navigator.of(context).pop(v);
            },
            child: const Text(AppStrings.receiptLess),
          ),
        ],
      ),
    );
    controller.dispose();
    if (amount == null) return;
    requests.confirmReceipt(r.id, amount);
    AppServices.reports.send(
      Report(
        id: '',
        reporterId: viewer.uid,
        reporterName: viewer.name,
        requestId: r.id,
        requestTitle: Specializations.byId(r.specializationId)?.name ?? '',
        againstUid: r.customerId,
        type: ReportType.dispute,
        reason: AppStrings.receiptReason,
        details: 'المتفق: ${r.price} ₪ · المستلم: $amount ₪',
      ),
    );
    notifications.send(
      toUid: r.customerId,
      fromUid: viewer.uid,
      title: AppStrings.notifReceiptShort,
      body: '$amount / ${r.price} ₪',
      requestId: r.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = request;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.primary, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(AppStrings.receiptQuestion, style: AppTextStyles.title),
          Text(
            '${r.price ?? 0} ₪',
            style: AppTextStyles.display.copyWith(color: AppColors.primary),
          ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: '${AppStrings.receiptYes} ${r.price ?? 0} ₪',
            onPressed: () => requests.confirmReceipt(r.id, r.price ?? 0),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: AppStrings.receiptLess,
            variant: AppButtonVariant.secondary,
            onPressed: () => _less(context),
          ),
        ],
      ),
    );
  }
}

/// A white rounded card.
class _Card extends StatelessWidget {
  const _Card({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(AppSpacing.cardPadding),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      border: Border.all(color: AppColors.divider),
    ),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
  );
}

/// One line of the summary: an icon and a short text.
class _Line extends StatelessWidget {
  const _Line(this.icon, this.text, {this.strong = false});

  final IconData icon;
  final String text;
  final bool strong;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    child: Row(
      children: [
        Icon(icon, size: 20, color: AppColors.textMuted),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(text, style: strong ? AppTextStyles.title : AppTextStyles.body)),
      ],
    ),
  );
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
  static const _arrivalChoices = [
    AppStrings.arrivalIn2h,
    AppStrings.arrivalToday,
    AppStrings.arrivalTomorrow,
  ];
  bool _customArrival = false;
  bool _showNote = false;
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
          _customArrival = !_arrivalChoices.contains(offer.arrival);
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
            // Labor and materials side by side; the total right under them.
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextField(
                    label: AppStrings.laborPrice,
                    controller: _labor,
                    hint: AppStrings.priceHint,
                    errorText: _priceError,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: AppTextField(
                    label: AppStrings.materialsEstimate,
                    controller: _materials,
                    hint: '0',
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(AppStrings.materialsEstimateNote, style: AppTextStyles.caption),
            const SizedBox(height: AppSpacing.md),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.cardPadding,
                vertical: AppSpacing.md,
              ),
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      AppStrings.offerTotal,
                      style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Text(
                    '$_total ₪',
                    style: AppTextStyles.headline.copyWith(color: AppColors.primary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              AppStrings.arrivalLabel,
              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.sm),
            // Quick choices; «موعد آخر» opens a short text field.
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                for (final a in _arrivalChoices)
                  ChoiceChip(
                    label: Text(a),
                    selected: !_customArrival && _arrival.text == a,
                    shape: const StadiumBorder(),
                    onSelected: (_) => setState(() {
                      _customArrival = false;
                      _arrival.text = a;
                    }),
                  ),
                ChoiceChip(
                  label: const Text(AppStrings.arrivalOther),
                  selected: _customArrival,
                  shape: const StadiumBorder(),
                  onSelected: (_) => setState(() {
                    _customArrival = true;
                    if (_arrivalChoices.contains(_arrival.text)) _arrival.clear();
                  }),
                ),
              ],
            ),
            if (_customArrival) ...[
              const SizedBox(height: AppSpacing.sm),
              AppTextField(
                label: AppStrings.arrivalLabel,
                controller: _arrival,
                hint: AppStrings.arrivalHint,
              ),
            ],
            if (_arrivalError != null)
              Text(_arrivalError!, style: AppTextStyles.caption.copyWith(color: AppColors.error)),
            const SizedBox(height: AppSpacing.lg),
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
            // The note is optional: a small link until the provider wants it.
            if (_showNote || _note.text.isNotEmpty)
              AppTextField(label: AppStrings.offerNoteLabel, controller: _note, maxLines: 2)
            else
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => setState(() => _showNote = true),
                  icon: const Icon(Icons.add, size: 20),
                  label: const Text(AppStrings.addNote),
                ),
              ),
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

/// The price change waiting for the customer's answer.
class _PriceProposalCard extends StatelessWidget {
  const _PriceProposalCard({
    required this.request,
    required this.isCustomer,
    required this.onAnswer,
  });

  final ServiceRequest request;
  final bool isCustomer;
  final ValueChanged<bool> onAnswer;

  @override
  Widget build(BuildContext context) {
    final r = request;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.cardPadding),
      decoration: BoxDecoration(
        color: AppColors.warningLight,
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isCustomer ? AppStrings.proposalTitle : AppStrings.proposalWaiting,
            style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w700),
          ),
          Text(
            '${r.price} ₪ → ${r.proposedPrice} ₪',
            style: AppTextStyles.headline.copyWith(color: AppColors.warning),
            textDirection: TextDirection.ltr,
          ),
          Text(
            '${AppStrings.labor} ${r.laborPrice} + ${AppStrings.materials} ${r.proposedMaterials}',
            style: AppTextStyles.caption,
          ),
          if ((r.proposedReason ?? '').isNotEmpty)
            Text('${AppStrings.changeReasonLabel}: ${r.proposedReason}', style: AppTextStyles.body),
          Text(AppStrings.laborFixedNote, style: AppTextStyles.caption),
          if (isCustomer) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () => onAnswer(true),
                    style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                    child: const Text(AppStrings.acceptProposal),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => onAnswer(false),
                    style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
                    child: const Text(AppStrings.rejectProposal),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Provider dialog: the new materials amount and why; shows the new total.
class _ProposePriceDialog extends StatefulWidget {
  const _ProposePriceDialog({required this.laborPrice});

  final int laborPrice;

  @override
  State<_ProposePriceDialog> createState() => _ProposePriceDialogState();
}

class _ProposePriceDialogState extends State<_ProposePriceDialog> {
  final _materials = TextEditingController();
  final _reason = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _materials.dispose();
    _reason.dispose();
    super.dispose();
  }

  int? get _value => int.tryParse(_materials.text.trim());

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(AppStrings.changeMaterialsPrice),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _materials,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(labelText: AppStrings.newMaterialsLabel),
              onChanged: (_) => setState(() {}),
            ),
            TextField(
              controller: _reason,
              maxLength: 200,
              decoration: const InputDecoration(
                labelText: AppStrings.changeReasonLabel,
                hintText: AppStrings.changeReasonHint,
              ),
            ),
            Text(
              '${AppStrings.newTotal}: ${widget.laborPrice + (_value ?? 0)} ₪',
              style: AppTextStyles.title,
            ),
            Text(AppStrings.laborFixedNote, style: AppTextStyles.caption),
            if (_error != null)
              Text(_error!, style: AppTextStyles.caption.copyWith(color: AppColors.error)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(AppStrings.back),
        ),
        TextButton(
          onPressed: () {
            final value = _value;
            final reason = _reason.text.trim();
            if (value == null || value > 100000 || reason.length < 2) {
              setState(() => _error = AppStrings.requiredField);
              return;
            }
            Navigator.of(context).pop((value, reason));
          },
          child: const Text(AppStrings.sendProposal),
        ),
      ],
    );
  }
}
