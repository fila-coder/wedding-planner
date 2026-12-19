import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../domain/models/agreement_status.dart';
import '../../domain/models/booking.dart';
import '../../domain/models/booking_status.dart';
import '../providers/booking_provider.dart';
import '../../../../core/utils/image_upload_service.dart';
import '../../../payments/domain/models/payment.dart';
import '../../../payments/domain/models/payment_method.dart';
import '../../../payments/presentation/providers/payment_provider.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

/// Couple's booking list.
class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final async = ref.watch(coupleBookingsProvider);
    final couplePayments =
        ref.watch(couplePaymentsProvider).valueOrNull ?? const [];
    final action = ref.watch(bookingControllerProvider);
    final currency = NumberFormat.currency(
      locale: 'en_ET',
      symbol: 'ETB ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.myBookingsTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/dashboard');
            }
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(coupleBookingsProvider),
          ),
        ],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error:
            (_, __) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(l10n.bookingLoadError),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => ref.invalidate(coupleBookingsProvider),
                    child: Text(l10n.retry),
                  ),
                ],
              ),
            ),
        data: (bookings) {
          if (bookings.isEmpty) {
            return Center(
              child: Text(
                l10n.bookingEmpty,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: bookings.length,
            itemBuilder: (context, i) {
              final b = bookings[i];
              return _BookingCard(
                booking: b,
                l10n: l10n,
                currency: currency,
                showVendorActions: false,
                isLoading: action.isLoading,
                showAgreementActions: true,
                hasPayment: couplePayments.any((p) => p.bookingId == b.id),
                onSetAgreement: (agreement) async {
                  final ok = await ref
                      .read(bookingControllerProvider.notifier)
                      .setAgreementStatus(
                        bookingId: b.id,
                        agreementStatus: agreement,
                      );
                  if (!context.mounted) return;
                  if (!ok) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(l10n.errorGeneric)));
                    return;
                  }
                  // Free bookings (church ceremony) never ask for
                  // payment: Agreed just marks the agreement.
                  if (agreement == AgreementStatus.agreed && !b.isFree) {
                    final payNow = await _showPayNowDialog(context, l10n);
                    if (payNow == true && context.mounted) {
                      // Carry the booking over: Payments opens the
                      // record-payment sheet already filled with
                      // this vendor and booking.
                      context.pushNamed(
                        'payments',
                        extra: {'vendorId': b.vendorId, 'bookingId': b.id},
                      );
                    }
                  }
                },
                onCancel:
                    b.status == BookingStatus.pending
                        ? () => ref
                            .read(bookingControllerProvider.notifier)
                            .cancelBooking(b.id)
                        : null,
              );
            },
          );
        },
      ),
    );
  }
}

/// Vendor inbox for booking requests.
class VendorBookingsScreen extends ConsumerWidget {
  const VendorBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final async = ref.watch(vendorBookingsProvider);
    final vendorPayments =
        ref.watch(vendorPaymentsProvider).valueOrNull ?? const [];
    final action = ref.watch(bookingControllerProvider);
    final currency = NumberFormat.currency(
      locale: 'en_ET',
      symbol: 'ETB ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.vendorBookingsTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(vendorBookingsProvider),
          ),
        ],
      ),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(l10n.bookingLoadError)),
        data: (bookings) {
          if (bookings.isEmpty) {
            return Center(
              child: Text(
                l10n.bookingEmpty,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: bookings.length,
            itemBuilder: (context, i) {
              final b = bookings[i];
              final received = Payment.receivedTotalForBooking(
                vendorPayments,
                b.id,
              );
              final price = b.targetPriceEtb;
              final paymentSummary =
                  price == null
                      ? null
                      : (price - received <= 0
                          ? l10n.bookingPaymentPaidInFull
                          : l10n.bookingPaymentSummary(
                            currency.format(received),
                            currency.format(price),
                            currency.format(price - received),
                          ));
              return _BookingCard(
                booking: b,
                l10n: l10n,
                currency: currency,
                showVendorActions: true,
                isLoading: action.isLoading,
                paymentSummary: paymentSummary,
                onAddPayment:
                    (b.status == BookingStatus.accepted ||
                                b.status == BookingStatus.completed) &&
                            b.agreementStatus != AgreementStatus.notAgreed &&
                            !b.isFree
                        ? () => _showRecordPaymentSheet(
                          context,
                          ref,
                          l10n,
                          b,
                          received,
                        )
                        : null,
                onAccept:
                    b.status == BookingStatus.pending
                        ? () => ref
                            .read(bookingControllerProvider.notifier)
                            .updateStatus(
                              bookingId: b.id,
                              status: BookingStatus.accepted,
                            )
                        : null,
                onReject:
                    b.status == BookingStatus.pending
                        ? () => ref
                            .read(bookingControllerProvider.notifier)
                            .updateStatus(
                              bookingId: b.id,
                              status: BookingStatus.rejected,
                            )
                        : null,
              );
            },
          );
        },
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({
    required this.booking,
    required this.l10n,
    required this.currency,
    required this.showVendorActions,
    required this.isLoading,
    this.showAgreementActions = false,
    this.hasPayment = false,
    this.onSetAgreement,
    this.onCancel,
    this.onAccept,
    this.onReject,
    this.paymentSummary,
    this.onAddPayment,
  });

  final Booking booking;
  final AppLocalizations l10n;
  final NumberFormat currency;
  final bool showVendorActions;
  final bool isLoading;

  /// Couple-side agreed / not-agreed buttons. Never shown to vendors.
  final bool showAgreementActions;

  /// A recorded payment already proves agreement, so the buttons hide.
  final bool hasPayment;
  final void Function(AgreementStatus agreement)? onSetAgreement;
  final VoidCallback? onCancel;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
  final String? paymentSummary;
  final VoidCallback? onAddPayment;

  String _statusLabel(BookingStatus s) {
    switch (s) {
      case BookingStatus.pending:
        return l10n.bookingStatusPending;
      case BookingStatus.accepted:
        return l10n.bookingStatusAccepted;
      case BookingStatus.rejected:
        return l10n.bookingStatusRejected;
      case BookingStatus.cancelled:
        return l10n.bookingStatusCancelled;
      case BookingStatus.completed:
        return l10n.bookingStatusCompleted;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final offer = booking.packageName ?? booking.serviceName ?? '—';
    final dateStr = DateFormat.yMMMd().format(booking.requestedDate);
    final timeStr = booking.requestedTime;
    final showAgreementChip =
        booking.agreementStatus != AgreementStatus.undecided &&
        (booking.status == BookingStatus.accepted ||
            booking.status == BookingStatus.completed);
    final showAgreementRow =
        showAgreementActions &&
        booking.status == BookingStatus.accepted &&
        !hasPayment;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap:
                        () => context.pushNamed(
                          'vendorDetail',
                          pathParameters: {'vendorId': booking.vendorId},
                        ),
                    child: Text(
                      booking.vendorName,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.primary,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
                Chip(
                  label: Text(_statusLabel(booking.status)),
                  visualDensity: VisualDensity.compact,
                ),
                if (showAgreementChip) ...[
                  const SizedBox(width: 6),
                  Chip(
                    label: Text(
                      booking.agreementStatus == AgreementStatus.agreed
                          ? l10n.bookingAgreed
                          : l10n.bookingNotAgreed,
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 4),
            Text(offer),
            Text(
              timeStr == null ? dateStr : '$dateStr · $timeStr',
              style: theme.textTheme.bodySmall,
            ),
            if (booking.coupleName != null &&
                booking.coupleName!.trim().isNotEmpty)
              Text(
                booking.coupleName!.trim(),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            if (booking.isFree)
              Text(
                l10n.serviceFree,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              )
            else if (booking.targetPriceEtb != null)
              Text(
                currency.format(booking.targetPriceEtb),
                style: theme.textTheme.titleSmall,
              ),
            if (paymentSummary != null) Text(paymentSummary!),
            if (booking.notes != null && booking.notes!.isNotEmpty)
              Text('${l10n.bookingNotes}: ${booking.notes}'),
            if (showAgreementRow) ...[
              const SizedBox(height: 8),
              Text(l10n.bookingAgreementHint, style: theme.textTheme.bodySmall),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child:
                        booking.agreementStatus == AgreementStatus.agreed
                            ? FilledButton(
                              onPressed: null,
                              child: Text(l10n.bookingAgreed),
                            )
                            : OutlinedButton(
                              onPressed:
                                  isLoading
                                      ? null
                                      : () => onSetAgreement?.call(
                                        AgreementStatus.agreed,
                                      ),
                              child: Text(l10n.bookingAgreed),
                            ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child:
                        booking.agreementStatus == AgreementStatus.notAgreed
                            ? FilledButton(
                              onPressed: null,
                              child: Text(l10n.bookingNotAgreed),
                            )
                            : OutlinedButton(
                              onPressed:
                                  isLoading
                                      ? null
                                      : () => onSetAgreement?.call(
                                        AgreementStatus.notAgreed,
                                      ),
                              child: Text(l10n.bookingNotAgreed),
                            ),
                  ),
                ],
              ),
            ],
            if (onCancel != null ||
                onAccept != null ||
                onReject != null ||
                onAddPayment != null) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (onAddPayment != null)
                    TextButton(
                      onPressed: isLoading ? null : onAddPayment,
                      child: Text(l10n.paymentAdd),
                    ),
                  if (onCancel != null)
                    TextButton(
                      onPressed: isLoading ? null : onCancel,
                      child: Text(l10n.bookingCancel),
                    ),
                  if (onReject != null)
                    TextButton(
                      onPressed: isLoading ? null : onReject,
                      child: Text(l10n.bookingReject),
                    ),
                  if (onAccept != null)
                    FilledButton(
                      onPressed: isLoading ? null : onAccept,
                      child: Text(l10n.bookingAccept),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// After the couple taps Agreed: pay now (opens Payments) or later
/// (stays on My Bookings with the booking marked agreed).
Future<bool?> _showPayNowDialog(BuildContext context, AppLocalizations l10n) {
  return showDialog<bool>(
    context: context,
    builder:
        (ctx) => AlertDialog(
          title: Text(l10n.bookingPayNowTitle),
          content: Text(l10n.bookingPayNowBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.bookingPayLater),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.bookingPayNow),
            ),
          ],
        ),
  );
}

/// Sheet for a vendor to record money already received from the
/// couple outside the app, against one booking.
Future<void> _showRecordPaymentSheet(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n,
  Booking booking,
  double alreadyReceived,
) async {
  // The service price fills the amount being paid. Agreed price
  // stays empty: type it only when a different price was agreed
  // after the talk.
  final amountCtrl = TextEditingController(
    text:
        booking.targetPriceEtb == null
            ? ''
            : (booking.targetPriceEtb! % 1 == 0
                ? booking.targetPriceEtb!.toInt().toString()
                : booking.targetPriceEtb!.toString()),
  );
  final noteCtrl = TextEditingController();
  final agreedCtrl = TextEditingController();
  final currency = NumberFormat.currency(
    locale: 'en_ET',
    symbol: 'ETB ',
    decimalDigits: 0,
  );

  PaymentMethod method = PaymentMethod.cash;
  XFile? receiptFile;
  bool saving = false;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModal) {
          final price = booking.targetPriceEtb;
          return Padding(
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: 24,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.paymentAdd,
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(booking.vendorName),
                  if (price != null)
                    Text(
                      '${l10n.paymentBaseAmount}: ${currency.format(price)} · '
                      '${l10n.bookingPaymentSummary(currency.format(alreadyReceived), currency.format(price), currency.format(price - alreadyReceived))}',
                    ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final file = await _pickReceiptPhoto();
                      if (file != null) setModal(() => receiptFile = file);
                    },
                    icon: const Icon(Icons.receipt_long),
                    label: Text(
                      receiptFile == null
                          ? l10n.paymentReceiptOptional
                          : receiptFile!.name,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${l10n.paymentDate}: '
                    '${DateFormat.yMMMd().format(DateTime.now())}',
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: amountCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    decoration: InputDecoration(
                      labelText: l10n.paymentBaseAmount,
                      suffixText: 'ETB',
                    ),
                    onChanged: (_) => setModal(() {}),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: agreedCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    decoration: InputDecoration(
                      labelText: l10n.bookingAgreedPrice,
                      suffixText: 'ETB',
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<PaymentMethod>(
                    value: method,
                    decoration: InputDecoration(labelText: l10n.paymentMethod),
                    items:
                        PaymentMethod.values
                            .map(
                              (m) => DropdownMenuItem(
                                value: m,
                                child: Text(_paymentMethodLabel(l10n, m)),
                              ),
                            )
                            .toList(),
                    onChanged: (v) {
                      if (v != null) setModal(() => method = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteCtrl,
                    decoration: InputDecoration(labelText: l10n.paymentNote),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed:
                        saving
                            ? null
                            : () async {
                              final value = double.tryParse(
                                amountCtrl.text.trim().replaceAll(',', ''),
                              );
                              if (value == null || value <= 0) return;
                              setModal(() {
                                saving = true;
                              });
                              String? receiptUrl;
                              if (receiptFile != null) {
                                receiptUrl = await _uploadReceiptPhoto(
                                  receiptFile!,
                                  ctx,
                                  l10n,
                                );
                              }
                              final agreed = double.tryParse(
                                agreedCtrl.text.trim().replaceAll(',', ''),
                              );
                              final agreedPriceEtb =
                                  agreed == null ||
                                          agreed <= 0 ||
                                          agreed == booking.targetPriceEtb
                                      ? null
                                      : agreed;
                              final ok = await ref
                                  .read(paymentControllerProvider.notifier)
                                  .recordReceivedPayment(
                                    booking: booking,
                                    baseAmountEtb: value,
                                    method: method,
                                    agreedPriceEtb: agreedPriceEtb,
                                    note:
                                        noteCtrl.text.trim().isEmpty
                                            ? null
                                            : noteCtrl.text.trim(),
                                    receiptImageUrl: receiptUrl,
                                  );
                              if (ctx.mounted) Navigator.pop(ctx);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      ok
                                          ? l10n.paymentCreated
                                          : l10n.errorGeneric,
                                    ),
                                  ),
                                );
                              }
                            },
                    child: Text(l10n.paymentSave),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

String _paymentMethodLabel(AppLocalizations l10n, PaymentMethod m) {
  switch (m) {
    case PaymentMethod.cash:
      return l10n.paymentMethodCash;
    case PaymentMethod.bankTransfer:
      return l10n.paymentMethodBank;
    case PaymentMethod.telebirr:
      return l10n.paymentMethodTelebirr;
    case PaymentMethod.other:
      return l10n.paymentMethodOther;
  }
}

Future<XFile?> _pickReceiptPhoto() {
  return ImageUploadService().pickSingleImage();
}

Future<String?> _uploadReceiptPhoto(
  XFile file,
  BuildContext context,
  AppLocalizations l10n,
) async {
  try {
    return await ImageUploadService().uploadXFile(
      file: file,
      folder: 'payments/receipts',
    );
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.imageUploadFailed)));
    }
    return null;
  }
}
