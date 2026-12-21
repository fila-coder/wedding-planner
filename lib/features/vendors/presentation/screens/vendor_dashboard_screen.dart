import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/image_upload_service.dart';

import '../../../../core/constants/ethiopian_cities.dart';
import '../../../auth/domain/models/user_role.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../bookings/domain/models/booking_status.dart';
import '../../../bookings/presentation/providers/booking_provider.dart';
import '../../../notifications/presentation/providers/notification_provider.dart';
import '../../../payments/domain/models/payment_status.dart';
import '../../../payments/presentation/providers/payment_provider.dart';
import '../../../subscriptions/presentation/widgets/subscription_status_card.dart';
import '../../../wedding/domain/models/religion.dart';
import '../../domain/models/vendor.dart';
import '../../domain/models/vendor_category.dart';
import '../providers/vendor_provider.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

/// Hub for vendor accounts: profiles, bookings, payments, services.
class VendorDashboardScreen extends ConsumerWidget {
  const VendorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final ownedAsync = ref.watch(ownedVendorsProvider);
    final bookingsAsync = ref.watch(vendorBookingsProvider);
    final paymentsAsync = ref.watch(vendorPaymentsProvider);
    final action = ref.watch(vendorDashboardControllerProvider);
    final currency = NumberFormat.currency(
      locale: 'en_ET',
      symbol: 'ETB ',
      decimalDigits: 0,
    );

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.vendorDashboardTitle)),
        body: Center(
          child: FilledButton(
            onPressed: () => context.goNamed('login'),
            child: Text(l10n.loginTitle),
          ),
        ),
      );
    }

    if (user.role != UserRole.vendor && user.role != UserRole.admin) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.vendorDashboardTitle)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.vendorDashboardVendorsOnly,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => context.goNamed('login'),
                  child: Text(l10n.loginTitle),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final pendingBookings = bookingsAsync.maybeWhen(
      data:
          (list) => list.where((b) => b.status == BookingStatus.pending).length,
      orElse: () => 0,
    );
    final acceptedBookings = bookingsAsync.maybeWhen(
      data:
          (list) =>
              list.where((b) => b.status == BookingStatus.accepted).length,
      orElse: () => 0,
    );
    final completedPayments = paymentsAsync.maybeWhen(
      data:
          (list) => list
              .where((p) => p.status == PaymentStatus.completed)
              .fold<double>(0, (s, p) => s + p.vendorReceivesEtb),
      orElse: () => 0.0,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.vendorDashboardTitle),
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible:
                  (ref.watch(unreadNotificationCountProvider).valueOrNull ??
                      0) >
                  0,
              label: Text(
                '${ref.watch(unreadNotificationCountProvider).valueOrNull ?? 0}',
              ),
              child: const Icon(Icons.notifications_outlined),
            ),
            tooltip: l10n.notificationsTitle,
            onPressed: () => context.pushNamed('notifications'),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.pushNamed('settings'),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed:
            action.isLoading
                ? null
                : () => _showCreateProfileSheet(context, ref, l10n),
        icon: const Icon(Icons.storefront),
        label: Text(l10n.vendorCreateProfile),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.vendorDashboardOverview,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _Stat(l10n.vendorStatPendingBookings, '$pendingBookings'),
                      _Stat(
                        l10n.vendorStatAcceptedBookings,
                        '$acceptedBookings',
                      ),
                      _Stat(
                        l10n.vendorStatPaymentsReceived,
                        currency.format(completedPayments),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Subscription status for each owned profile: trial, paid,
          // grace, or expired, with a pay button.
          ownedAsync.maybeWhen(
            data:
                (vendors) => Column(
                  children:
                      vendors
                          .map(
                            (v) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: SubscriptionStatusCard(vendor: v),
                            ),
                          )
                          .toList(),
                ),
            orElse: () => const SizedBox.shrink(),
          ),
          Text(
            l10n.vendorDashboardQuickActions,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          _ActionTile(
            icon: Icons.event_note_outlined,
            label: l10n.vendorBookingsTitle,
            onTap: () => context.pushNamed('vendorBookings'),
          ),
          _ActionTile(
            icon: Icons.payments_outlined,
            label: l10n.paymentsTitle,
            onTap: () => context.pushNamed('payments'),
          ),
          // Print orders only for invitation printing & photography vendors
          ownedAsync.maybeWhen(
            data: (vendors) {
              final showPrint = vendors.any(
                (v) =>
                    v.category == VendorCategory.invitationPrinting ||
                    v.category == VendorCategory.photography,
              );
              if (!showPrint) return const SizedBox.shrink();
              return _ActionTile(
                icon: Icons.print_outlined,
                label: l10n.printOrdersTitle,
                onTap: () => context.pushNamed('printOrders'),
              );
            },
            orElse: () => const SizedBox.shrink(),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.vendorMyProfiles,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          ownedAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error:
                (_, __) => Column(
                  children: [
                    Text(l10n.marketplaceLoadError),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: () => ref.invalidate(ownedVendorsProvider),
                      child: Text(l10n.retry),
                    ),
                  ],
                ),
            data: (vendors) {
              if (vendors.isEmpty) {
                // A new vendor must see a button here, not only text:
                // the floating button alone is too easy to miss, and
                // without a profile there is no way to reach
                // "Add service" on the vendor detail page.
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    children: [
                      const Icon(Icons.storefront_outlined, size: 48),
                      const SizedBox(height: 12),
                      Text(
                        l10n.vendorNoProfiles,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed:
                            action.isLoading
                                ? null
                                : () =>
                                    _showCreateProfileSheet(context, ref, l10n),
                        icon: const Icon(Icons.add),
                        label: Text(l10n.vendorCreateProfile),
                      ),
                    ],
                  ),
                );
              }
              return Column(
                children:
                    vendors
                        .map(
                          (v) => Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: const Icon(Icons.store),
                              title: Text(v.businessName),
                              subtitle: Text(
                                '${_cat(l10n, v.category)} · ${v.city}',
                              ),
                              trailing: PopupMenuButton<String>(
                                onSelected: (value) async {
                                  if (value == 'view') {
                                    context.pushNamed(
                                      'vendorDetail',
                                      pathParameters: {'vendorId': v.id},
                                    );
                                  } else if (value == 'edit') {
                                    await _showEditProfileSheet(
                                      context,
                                      ref,
                                      l10n,
                                      v,
                                    );
                                  } else if (value == 'delete') {
                                    final ok = await showDialog<bool>(
                                      context: context,
                                      builder:
                                          (ctx) => AlertDialog(
                                            title: Text(
                                              'Delete profile / መገለጫ ሰርዝ',
                                            ),
                                            content: Text(
                                              'Delete "${v.businessName}"? This cannot be undone.',
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed:
                                                    () => Navigator.pop(
                                                      ctx,
                                                      false,
                                                    ),
                                                child: Text('Cancel'),
                                              ),
                                              FilledButton(
                                                onPressed:
                                                    () => Navigator.pop(
                                                      ctx,
                                                      true,
                                                    ),
                                                child: Text('Delete'),
                                              ),
                                            ],
                                          ),
                                    );
                                    if (ok == true && context.mounted) {
                                      final deleted = await ref
                                          .read(
                                            vendorDashboardControllerProvider
                                                .notifier,
                                          )
                                          .deleteProfile(v.id);
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              deleted
                                                  ? 'Profile deleted / መገለጫ ተሰርዟል'
                                                  : l10n.errorGeneric,
                                            ),
                                          ),
                                        );
                                      }
                                    }
                                  }
                                },
                                itemBuilder:
                                    (context) => [
                                      PopupMenuItem(
                                        value: 'view',
                                        child: Text('View / እይ'),
                                      ),
                                      PopupMenuItem(
                                        value: 'edit',
                                        child: Text('Edit / አርትዕ'),
                                      ),
                                      PopupMenuItem(
                                        value: 'delete',
                                        child: Text('Delete / ሰርዝ'),
                                      ),
                                    ],
                              ),
                              onTap:
                                  () => context.pushNamed(
                                    'vendorDetail',
                                    pathParameters: {'vendorId': v.id},
                                  ),
                            ),
                          ),
                        )
                        .toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon),
        title: Text(label),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

Future<void> _showCreateProfileSheet(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n,
) async {
  final nameCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final phoneCtrl = TextEditingController();
  final addressCtrl = TextEditingController();
  final tiktokCtrl = TextEditingController();
  final instagramCtrl = TextEditingController();
  final facebookCtrl = TextEditingController();
  final minCtrl = TextEditingController();
  final maxCtrl = TextEditingController();
  var category = VendorCategory.photography;
  Religion? religion;
  var city = EthiopianCities.all.first;
  final uploader = ImageUploadService();
  final photoUrls = <String>[];
  var uploading = false;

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
                    l10n.vendorCreateProfile,
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.vendorBusinessName,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<VendorCategory>(
                    value: category,
                    decoration: InputDecoration(labelText: 'Category / ምድብ'),
                    items:
                        VendorCategory.values
                            .map(
                              (c) => DropdownMenuItem(
                                value: c,
                                child: Text(_cat(l10n, c)),
                              ),
                            )
                            .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        setModal(() {
                          category = v;
                          if (category != VendorCategory.churchReligious) {
                            religion = null;
                          }
                        });
                      }
                    },
                  ),
                  if (category == VendorCategory.churchReligious) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<Religion>(
                      value: religion,
                      decoration: InputDecoration(labelText: l10n.religion),
                      items: [
                        DropdownMenuItem(
                          value: Religion.orthodox,
                          child: Text(l10n.religionOrthodox),
                        ),
                        DropdownMenuItem(
                          value: Religion.protestant,
                          child: Text(l10n.religionProtestant),
                        ),
                        DropdownMenuItem(
                          value: Religion.islamic,
                          child: Text(l10n.religionIslamic),
                        ),
                        DropdownMenuItem(
                          value: Religion.other,
                          child: Text(l10n.religionOther),
                        ),
                      ],
                      onChanged: (v) => setModal(() => religion = v),
                    ),
                  ],
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: city,
                    decoration: InputDecoration(labelText: l10n.city),
                    items:
                        EthiopianCities.all
                            .map(
                              (c) => DropdownMenuItem(value: c, child: Text(c)),
                            )
                            .toList(),
                    onChanged: (v) {
                      if (v != null) setModal(() => city = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Description / መግለጫ',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(labelText: 'Phone / ስልክ'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: addressCtrl,
                    decoration: InputDecoration(
                      labelText: 'Address (optional) / አድራሻ ( አማራች)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: tiktokCtrl,
                    decoration: InputDecoration(
                      labelText: 'TikTok link (optional) / የቲክቶክ ሊንክ ( አማራች)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: instagramCtrl,
                    decoration: InputDecoration(
                      labelText:
                          'Instagram link (optional) / የኢንስታግራም ሊንክ ( አማራች)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: facebookCtrl,
                    decoration: InputDecoration(
                      labelText:
                          'Facebook link (optional) / የፌየስቡክ ሊንክ ( አማራች)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: minCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    decoration: InputDecoration(
                      labelText: l10n.vendorMinPrice,
                      suffixText: 'ETB',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: maxCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    decoration: InputDecoration(
                      labelText: l10n.vendorMaxPrice,
                      suffixText: 'ETB',
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed:
                        uploading || photoUrls.length >= Vendor.maxPhotos
                            ? null
                            : () async {
                              // Only free slots are picked and uploaded,
                              // so a second pick adds photos instead of
                              // replacing the first ones.
                              final remaining =
                                  Vendor.maxPhotos - photoUrls.length;
                              final files = await uploader.pickMultipleImages(
                                maxImages: remaining,
                              );
                              if (files.isEmpty) return;
                              setModal(() => uploading = true);
                              try {
                                final urls = await uploader.uploadMany(
                                  files: files.take(remaining).toList(),
                                  folder: 'vendors/portfolio',
                                );
                                final merged = Vendor.cappedPhotoUrls(
                                  photoUrls,
                                  urls,
                                );
                                setModal(() {
                                  photoUrls
                                    ..clear()
                                    ..addAll(merged);
                                  uploading = false;
                                });
                              } catch (_) {
                                setModal(() => uploading = false);
                                if (ctx.mounted) {
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    SnackBar(
                                      content: Text(l10n.imageUploadFailed),
                                    ),
                                  );
                                }
                              }
                            },
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text('Add previous work photos / የቀድሞ ስራ ፎቶዎች'),
                  ),
                  if (uploading)
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  if (photoUrls.isNotEmpty)
                    SizedBox(
                      height: 72,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: photoUrls.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (_, i) {
                          return Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  photoUrls[i],
                                  width: 72,
                                  height: 72,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top: 2,
                                right: 2,
                                child: GestureDetector(
                                  onTap:
                                      () =>
                                          setModal(() => photoUrls.removeAt(i)),
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      color: Colors.black54,
                                      shape: BoxShape.circle,
                                    ),
                                    padding: const EdgeInsets.all(2),
                                    child: const Icon(
                                      Icons.close,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  if (photoUrls.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        '${photoUrls.length} / ${Vendor.maxPhotos}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed:
                        uploading
                            ? null
                            : () async {
                              if (nameCtrl.text.trim().isEmpty) return;
                              if (category == VendorCategory.churchReligious &&
                                  religion == null) {
                                ScaffoldMessenger.of(ctx).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      l10n.validationReligionRequired,
                                    ),
                                  ),
                                );
                                return;
                              }
                              final min = double.tryParse(
                                minCtrl.text.trim().replaceAll(',', ''),
                              );
                              final max = double.tryParse(
                                maxCtrl.text.trim().replaceAll(',', ''),
                              );
                              final vendor = await ref
                                  .read(
                                    vendorDashboardControllerProvider.notifier,
                                  )
                                  .createProfile(
                                    businessName: nameCtrl.text,
                                    category: category,
                                    religion: religion,
                                    city: city,
                                    description: descCtrl.text,
                                    phone: phoneCtrl.text,
                                    address: addressCtrl.text,
                                    tiktokUrl: tiktokCtrl.text,
                                    instagramUrl: instagramCtrl.text,
                                    facebookUrl: facebookCtrl.text,
                                    minPriceEtb: min,
                                    maxPriceEtb: max,
                                    photoUrls: List<String>.from(photoUrls),
                                  );
                              if (ctx.mounted) Navigator.pop(ctx);
                              if (vendor != null && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(l10n.vendorProfileCreated),
                                  ),
                                );
                              }
                            },
                    child: Text(l10n.vendorSaveProfile),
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

Future<void> _showEditProfileSheet(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n,
  Vendor existing,
) async {
  final nameCtrl = TextEditingController(text: existing.businessName);
  final descCtrl = TextEditingController(text: existing.description ?? '');
  final phoneCtrl = TextEditingController(text: existing.phone ?? '');
  final addressCtrl = TextEditingController(text: existing.address ?? '');
  final tiktokCtrl = TextEditingController(text: existing.tiktokUrl ?? '');
  final instagramCtrl = TextEditingController(
    text: existing.instagramUrl ?? '',
  );
  final facebookCtrl = TextEditingController(text: existing.facebookUrl ?? '');
  final minCtrl = TextEditingController(
    text: existing.minPriceEtb?.toString() ?? '',
  );
  final maxCtrl = TextEditingController(
    text: existing.maxPriceEtb?.toString() ?? '',
  );
  var category = existing.category;
  var religion = existing.religion;
  var city = existing.city;
  // The saved city may no longer be in the list; keep it selectable.
  final cities = <String>[
    if (!EthiopianCities.all.contains(city)) city,
    ...EthiopianCities.all,
  ];
  final uploader = ImageUploadService();
  final photoUrls = List<String>.from(existing.photoUrls);
  var uploading = false;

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
                    l10n.vendorEditProfile,
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.vendorBusinessName,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<VendorCategory>(
                    value: category,
                    decoration: InputDecoration(labelText: 'Category / ምድብ'),
                    items:
                        VendorCategory.values
                            .map(
                              (c) => DropdownMenuItem(
                                value: c,
                                child: Text(_cat(l10n, c)),
                              ),
                            )
                            .toList(),
                    onChanged: (v) {
                      if (v != null) {
                        setModal(() {
                          category = v;
                          if (category != VendorCategory.churchReligious) {
                            religion = null;
                          }
                        });
                      }
                    },
                  ),
                  if (category == VendorCategory.churchReligious) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<Religion>(
                      value: religion,
                      decoration: InputDecoration(labelText: l10n.religion),
                      items: [
                        DropdownMenuItem(
                          value: Religion.orthodox,
                          child: Text(l10n.religionOrthodox),
                        ),
                        DropdownMenuItem(
                          value: Religion.protestant,
                          child: Text(l10n.religionProtestant),
                        ),
                        DropdownMenuItem(
                          value: Religion.islamic,
                          child: Text(l10n.religionIslamic),
                        ),
                        DropdownMenuItem(
                          value: Religion.other,
                          child: Text(l10n.religionOther),
                        ),
                      ],
                      onChanged: (v) => setModal(() => religion = v),
                    ),
                  ],
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: city,
                    decoration: InputDecoration(labelText: l10n.city),
                    items:
                        cities
                            .map(
                              (c) => DropdownMenuItem(value: c, child: Text(c)),
                            )
                            .toList(),
                    onChanged: (v) {
                      if (v != null) setModal(() => city = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Description / መግለጫ',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: phoneCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(labelText: 'Phone / ስልክ'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: addressCtrl,
                    decoration: InputDecoration(
                      labelText: 'Address (optional) / አድራሻ ( አማራች)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: tiktokCtrl,
                    decoration: InputDecoration(
                      labelText: 'TikTok link (optional) / የቲክቶክ ሊንክ ( አማራች)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: instagramCtrl,
                    decoration: InputDecoration(
                      labelText:
                          'Instagram link (optional) / የኢንስታግራም ሊንክ ( አማራች)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: facebookCtrl,
                    decoration: InputDecoration(
                      labelText:
                          'Facebook link (optional) / የፌየስቡክ ሊንክ ( አማራች)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: minCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    decoration: InputDecoration(
                      labelText: l10n.vendorMinPrice,
                      suffixText: 'ETB',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: maxCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    decoration: InputDecoration(
                      labelText: l10n.vendorMaxPrice,
                      suffixText: 'ETB',
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed:
                        uploading || photoUrls.length >= Vendor.maxPhotos
                            ? null
                            : () async {
                              final remaining =
                                  Vendor.maxPhotos - photoUrls.length;
                              final files = await uploader.pickMultipleImages(
                                maxImages: remaining,
                              );
                              if (files.isEmpty) return;
                              setModal(() => uploading = true);
                              try {
                                final urls = await uploader.uploadMany(
                                  files: files.take(remaining).toList(),
                                  folder: 'vendors/portfolio',
                                );
                                final merged = Vendor.cappedPhotoUrls(
                                  photoUrls,
                                  urls,
                                );
                                setModal(() {
                                  photoUrls
                                    ..clear()
                                    ..addAll(merged);
                                  uploading = false;
                                });
                              } catch (_) {
                                setModal(() => uploading = false);
                                if (ctx.mounted) {
                                  ScaffoldMessenger.of(ctx).showSnackBar(
                                    SnackBar(
                                      content: Text(l10n.imageUploadFailed),
                                    ),
                                  );
                                }
                              }
                            },
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text('Add previous work photos / የቀድሞ ስራ ፎቶዎች'),
                  ),
                  if (uploading)
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                  if (photoUrls.isNotEmpty)
                    SizedBox(
                      height: 72,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: photoUrls.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (_, i) {
                          return Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  photoUrls[i],
                                  width: 72,
                                  height: 72,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top: 2,
                                right: 2,
                                child: GestureDetector(
                                  onTap:
                                      () =>
                                          setModal(() => photoUrls.removeAt(i)),
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      color: Colors.black54,
                                      shape: BoxShape.circle,
                                    ),
                                    padding: const EdgeInsets.all(2),
                                    child: const Icon(
                                      Icons.close,
                                      size: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  if (photoUrls.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        '${photoUrls.length} / ${Vendor.maxPhotos}',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed:
                        uploading
                            ? null
                            : () async {
                              if (nameCtrl.text.trim().isEmpty) return;
                              if (category == VendorCategory.churchReligious &&
                                  religion == null) {
                                ScaffoldMessenger.of(ctx).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      l10n.validationReligionRequired,
                                    ),
                                  ),
                                );
                                return;
                              }
                              final min = double.tryParse(
                                minCtrl.text.trim().replaceAll(',', ''),
                              );
                              final max = double.tryParse(
                                maxCtrl.text.trim().replaceAll(',', ''),
                              );
                              final updated = Vendor(
                                id: existing.id,
                                businessName: nameCtrl.text,
                                category: category,
                                religion:
                                    category == VendorCategory.churchReligious
                                        ? religion
                                        : null,
                                city: city,
                                description:
                                    descCtrl.text.trim().isEmpty
                                        ? null
                                        : descCtrl.text.trim(),
                                address:
                                    addressCtrl.text.trim().isEmpty
                                        ? null
                                        : addressCtrl.text.trim(),
                                phone:
                                    phoneCtrl.text.trim().isEmpty
                                        ? null
                                        : phoneCtrl.text.trim(),
                                email: existing.email,
                                tiktokUrl:
                                    tiktokCtrl.text.trim().isEmpty
                                        ? null
                                        : tiktokCtrl.text.trim(),
                                instagramUrl:
                                    instagramCtrl.text.trim().isEmpty
                                        ? null
                                        : instagramCtrl.text.trim(),
                                facebookUrl:
                                    facebookCtrl.text.trim().isEmpty
                                        ? null
                                        : facebookCtrl.text.trim(),
                                photoUrls: List<String>.from(photoUrls),
                                minPriceEtb: min,
                                maxPriceEtb: max,
                                rating: existing.rating,
                                reviewCount: existing.reviewCount,
                                isVerified: existing.isVerified,
                                ownerId: existing.ownerId,
                                createdAt: existing.createdAt,
                              );
                              final ok = await ref
                                  .read(
                                    vendorDashboardControllerProvider.notifier,
                                  )
                                  .updateProfile(updated);
                              if (ctx.mounted) Navigator.pop(ctx);
                              if (ok && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(l10n.vendorProfileUpdated),
                                  ),
                                );
                              }
                            },
                    child: Text(l10n.vendorSaveProfile),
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

String _cat(AppLocalizations l10n, VendorCategory c) {
  switch (c) {
    case VendorCategory.hotels:
      return l10n.vendorCatHotels;
    case VendorCategory.weddingHalls:
      return l10n.vendorCatWeddingHalls;
    case VendorCategory.churchReligious:
      return l10n.weddingTypeChurch;
    case VendorCategory.decorations:
      return l10n.vendorCatDecorations;
    case VendorCategory.photography:
      return l10n.vendorCatPhotography;
    case VendorCategory.videography:
      return l10n.vendorCatVideography;
    case VendorCategory.makeup:
      return l10n.vendorCatMakeup;
    case VendorCategory.clothing:
      return l10n.vendorCatClothing;
    case VendorCategory.transportation:
      return l10n.vendorCatTransportation;
    case VendorCategory.flowers:
      return l10n.vendorCatFlowers;
    case VendorCategory.cake:
      return l10n.vendorCatCake;
    case VendorCategory.musicDj:
      return l10n.vendorCatMusicDj;
    case VendorCategory.catering:
      return l10n.vendorCatCatering;
    case VendorCategory.invitationPrinting:
      return l10n.vendorCatInvitationPrinting;
    case VendorCategory.other:
      return l10n.vendorCatOther;
  }
}
