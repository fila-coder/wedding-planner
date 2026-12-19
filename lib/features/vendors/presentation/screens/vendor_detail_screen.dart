import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';

import 'package:url_launcher/url_launcher.dart';

import '../../../../core/utils/image_upload_service.dart';

import '../../../auth/domain/models/user_role.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

import '../../domain/models/vendor.dart';
import '../../domain/models/vendor_category.dart';
import '../../domain/models/vendor_package.dart';
import '../../domain/models/vendor_service.dart';
import '../../../admin/presentation/providers/admin_provider.dart';
import '../providers/vendor_provider.dart';
import '../../../bookings/domain/models/booking_status.dart';
import '../../../wedding/domain/models/religion.dart';
import '../../../bookings/presentation/providers/booking_provider.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

/// Vendor profile with services and packages (Module 7).
class VendorDetailScreen extends ConsumerWidget {
  const VendorDetailScreen({super.key, required this.vendorId});

  final String vendorId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final vendorAsync = ref.watch(vendorDetailProvider(vendorId));
    final servicesAsync = ref.watch(vendorServicesProvider(vendorId));
    final packagesAsync = ref.watch(vendorPackagesProvider(vendorId));
    final canManage = ref.watch(canManageVendorProvider(vendorId));
    final action = ref.watch(vendorProfileControllerProvider);
    final currency = NumberFormat.currency(
      locale: 'en_ET',
      symbol: 'ETB ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.vendorDetailTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.flag_outlined),
            tooltip: l10n.reportVendor,
            onPressed: () async {
              final vendor =
                  ref.read(vendorDetailProvider(vendorId)).valueOrNull;
              if (vendor == null) return;
              final ok = await ref
                  .read(adminControllerProvider.notifier)
                  .reportVendor(
                    vendorId: vendor.id,
                    vendorName: vendor.businessName,
                    reason: l10n.reportReasonDefault,
                  );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      ok ? l10n.reportSubmitted : l10n.reportFailed,
                    ),
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: vendorAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(l10n.marketplaceLoadError)),
        data: (vendor) {
          if (vendor == null) {
            return Center(child: Text(l10n.vendorNotFound));
          }
          // Contact gate: the vendor's phone/email show only to the
          // owner, an admin, or a couple who already requested this
          // vendor. Everyone else sees a hint instead.
          final currentUser = ref.watch(currentUserProvider);
          final isAdmin = currentUser?.role == UserRole.admin;
          final myVendorBookings =
              (ref.watch(coupleBookingsProvider).valueOrNull ?? const [])
                  .where((b) => b.vendorId == vendor.id)
                  .toList();
          final hasRequested = myVendorBookings.any(
            (b) => b.status.unlocksContact,
          );
          // The button below shows the couple's state with this vendor:
          // settled -> Booked, only pending -> Request sent.
          final hasSettledBooking = myVendorBookings.any(
            (b) => b.status.isSettled,
          );
          final hasPendingBooking = myVendorBookings.any(
            (b) => b.status == BookingStatus.pending,
          );
          final showContact = canManage || isAdmin || hasRequested;
          final showContactHint =
              currentUser?.role == UserRole.couple && !showContact;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _ProfileHeader(
                vendor: vendor,
                l10n: l10n,
                theme: theme,
                currency: currency,
                showContact: showContact,
                showContactHint: showContactHint,
              ),
              if (!vendor.isListed &&
                  !canManage &&
                  ref.watch(currentUserProvider)?.role != UserRole.admin) ...[
                const SizedBox(height: 12),
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text(
                      'This vendor is not currently listed. Their subscription has expired. / ይህ አቅራቢ አሁን አልተዘረዘረም።',
                    ),
                  ),
                ),
              ],
              if (vendor.photoUrls.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'Portfolio photos / የስራ ፎቶዎች',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 100,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: vendor.photoUrls.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder:
                        (_, i) => ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            vendor.photoUrls[i],
                            width: 100,
                            height: 100,
                            fit: BoxFit.cover,
                            errorBuilder:
                                (_, __, ___) => const Icon(Icons.broken_image),
                          ),
                        ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.vendorServices,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (canManage)
                    TextButton.icon(
                      onPressed:
                          action.isLoading
                              ? null
                              : () => _showAddServiceSheet(
                                context,
                                ref,
                                vendorId,
                                l10n,
                              ),
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(l10n.vendorAddService),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              servicesAsync.when(
                loading:
                    () => const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                error: (_, __) => Text(l10n.marketplaceLoadError),
                data: (services) {
                  if (services.isEmpty) {
                    return Text(
                      l10n.vendorNoServices,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    );
                  }
                  return Column(
                    children:
                        services
                            .map(
                              (s) => _ServiceTile(
                                service: s,
                                currency: currency,
                                canManage: canManage,
                                onDelete:
                                    action.isLoading
                                        ? null
                                        : () => ref
                                            .read(
                                              vendorProfileControllerProvider
                                                  .notifier,
                                            )
                                            .deleteService(
                                              vendorId: vendorId,
                                              serviceId: s.id,
                                            ),
                              ),
                            )
                            .toList(),
                  );
                },
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.vendorPackages,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (canManage)
                    TextButton.icon(
                      onPressed:
                          action.isLoading
                              ? null
                              : () => _showAddPackageSheet(
                                context,
                                ref,
                                vendorId,
                                l10n,
                              ),
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(l10n.vendorAddPackage),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              packagesAsync.when(
                loading:
                    () => const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                error: (_, __) => Text(l10n.marketplaceLoadError),
                data: (packages) {
                  if (packages.isEmpty) {
                    return Text(
                      l10n.vendorNoPackages,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    );
                  }
                  return Column(
                    children:
                        packages
                            .map(
                              (p) => _PackageTile(
                                package: p,
                                currency: currency,
                                canManage: canManage,
                                onDelete:
                                    action.isLoading
                                        ? null
                                        : () => ref
                                            .read(
                                              vendorProfileControllerProvider
                                                  .notifier,
                                            )
                                            .deletePackage(
                                              vendorId: vendorId,
                                              packageId: p.id,
                                            ),
                              ),
                            )
                            .toList(),
                  );
                },
              ),
              const SizedBox(height: 24),
              // Couples book vendors — owners/vendors must not enter couple wedding flow.
              // Expired (unlisted) vendors cannot be booked.
              if (!canManage &&
                  vendor.isListed &&
                  ref.watch(currentUserProvider)?.role != UserRole.vendor)
                if (hasSettledBooking)
                  FilledButton.icon(
                    onPressed: null,
                    icon: const Icon(Icons.check),
                    label: Text(l10n.bookingBooked),
                  )
                else if (hasPendingBooking)
                  FilledButton.icon(
                    onPressed: null,
                    icon: const Icon(Icons.schedule),
                    label: Text(l10n.bookingRequestSent),
                  )
                else
                  FilledButton.icon(
                    onPressed:
                        () => context.pushNamed(
                          'createBooking',
                          pathParameters: {'vendorId': vendorId},
                        ),
                    icon: const Icon(Icons.event_available),
                    label: Text(l10n.bookingRequest),
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.vendor,
    required this.l10n,
    required this.theme,
    required this.currency,
    required this.showContact,
    required this.showContactHint,
  });

  final Vendor vendor;
  final AppLocalizations l10n;
  final ThemeData theme;
  final NumberFormat currency;
  final bool showContact;
  final bool showContactHint;

  @override
  Widget build(BuildContext context) {
    String? priceText;
    if (vendor.minPriceEtb != null && vendor.maxPriceEtb != null) {
      priceText =
          '${currency.format(vendor.minPriceEtb)} – ${currency.format(vendor.maxPriceEtb)}';
    } else if (vendor.minPriceEtb != null) {
      priceText =
          '${l10n.marketplaceFromPrice} ${currency.format(vendor.minPriceEtb)}';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    vendor.businessName,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (vendor.isVerified)
                  Icon(Icons.verified, color: theme.colorScheme.primary),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              vendor.religion == null
                  ? _categoryLabel(l10n, vendor.category)
                  : '${_categoryLabel(l10n, vendor.category)} · '
                      '${_religionLabel(l10n, vendor.religion!)}',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            if (vendor.description != null &&
                vendor.description!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(vendor.description!),
            ],
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: const Icon(Icons.location_city_outlined),
              title: Text(vendor.city),
              subtitle: vendor.address != null ? Text(vendor.address!) : null,
            ),
            if (priceText != null)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: const Icon(Icons.payments_outlined),
                title: Text(priceText),
              ),
            if (vendor.rating != null)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: const Icon(Icons.star_outline),
                title: Text(
                  '★ ${vendor.rating!.toStringAsFixed(1)} (${vendor.reviewCount} ${l10n.vendorReviews})',
                ),
              ),
            if (showContact && vendor.phone != null && vendor.phone!.isNotEmpty)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: const Icon(Icons.phone_outlined),
                title: Text(vendor.phone!),
              ),
            if (showContact && vendor.email != null && vendor.email!.isNotEmpty)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: const Icon(Icons.email_outlined),
                title: Text(vendor.email!),
              ),
            if (showContactHint)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: const Icon(Icons.lock_outlined),
                title: Text(l10n.vendorContactAfterBooking),
              ),
            // Public social links: every couple sees them, with or
            // without a booking, the way a public page is seen.
            if (vendor.tiktokUrl != null && vendor.tiktokUrl!.isNotEmpty)
              _SocialRow(label: 'TikTok', url: vendor.tiktokUrl!),
            if (vendor.instagramUrl != null && vendor.instagramUrl!.isNotEmpty)
              _SocialRow(label: 'Instagram', url: vendor.instagramUrl!),
            if (vendor.facebookUrl != null && vendor.facebookUrl!.isNotEmpty)
              _SocialRow(label: 'Facebook', url: vendor.facebookUrl!),
          ],
        ),
      ),
    );
  }
}

/// One public social link row. Tapping it hands the link to the
/// phone, which opens the TikTok / Instagram / Facebook app when
/// it is installed, or the browser when it is not. The link text
/// stays selectable, so a couple can still copy it by hand.
class _SocialRow extends StatelessWidget {
  const _SocialRow({required this.label, required this.url});

  final String label;
  final String url;

  Future<void> _openLink(BuildContext context) async {
    final text = url.trim();
    final withScheme =
        text.startsWith(RegExp(r'https?://', caseSensitive: false))
            ? text
            : 'https://$text';
    final uri = Uri.tryParse(withScheme);
    if (uri == null) return;
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      await Clipboard.setData(ClipboardData(text: text));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context).errorGeneric)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: const Icon(Icons.link_outlined),
      title: Text(label),
      subtitle: SelectableText(url),
      trailing: const Icon(Icons.open_in_new, size: 18),
      onTap: () => _openLink(context),
    );
  }
}

class _ServiceTile extends StatelessWidget {
  const _ServiceTile({
    required this.service,
    required this.currency,
    required this.canManage,
    this.onDelete,
  });

  final VendorService service;
  final NumberFormat currency;
  final bool canManage;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading:
            service.allImages.isNotEmpty
                ? ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    service.allImages.first,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                    errorBuilder:
                        (_, __, ___) => const Icon(Icons.image_not_supported),
                  ),
                )
                : const Icon(Icons.miscellaneous_services_outlined),
        title: Text(service.name),
        subtitle:
            service.description != null && service.description!.isNotEmpty
                ? Text(service.description!)
                : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (service.isFree)
              Text(
                AppLocalizations.of(context).serviceFree,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              )
            else if (service.priceEtb != null)
              Text(
                currency.format(service.priceEtb),
                style: Theme.of(context).textTheme.titleSmall,
              ),
            if (canManage)
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: onDelete,
              ),
          ],
        ),
      ),
    );
  }
}

class _PackageTile extends StatelessWidget {
  const _PackageTile({
    required this.package,
    required this.currency,
    required this.canManage,
    this.onDelete,
  });

  final VendorPackage package;
  final NumberFormat currency;
  final bool canManage;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    package.name,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  currency.format(package.priceEtb),
                  style: theme.textTheme.titleSmall,
                ),
                if (canManage)
                  IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: onDelete,
                  ),
              ],
            ),
            if (package.description != null &&
                package.description!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(package.description!),
            ],
            if (package.includedItems.isNotEmpty) ...[
              const SizedBox(height: 8),
              ...package.includedItems.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Row(
                    children: [
                      const Icon(Icons.check, size: 16),
                      const SizedBox(width: 6),
                      Expanded(child: Text(item)),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

Future<void> _showAddServiceSheet(
  BuildContext context,
  WidgetRef ref,
  String vendorId,
  AppLocalizations l10n,
) async {
  final nameCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final priceCtrl = TextEditingController();
  var isFree = false;
  final uploader = ImageUploadService();
  final picked = <XFile>[];
  final uploadedUrls = <String>[];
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
                    l10n.vendorAddService,
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Portfolio photos / የስራ ፎቶዎች',
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.vendorServiceName,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.vendorServiceDescription,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: priceCtrl,
                    enabled: !isFree,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    decoration: InputDecoration(
                      labelText: l10n.vendorServicePrice,
                      suffixText: 'ETB',
                    ),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.serviceFreeOption),
                    value: isFree,
                    onChanged:
                        (v) => setModal(() {
                          isFree = v;
                          if (isFree) priceCtrl.clear();
                        }),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed:
                        uploading
                            ? null
                            : () async {
                              final files = await uploader.pickMultipleImages(
                                maxImages: 6,
                              );
                              if (files.isEmpty) return;
                              setModal(() {
                                uploading = true;
                                picked
                                  ..clear()
                                  ..addAll(files);
                              });
                              try {
                                final urls = await uploader.uploadMany(
                                  files: files,
                                  folder: 'vendors/$vendorId/services',
                                );
                                setModal(() {
                                  uploadedUrls
                                    ..clear()
                                    ..addAll(urls);
                                  uploading = false;
                                });
                              } catch (e) {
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
                  if (uploadedUrls.isNotEmpty)
                    SizedBox(
                      height: 72,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: uploadedUrls.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder:
                            (_, i) => ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                uploadedUrls[i],
                                width: 72,
                                height: 72,
                                fit: BoxFit.cover,
                              ),
                            ),
                      ),
                    ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed:
                        uploading
                            ? null
                            : () async {
                              if (nameCtrl.text.trim().isEmpty) return;
                              final price = double.tryParse(
                                priceCtrl.text.trim().replaceAll(',', ''),
                              );
                              final ok = await ref
                                  .read(
                                    vendorProfileControllerProvider.notifier,
                                  )
                                  .addService(
                                    vendorId: vendorId,
                                    name: nameCtrl.text,
                                    description: descCtrl.text,
                                    priceEtb: price,
                                    isFree: isFree,
                                    imageUrls: List<String>.from(uploadedUrls),
                                  );
                              if (ctx.mounted) Navigator.pop(ctx);
                              if (ok && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(l10n.vendorServiceAdded),
                                  ),
                                );
                              }
                            },
                    child: Text(l10n.vendorSaveService),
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

Future<void> _showAddPackageSheet(
  BuildContext context,
  WidgetRef ref,
  String vendorId,
  AppLocalizations l10n,
) async {
  final nameCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final priceCtrl = TextEditingController();
  final itemsCtrl = TextEditingController();
  final uploader = ImageUploadService();
  final uploadedUrls = <String>[];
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
                    l10n.vendorAddPackage,
                    style: Theme.of(ctx).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Portfolio photos / የስራ ፎቶዎች',
                    style: Theme.of(ctx).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.vendorPackageName,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.vendorPackageDescription,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: priceCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    decoration: InputDecoration(
                      labelText: l10n.vendorPackagePrice,
                      suffixText: 'ETB',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: itemsCtrl,
                    decoration: InputDecoration(
                      labelText: l10n.vendorPackageItems,
                      hintText: l10n.vendorPackageItemsHint,
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed:
                        uploading
                            ? null
                            : () async {
                              final files = await uploader.pickMultipleImages(
                                maxImages: 6,
                              );
                              if (files.isEmpty) return;
                              setModal(() => uploading = true);
                              try {
                                final urls = await uploader.uploadMany(
                                  files: files,
                                  folder: 'vendors/$vendorId/packages',
                                );
                                setModal(() {
                                  uploadedUrls
                                    ..clear()
                                    ..addAll(urls);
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
                  if (uploadedUrls.isNotEmpty)
                    Text('${uploadedUrls.length} ${l10n.imagesSelected}'),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed:
                        uploading
                            ? null
                            : () async {
                              if (nameCtrl.text.trim().isEmpty) return;
                              final price = double.tryParse(
                                priceCtrl.text.trim().replaceAll(',', ''),
                              );
                              if (price == null || price < 0) return;
                              final items =
                                  itemsCtrl.text
                                      .split('\n')
                                      .map((e) => e.trim())
                                      .where((e) => e.isNotEmpty)
                                      .toList();
                              final ok = await ref
                                  .read(
                                    vendorProfileControllerProvider.notifier,
                                  )
                                  .addPackage(
                                    vendorId: vendorId,
                                    name: nameCtrl.text,
                                    description: descCtrl.text,
                                    priceEtb: price,
                                    includedItems: items,
                                    imageUrls: List<String>.from(uploadedUrls),
                                  );
                              if (ctx.mounted) Navigator.pop(ctx);
                              if (ok && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(l10n.vendorPackageAdded),
                                  ),
                                );
                              }
                            },
                    child: Text(l10n.vendorSavePackage),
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

String _religionLabel(AppLocalizations l10n, Religion r) {
  switch (r) {
    case Religion.orthodox:
      return l10n.religionOrthodox;
    case Religion.protestant:
      return l10n.religionProtestant;
    case Religion.islamic:
      return l10n.religionIslamic;
    case Religion.other:
      return l10n.religionOther;
  }
}

String _categoryLabel(AppLocalizations l10n, VendorCategory c) {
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
