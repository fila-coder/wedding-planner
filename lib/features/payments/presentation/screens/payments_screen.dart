import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/domain/models/user_role.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../bookings/domain/models/agreement_status.dart';
import '../../../bookings/domain/models/booking.dart';
import '../../../bookings/presentation/providers/booking_provider.dart';
import '../../../../core/utils/image_upload_service.dart';
import '../../../vendors/domain/models/vendor.dart';
import '../../../vendors/domain/repositories/vendor_repository.dart';
import '../../../vendors/presentation/providers/vendor_provider.dart';
import '../../../wedding/presentation/providers/wedding_provider.dart';
import '../../domain/models/payment.dart';
import '../../domain/models/payment_method.dart';
import '../../domain/models/payment_status.dart';
import '../providers/payment_provider.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

class PaymentsScreen extends ConsumerStatefulWidget {
  const PaymentsScreen({
    super.key,
    this.prefillVendorId,
    this.prefillBookingId,
  });

  /// Set when arriving from the Agreed popup's Pay now button: the
  /// record-payment sheet opens by itself, already filled with this
  /// vendor and booking, so the couple only checks and saves.
  final String? prefillVendorId;
  final String? prefillBookingId;

  @override
  ConsumerState<PaymentsScreen> createState() => _PaymentsScreenState();
}

class _PaymentsScreenState extends ConsumerState<PaymentsScreen> {
  bool _prefillOpened = false;

  @override
  void initState() {
    super.initState();
    if (widget.prefillVendorId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _prefillOpened) return;
        _prefillOpened = true;
        _showCreatePaymentSheet(
          context,
          ref,
          AppLocalizations.of(context),
          prefillVendorId: widget.prefillVendorId,
          prefillBookingId: widget.prefillBookingId,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final role = ref.watch(currentUserProvider)?.role;

    // Vendors: payment status only (no create-wedding flow)
    if (role == UserRole.vendor) {
      final vendorPayments = ref.watch(vendorPaymentsProvider);
      final action = ref.watch(paymentControllerProvider);
      final currency = NumberFormat.currency(
        locale: 'en_ET',
        symbol: 'ETB ',
        decimalDigits: 0,
      );
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.paymentsTitle),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go('/vendor-dashboard');
              }
            },
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () => ref.invalidate(vendorPaymentsProvider),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showVendorRecordPaymentSheet(context, ref, l10n),
          icon: const Icon(Icons.add),
          label: Text(l10n.paymentAdd),
        ),
        body: vendorPayments.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text(l10n.errorGeneric)),
          data: (list) {
            // Cancelled records are deleted from view: tapping Cancel
            // removes the record from the list instead of leaving a
            // cancelled row behind. The record itself stays in
            // Firestore for the admin fix screen.
            final visible =
                list.where((p) => p.status != PaymentStatus.cancelled).toList();
            if (visible.isEmpty) {
              return Center(
                child: Text(l10n.bookingEmpty, textAlign: TextAlign.center),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: visible.length,
              itemBuilder: (context, i) {
                final pmt = visible[i];
                return _PaymentTile(
                  payment: pmt,
                  l10n: l10n,
                  currency: currency,
                  isLoading: action.isLoading,
                  onAccept:
                      pmt.status == PaymentStatus.pending &&
                              !pmt.isCreatedByVendor
                          ? () => ref
                              .read(paymentControllerProvider.notifier)
                              .respondToPayment(payment: pmt, accept: true)
                          : null,
                  onReject:
                      pmt.status == PaymentStatus.pending &&
                              !pmt.isCreatedByVendor
                          ? () => ref
                              .read(paymentControllerProvider.notifier)
                              .respondToPayment(payment: pmt, accept: false)
                          : null,
                  onCancel: null,
                );
              },
            );
          },
        ),
      );
    }

    final weddingAsync = ref.watch(currentWeddingProvider);
    final paymentsAsync = ref.watch(couplePaymentsProvider);
    final totals = ref.watch(couplePaymentTotalsProvider);
    final action = ref.watch(paymentControllerProvider);
    final currency = NumberFormat.currency(
      locale: 'en_ET',
      symbol: 'ETB ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.paymentsTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(couplePaymentsProvider),
          ),
        ],
      ),
      floatingActionButton: weddingAsync.maybeWhen(
        data:
            (w) =>
                w == null
                    ? null
                    : FloatingActionButton.extended(
                      onPressed:
                          action.isLoading
                              ? null
                              : () =>
                                  _showCreatePaymentSheet(context, ref, l10n),
                      icon: const Icon(Icons.add),
                      label: Text(l10n.paymentAdd),
                    ),
        orElse: () => null,
      ),
      body: weddingAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(l10n.errorGeneric)),
        data: (wedding) {
          if (wedding == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(l10n.dashboardNoWedding, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => context.goNamed('createWedding'),
                      child: Text(l10n.createWeddingTitle),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Row(
                        l10n.paymentTotalBase,
                        currency.format(totals.baseTotal),
                      ),
                      _Row(
                        l10n.paymentCompletedCount,
                        '${totals.completedCount}',
                      ),
                      _Row(l10n.paymentPendingCount, '${totals.pendingCount}'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.paymentHistory,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              paymentsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => Text(l10n.paymentsLoadError),
                data: (payments) {
                  // Cancelled records are deleted from view: tapping
                  // Cancel removes the record from the list instead
                  // of leaving a cancelled row behind. The record
                  // itself stays in Firestore for the admin fix screen.
                  final visible =
                      payments
                          .where((p) => p.status != PaymentStatus.cancelled)
                          .toList();
                  if (visible.isEmpty) {
                    return Text(
                      l10n.paymentsEmpty,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    );
                  }
                  return Column(
                    children:
                        visible
                            .map(
                              (p) => _PaymentTile(
                                payment: p,
                                l10n: l10n,
                                currency: currency,
                                isLoading: action.isLoading,
                                onAccept:
                                    p.status == PaymentStatus.pending &&
                                            p.isCreatedByVendor
                                        ? () => ref
                                            .read(
                                              paymentControllerProvider
                                                  .notifier,
                                            )
                                            .respondToPayment(
                                              payment: p,
                                              accept: true,
                                            )
                                        : null,
                                onReject:
                                    p.status == PaymentStatus.pending &&
                                            p.isCreatedByVendor
                                        ? () => ref
                                            .read(
                                              paymentControllerProvider
                                                  .notifier,
                                            )
                                            .respondToPayment(
                                              payment: p,
                                              accept: false,
                                            )
                                        : null,
                                onCancel:
                                    p.status == PaymentStatus.pending &&
                                            !p.isCreatedByVendor
                                        ? () => ref
                                            .read(
                                              paymentControllerProvider
                                                  .notifier,
                                            )
                                            .cancelPayment(p.id)
                                        : null,
                              ),
                            )
                            .toList(),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _PaymentTile extends StatelessWidget {
  const _PaymentTile({
    required this.payment,
    required this.l10n,
    required this.currency,
    required this.isLoading,
    this.onAccept,
    this.onReject,
    this.onCancel,
  });

  final Payment payment;
  final AppLocalizations l10n;
  final NumberFormat currency;
  final bool isLoading;
  final VoidCallback? onAccept;
  final VoidCallback? onReject;
  final VoidCallback? onCancel;

  String _statusLabel(PaymentStatus s) {
    switch (s) {
      case PaymentStatus.pending:
        return l10n.paymentStatusPending;
      case PaymentStatus.completed:
        return l10n.paymentStatusCompleted;
      case PaymentStatus.failed:
        return l10n.paymentStatusFailed;
      case PaymentStatus.refunded:
        return l10n.paymentStatusRefunded;
      case PaymentStatus.cancelled:
        return l10n.paymentStatusCancelled;
      case PaymentStatus.rejected:
        return l10n.paymentStatusRejected;
    }
  }

  String _methodLabel(PaymentMethod m) {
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ExpansionTile(
        title: Text(payment.vendorName),
        subtitle: Text(
          '${_statusLabel(payment.status)} · ${_methodLabel(payment.method)}',
        ),
        trailing: Text(
          currency.format(payment.baseAmountEtb),
          style: theme.textTheme.titleSmall,
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(
              children: [
                _Row(
                  l10n.paymentBaseAmount,
                  currency.format(
                    payment.servicePriceEtb ?? payment.baseAmountEtb,
                  ),
                ),
                if (payment.agreedPriceEtb != null)
                  _Row(
                    l10n.bookingAgreedPrice,
                    currency.format(payment.agreedPriceEtb!),
                  ),
                if (payment.note != null && payment.note!.isNotEmpty)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('${l10n.paymentNote}: ${payment.note}'),
                  ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Payment #${payment.shortId}'
                    '${payment.createdAt == null ? '' : ' · ${DateFormat.yMMMd().format(payment.createdAt!)}'}',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                if (payment.receiptImageUrl != null &&
                    payment.receiptImageUrl!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        payment.receiptImageUrl!,
                        height: 160,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                      ),
                    ),
                  ),
                if (payment.status == PaymentStatus.pending && onAccept == null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(l10n.paymentWaitingConfirmation),
                  ),
                if (onAccept != null || onReject != null || onCancel != null)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (onReject != null)
                        TextButton(
                          onPressed: isLoading ? null : onReject,
                          child: Text(l10n.paymentReject),
                        ),
                      if (onCancel != null)
                        TextButton(
                          onPressed: isLoading ? null : onCancel,
                          child: Text(l10n.paymentCancel),
                        ),
                      if (onAccept != null)
                        FilledButton(
                          onPressed: isLoading ? null : onAccept,
                          child: Text(l10n.paymentAccept),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> _showCreatePaymentSheet(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n, {
  String? prefillVendorId,
  String? prefillBookingId,
}) async {
  final amountCtrl = TextEditingController();
  final noteCtrl = TextEditingController();
  Vendor? selectedVendor;
  PaymentMethod method = PaymentMethod.cash;
  bool saving = false;
  XFile? receiptFile;

  // Load a short vendor list for selection
  List<Vendor> vendors = [];
  try {
    vendors = await ref
        .read(vendorRepositoryProvider)
        .listVendors(const VendorFilters());
  } catch (_) {}

  // The couple's bookings, so a payment can be tied to a booking
  // and carry the agreed price set after the workshop visit/talk.
  List<Booking> allBookings = [];
  try {
    allBookings = await ref.read(coupleBookingsProvider.future);
  } catch (_) {}

  final agreedCtrl = TextEditingController();
  Booking? selectedBooking;
  String priceText(double? price) =>
      price == null
          ? ''
          : (price % 1 == 0 ? price.toInt().toString() : price.toString());

  // Arriving from the Agreed popup's Pay now: fill vendor, booking
  // and service amount before the sheet opens, exactly as if the
  // couple picked them by hand. Agreed price stays empty.
  if (prefillVendorId != null) {
    for (final v in vendors) {
      if (v.id == prefillVendorId) {
        selectedVendor = v;
        break;
      }
    }
    if (selectedVendor != null && prefillBookingId != null) {
      for (final b in allBookings) {
        if (b.id == prefillBookingId &&
            b.vendorId == selectedVendor.id &&
            b.agreementStatus == AgreementStatus.agreed &&
            !b.isFree) {
          selectedBooking = b;
          amountCtrl.text = priceText(b.targetPriceEtb);
          break;
        }
      }
    }
  }

  if (!context.mounted) return;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModal) {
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
                  const SizedBox(height: 16),
                  DropdownButtonFormField<Vendor>(
                    value: selectedVendor,
                    decoration: InputDecoration(labelText: l10n.paymentVendor),
                    items:
                        vendors
                            .map(
                              (v) => DropdownMenuItem(
                                value: v,
                                child: Text(v.businessName),
                              ),
                            )
                            .toList(),
                    onChanged:
                        (v) => setModal(() {
                          selectedVendor = v;
                          selectedBooking = null;
                          agreedCtrl.text = '';
                        }),
                  ),
                  const SizedBox(height: 12),
                  if (selectedVendor != null &&
                      allBookings.any(
                        (b) =>
                            b.vendorId == selectedVendor!.id &&
                            b.agreementStatus == AgreementStatus.agreed &&
                            !b.isFree,
                      )) ...[
                    DropdownButtonFormField<Booking>(
                      value: selectedBooking,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: l10n.paymentChooseBooking,
                      ),
                      items:
                          allBookings
                              .where(
                                (b) =>
                                    b.vendorId == selectedVendor!.id &&
                                    b.agreementStatus ==
                                        AgreementStatus.agreed &&
                                    !b.isFree,
                              )
                              .map(
                                (b) => DropdownMenuItem(
                                  value: b,
                                  child: Text(
                                    _bookingChoiceLabel(b),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                ),
                              )
                              .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          setModal(() {
                            selectedBooking = v;
                            // The service price fills the amount
                            // being paid. Agreed price stays empty:
                            // type it only when a different price
                            // was agreed after the talk.
                            amountCtrl.text = priceText(
                              selectedBooking?.targetPriceEtb,
                            );
                            agreedCtrl.text = '';
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                  ],
                  // Only the vendor who owns the account can change
                  // the service price, so once a booking is picked the
                  // couple cannot edit this field. Without a booking
                  // there is no service price, so the couple types the
                  // amount here instead.
                  TextField(
                    controller: amountCtrl,
                    readOnly: selectedBooking != null,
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
                  if (selectedBooking != null) ...[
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
                  ],
                  const SizedBox(height: 12),
                  DropdownButtonFormField<PaymentMethod>(
                    value: method,
                    decoration: InputDecoration(labelText: l10n.paymentMethod),
                    items:
                        PaymentMethod.values
                            .map(
                              (m) => DropdownMenuItem(
                                value: m,
                                child: Text(_methodLabel(l10n, m)),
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
                  FilledButton(
                    onPressed:
                        saving
                            ? null
                            : () async {
                              if (selectedVendor == null) return;
                              final amount = double.tryParse(
                                amountCtrl.text.trim().replaceAll(',', ''),
                              );
                              if (amount == null || amount <= 0) return;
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
                              // The agreed total is read here, before
                              // saving: it is stored on the record so
                              // both sides see it, and it also updates
                              // the booking's target price below.
                              final agreed = double.tryParse(
                                agreedCtrl.text.trim().replaceAll(',', ''),
                              );
                              final agreedPriceEtb =
                                  selectedBooking == null ||
                                          agreed == null ||
                                          agreed <= 0 ||
                                          agreed ==
                                              selectedBooking!.targetPriceEtb
                                      ? null
                                      : agreed;
                              final ok = await ref
                                  .read(paymentControllerProvider.notifier)
                                  .createPayment(
                                    vendorId: selectedVendor!.id,
                                    vendorName: selectedVendor!.businessName,
                                    // The agreed price is the amount
                                    // recorded: it is what the couple and
                                    // vendor agreed after the visit and
                                    // talk. Without an agreed price, the
                                    // service price in the locked field
                                    // is the amount.
                                    baseAmountEtb: agreedPriceEtb ?? amount,
                                    method: method,
                                    bookingId: selectedBooking?.id,
                                    agreedPriceEtb: agreedPriceEtb,
                                    servicePriceEtb:
                                        selectedBooking?.targetPriceEtb,
                                    note:
                                        noteCtrl.text.trim().isEmpty
                                            ? null
                                            : noteCtrl.text.trim(),
                                    receiptImageUrl: receiptUrl,
                                  );
                              // The agreed total is saved on the payment
                              // record itself (passed to createPayment
                              // above). It never rewrites the booking:
                              // the booking keeps its listed service price.
                              if (ctx.mounted) Navigator.pop(ctx);
                              if (ok && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(l10n.paymentCreated)),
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

String _methodLabel(AppLocalizations l10n, PaymentMethod m) {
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

/// Pick one receipt photo (not uploaded yet; upload happens on Save).
Future<XFile?> _pickReceiptPhoto() {
  return ImageUploadService().pickSingleImage();
}

/// Upload a receipt photo to Cloudinary. Returns null on failure
/// (the record is still saved, without a photo).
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

String _bookingChoiceLabel(Booking b) {
  final parts = <String>[];
  final vendorName = b.vendorName.trim();
  if (vendorName.isNotEmpty) parts.add(vendorName);
  final name = (b.coupleName ?? '').trim();
  if (name.isNotEmpty) parts.add(name);
  final detail = b.serviceName ?? b.packageName ?? '';
  if (detail.isNotEmpty) parts.add(detail);
  parts.add(DateFormat.yMMMd().format(b.requestedDate));
  // No price here: the agreed-price field below already shows the
  // booking total, and the price made the label overflow its box.
  return parts.join(' · ');
}

/// Sheet for a vendor to record money already received, choosing
/// which couple (booking) paid. The date is the system date.
/// The record stays pending until the couple accepts it.
Future<void> _showVendorRecordPaymentSheet(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n,
) async {
  List<Booking> bookings = [];
  try {
    bookings = await ref.read(vendorBookingsProvider.future);
  } catch (_) {}

  // A booking the couple marked "not agreed" never takes a payment.
  bookings =
      bookings
          .where(
            (b) => b.agreementStatus != AgreementStatus.notAgreed && !b.isFree,
          )
          .toList();

  if (!context.mounted) return;

  final amountCtrl = TextEditingController();
  final noteCtrl = TextEditingController();
  final agreedCtrl = TextEditingController();
  Booking? selected = bookings.isNotEmpty ? bookings.first : null;
  String priceText(double? price) =>
      price == null
          ? ''
          : (price % 1 == 0 ? price.toInt().toString() : price.toString());
  amountCtrl.text = priceText(selected?.targetPriceEtb);
  PaymentMethod method = PaymentMethod.cash;
  XFile? receiptFile;
  bool saving = false;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModal) {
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
                  const SizedBox(height: 16),
                  if (bookings.isEmpty)
                    Text(l10n.bookingEmpty)
                  else
                    DropdownButtonFormField<Booking>(
                      value: selected,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: l10n.paymentChooseBooking,
                      ),
                      items:
                          bookings
                              .map(
                                (b) => DropdownMenuItem(
                                  value: b,
                                  child: Text(
                                    _bookingChoiceLabel(b),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
                                  ),
                                ),
                              )
                              .toList(),
                      onChanged: (v) {
                        if (v != null) {
                          setModal(() {
                            selected = v;
                            // The service price fills the amount
                            // being paid. Agreed price stays empty:
                            // type it only when a different price
                            // was agreed after the talk.
                            amountCtrl.text = priceText(
                              selected?.targetPriceEtb,
                            );
                            agreedCtrl.text = '';
                          });
                        }
                      },
                    ),
                  const SizedBox(height: 12),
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
                                child: Text(_methodLabel(l10n, m)),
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
                  FilledButton(
                    onPressed:
                        saving
                            ? null
                            : () async {
                              if (selected == null) return;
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
                                          agreed == selected!.targetPriceEtb
                                      ? null
                                      : agreed;
                              final ok = await ref
                                  .read(paymentControllerProvider.notifier)
                                  .recordReceivedPayment(
                                    booking: selected!,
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
