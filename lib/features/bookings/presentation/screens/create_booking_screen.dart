import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/domain/models/user_role.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import 'package:intl/intl.dart';

import '../../../vendors/domain/models/vendor_package.dart';
import '../../../vendors/domain/models/vendor_service.dart';
import '../../../vendors/presentation/providers/vendor_provider.dart';
import '../../../wedding/presentation/providers/wedding_provider.dart';
import '../providers/booking_provider.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

/// Submit a booking request for a vendor (couple).
class CreateBookingScreen extends ConsumerStatefulWidget {
  const CreateBookingScreen({super.key, required this.vendorId});

  final String vendorId;

  @override
  ConsumerState<CreateBookingScreen> createState() =>
      _CreateBookingScreenState();
}

class _CreateBookingScreenState extends ConsumerState<CreateBookingScreen> {
  final _notesController = TextEditingController();
  DateTime? _date;
  TimeOfDay? _time;
  VendorService? _selectedService;
  VendorPackage? _selectedPackage;

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    if (_date == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.bookingSelectDate)));
      return;
    }
    if (_selectedService == null && _selectedPackage == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.bookingSelectOffer)));
      return;
    }

    final vendor = await ref.read(vendorDetailProvider(widget.vendorId).future);
    if (vendor == null) return;

    final timeStr =
        _time == null
            ? null
            : '${_time!.hour.toString().padLeft(2, '0')}:${_time!.minute.toString().padLeft(2, '0')}';

    final isFree = _selectedService?.isFree ?? false;
    final price =
        isFree
            ? null
            : (_selectedPackage?.priceEtb ?? _selectedService?.priceEtb);

    final ok = await ref
        .read(bookingControllerProvider.notifier)
        .submitBooking(
          vendorId: vendor.id,
          vendorName: vendor.businessName,
          requestedDate: _date!,
          requestedTime: timeStr,
          serviceId: _selectedService?.id,
          serviceName: _selectedService?.name,
          packageId: _selectedPackage?.id,
          packageName: _selectedPackage?.name,
          priceEtb: price,
          isFree: isFree,
          notes:
              _notesController.text.trim().isEmpty
                  ? null
                  : _notesController.text.trim(),
        );

    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.bookingSubmitted)));
      context.goNamed('myBookings');
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.bookingSubmitError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final role = ref.watch(currentUserProvider)?.role;
    if (role == UserRole.vendor) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.bookingRequest)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              l10n.vendorDashboardVendorsOnly,
              textAlign: TextAlign.center,
            ),
          ),
        ),
      );
    }
    final vendorAsync = ref.watch(vendorDetailProvider(widget.vendorId));
    final servicesAsync = ref.watch(vendorServicesProvider(widget.vendorId));
    final packagesAsync = ref.watch(vendorPackagesProvider(widget.vendorId));
    final weddingAsync = ref.watch(currentWeddingProvider);
    final action = ref.watch(bookingControllerProvider);
    final currency = NumberFormat.currency(
      locale: 'en_ET',
      symbol: 'ETB ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.bookingCreateTitle)),
      body: vendorAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(l10n.marketplaceLoadError)),
        data: (vendor) {
          if (vendor == null) {
            return Center(child: Text(l10n.vendorNotFound));
          }
          if (weddingAsync.hasValue && weddingAsync.value == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(l10n.bookingNeedWedding, textAlign: TextAlign.center),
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
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                vendor.businessName,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(l10n.vendorPackages, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              packagesAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (_, __) => const SizedBox.shrink(),
                data: (packages) {
                  if (packages.isEmpty) {
                    return Text(
                      l10n.vendorNoPackages,
                      style: theme.textTheme.bodySmall,
                    );
                  }
                  return Column(
                    children:
                        packages.map((p) {
                          final selected = _selectedPackage?.id == p.id;
                          return Card(
                            color:
                                selected
                                    ? theme.colorScheme.primaryContainer
                                    : null,
                            child: ListTile(
                              title: Text(p.name),
                              subtitle: Text(currency.format(p.priceEtb)),
                              selected: selected,
                              onTap: () {
                                setState(() {
                                  _selectedPackage = p;
                                  _selectedService = null;
                                });
                              },
                            ),
                          );
                        }).toList(),
                  );
                },
              ),
              const SizedBox(height: 16),
              Text(l10n.vendorServices, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              servicesAsync.when(
                loading: () => const LinearProgressIndicator(),
                error: (_, __) => const SizedBox.shrink(),
                data: (services) {
                  if (services.isEmpty) {
                    return Text(
                      l10n.vendorNoServices,
                      style: theme.textTheme.bodySmall,
                    );
                  }
                  return Column(
                    children:
                        services.map((s) {
                          final selected = _selectedService?.id == s.id;
                          return Card(
                            color:
                                selected
                                    ? theme.colorScheme.primaryContainer
                                    : null,
                            child: ListTile(
                              title: Text(s.name),
                              subtitle:
                                  s.isFree
                                      ? Text(l10n.serviceFree)
                                      : (s.priceEtb != null
                                          ? Text(currency.format(s.priceEtb))
                                          : null),
                              selected: selected,
                              onTap: () {
                                setState(() {
                                  _selectedService = s;
                                  _selectedPackage = null;
                                });
                              },
                            ),
                          );
                        }).toList(),
                  );
                },
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.bookingDate),
                subtitle: Text(
                  _date == null
                      ? l10n.bookingSelectDate
                      : DateFormat.yMMMMd().format(_date!),
                ),
                trailing: const Icon(Icons.calendar_today_outlined),
                onTap: () async {
                  final now = DateTime.now();
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _date ?? now.add(const Duration(days: 30)),
                    firstDate: now,
                    lastDate: now.add(const Duration(days: 365 * 3)),
                  );
                  if (picked != null) setState(() => _date = picked);
                },
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.bookingTimeOptional),
                subtitle: Text(
                  _time == null
                      ? l10n.bookingSelectTime
                      : _time!.format(context),
                ),
                trailing: const Icon(Icons.access_time),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: _time ?? TimeOfDay.now(),
                  );
                  if (picked != null) setState(() => _time = picked);
                },
              ),
              TextField(
                controller: _notesController,
                decoration: InputDecoration(labelText: l10n.bookingNotes),
                maxLines: 3,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: action.isLoading ? null : _submit,
                child:
                    action.isLoading
                        ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                        : Text(l10n.bookingSubmit),
              ),
            ],
          );
        },
      ),
    );
  }
}
