import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/ethiopian_cities.dart';
import '../../../wedding/domain/models/religion.dart';
import '../../../wedding/domain/models/wedding_type.dart';
import '../../../wedding/presentation/providers/wedding_provider.dart';
import '../../domain/models/vendor.dart';
import '../../domain/models/vendor_category.dart';
import '../providers/vendor_provider.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

/// Vendor marketplace — browse and filter vendors.
class MarketplaceScreen extends ConsumerStatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  ConsumerState<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends ConsumerState<MarketplaceScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final filters = ref.watch(marketplaceFilterProvider);
    final vendorsAsync = ref.watch(vendorsListProvider);
    final wedding = ref.watch(currentWeddingProvider).valueOrNull;
    final currency = NumberFormat.currency(
      locale: 'en_ET',
      symbol: 'ETB ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.marketplaceTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.invalidate(vendorsListProvider),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: l10n.marketplaceSearchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon:
                    _searchController.text.isNotEmpty
                        ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            ref
                                .read(marketplaceFilterProvider.notifier)
                                .setSearch(null);
                            setState(() {});
                          },
                        )
                        : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              textInputAction: TextInputAction.search,
              onChanged: (v) {
                setState(() {});
                ref.read(marketplaceFilterProvider.notifier).setSearch(v);
              },
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    label: Text(l10n.marketplaceAllCategories),
                    selected: filters.category == null,
                    onSelected: (_) {
                      ref
                          .read(marketplaceFilterProvider.notifier)
                          .setCategory(null);
                    },
                  ),
                ),
                ...VendorCategory.all.map((c) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: FilterChip(
                      label: Text(_categoryLabel(l10n, c)),
                      selected: filters.category == c,
                      onSelected: (selected) {
                        ref
                            .read(marketplaceFilterProvider.notifier)
                            .setCategory(selected ? c : null);
                      },
                    ),
                  );
                }),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: DropdownButtonFormField<String>(
              value:
                  filters.city != null &&
                          EthiopianCities.all.contains(filters.city)
                      ? filters.city
                      : null,
              decoration: InputDecoration(
                labelText: l10n.city,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              items: [
                DropdownMenuItem(
                  value: null,
                  child: Text(l10n.marketplaceAllCities),
                ),
                ...EthiopianCities.all.map(
                  (c) => DropdownMenuItem(value: c, child: Text(c)),
                ),
              ],
              onChanged: (v) {
                ref.read(marketplaceFilterProvider.notifier).setCity(v);
              },
            ),
          ),
          Expanded(
            child: vendorsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error:
                  (_, __) => Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            l10n.marketplaceLoadError,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed:
                                () => ref.invalidate(vendorsListProvider),
                            child: Text(l10n.retry),
                          ),
                        ],
                      ),
                    ),
                  ),
              data: (allVendors) {
                // A couple with a religious wedding sees only the
                // churches/mosques of their own religion. Other
                // categories are untouched, and couples without a
                // religious wedding see every religious vendor.
                final coupleReligion =
                    wedding?.weddingType == WeddingType.churchReligious
                        ? wedding?.religion
                        : null;
                final vendors =
                    coupleReligion == null
                        ? allVendors
                        : allVendors
                            .where(
                              (v) =>
                                  v.category !=
                                      VendorCategory.churchReligious ||
                                  v.religion == coupleReligion,
                            )
                            .toList();
                if (vendors.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        l10n.marketplaceEmpty,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: vendors.length,
                  itemBuilder: (context, index) {
                    final v = vendors[index];
                    return _VendorCard(
                      vendor: v,
                      l10n: l10n,
                      currency: currency,
                      onTap:
                          () => context.pushNamed(
                            'vendorDetail',
                            pathParameters: {'vendorId': v.id},
                          ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _VendorCard extends StatelessWidget {
  const _VendorCard({
    required this.vendor,
    required this.l10n,
    required this.currency,
    required this.onTap,
  });

  final Vendor vendor;
  final AppLocalizations l10n;
  final NumberFormat currency;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    String? priceText;
    if (vendor.minPriceEtb != null && vendor.maxPriceEtb != null) {
      priceText =
          '${currency.format(vendor.minPriceEtb)} – ${currency.format(vendor.maxPriceEtb)}';
    } else if (vendor.minPriceEtb != null) {
      priceText =
          '${l10n.marketplaceFromPrice} ${currency.format(vendor.minPriceEtb)}';
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Icon(
            Icons.storefront,
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                vendor.businessName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (vendor.isVerified)
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Icon(
                  Icons.verified,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
              ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              '${_categoryLabel(l10n, vendor.category)}'
              '${vendor.religion != null ? ' · ${_religionLabel(l10n, vendor.religion!)}' : ''}'
              ' · ${vendor.city}',
              style: theme.textTheme.bodySmall,
            ),
            if (priceText != null) ...[
              const SizedBox(height: 2),
              Text(priceText, style: theme.textTheme.bodySmall),
            ],
            if (vendor.rating != null) ...[
              const SizedBox(height: 2),
              Text(
                '★ ${vendor.rating!.toStringAsFixed(1)} (${vendor.reviewCount})',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ],
        ),
        isThreeLine: true,
        onTap: onTap,
      ),
    );
  }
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
