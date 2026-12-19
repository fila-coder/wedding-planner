import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../auth/domain/models/app_user.dart';
import '../../../auth/domain/models/user_role.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../subscriptions/presentation/widgets/pending_subscriptions_section.dart';
import '../../../vendors/domain/models/vendor.dart';
import '../../../vendors/domain/models/vendor_category.dart';
import '../../domain/models/content_report.dart';
import '../providers/admin_provider.dart';
import 'package:wedding_planner_ethiopia/l10n/app_localizations.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final isAdmin = ref.watch(isAdminProvider);
    final statsAsync = ref.watch(platformStatsProvider);
    final usersAsync = ref.watch(adminUsersProvider);
    final vendorsAsync = ref.watch(adminVendorsProvider);
    final action = ref.watch(adminControllerProvider);
    final currency = NumberFormat.currency(
      locale: 'en_ET',
      symbol: 'ETB ',
      decimalDigits: 0,
    );

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.adminDashboardTitle)),
        body: Center(
          child: FilledButton(
            onPressed: () => context.goNamed('login'),
            child: Text(l10n.loginTitle),
          ),
        ),
      );
    }

    if (!isAdmin) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.adminDashboardTitle)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              l10n.adminOnly,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.adminDashboardTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(platformStatsProvider);
              ref.invalidate(adminUsersProvider);
              ref.invalidate(adminVendorsProvider);
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.pushNamed('settings'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(
            l10n.adminPlatformStats,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          statsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => Text(l10n.adminStatsError),
            data:
                (s) => Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Wrap(
                      spacing: 16,
                      runSpacing: 12,
                      children: [
                        _Stat(l10n.adminStatUsers, '${s.userCount}'),
                        _Stat(l10n.adminStatCouples, '${s.coupleCount}'),
                        _Stat(
                          l10n.adminStatVendorUsers,
                          '${s.vendorUserCount}',
                        ),
                        _Stat(
                          l10n.adminStatVendorProfiles,
                          '${s.vendorProfileCount}',
                        ),
                        _Stat(
                          l10n.adminStatVerified,
                          '${s.verifiedVendorCount}',
                        ),
                        _Stat(l10n.adminStatBookings, '${s.bookingCount}'),
                        _Stat(
                          l10n.adminStatPendingBookings,
                          '${s.pendingBookingCount}',
                        ),
                        _Stat(
                          l10n.adminStatPayments,
                          '${s.completedPaymentCount}',
                        ),
                        _Stat(
                          l10n.adminStatEarnings,
                          currency.format(s.platformEarningsEtb),
                        ),
                      ],
                    ),
                  ),
                ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.adminCommissionConfig,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          _CommissionEditor(l10n: l10n, isLoading: action.isLoading),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.payments_outlined),
              title: Text(l10n.paymentsTitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.pushNamed('adminPayments'),
            ),
          ),
          const SizedBox(height: 16),
          const PendingSubscriptionsSection(),
          const SizedBox(height: 16),
          Text(
            l10n.adminVendorsSection,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          vendorsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => Text(l10n.marketplaceLoadError),
            data: (vendors) {
              if (vendors.isEmpty) {
                return Text(l10n.adminNoVendors);
              }
              return Column(
                children:
                    vendors
                        .map(
                          (v) => _VendorAdminTile(
                            vendor: v,
                            l10n: l10n,
                            isLoading: action.isLoading,
                            onToggleVerify: () {
                              ref
                                  .read(adminControllerProvider.notifier)
                                  .setVendorVerified(
                                    vendorId: v.id,
                                    isVerified: !v.isVerified,
                                  );
                            },
                            onOpen:
                                () => context.pushNamed(
                                  'vendorDetail',
                                  pathParameters: {'vendorId': v.id},
                                ),
                          ),
                        )
                        .toList(),
              );
            },
          ),
          const SizedBox(height: 16),
          Text(
            l10n.adminUsersSection,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          usersAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => Text(l10n.adminUsersError),
            data: (users) {
              if (users.isEmpty) {
                return Text(l10n.adminNoUsers);
              }
              return Column(
                children:
                    users
                        .map(
                          (u) => _UserAdminTile(
                            user: u,
                            l10n: l10n,
                            isLoading: action.isLoading,
                            onRoleChanged: (role) {
                              ref
                                  .read(adminControllerProvider.notifier)
                                  .updateUserRole(uid: u.uid, role: role);
                            },
                          ),
                        )
                        .toList(),
              );
            },
          ),
          const SizedBox(height: 16),
          Text(
            l10n.adminTemplatesSection,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          _TemplatesSection(l10n: l10n, isLoading: action.isLoading),
          const SizedBox(height: 16),
          Text(
            l10n.adminReportsSection,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          _ReportsSection(l10n: l10n, isLoading: action.isLoading),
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
    return SizedBox(
      width: 110,
      child: Column(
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
      ),
    );
  }
}

class _VendorAdminTile extends StatelessWidget {
  const _VendorAdminTile({
    required this.vendor,
    required this.l10n,
    required this.isLoading,
    required this.onToggleVerify,
    required this.onOpen,
  });

  final Vendor vendor;
  final AppLocalizations l10n;
  final bool isLoading;
  final VoidCallback onToggleVerify;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(vendor.businessName),
        subtitle: Text(
          '${_cat(l10n, vendor.category)} · ${vendor.city} · '
          '${vendor.isVerified ? l10n.adminVerified : l10n.adminUnverified}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip:
                  vendor.isVerified
                      ? l10n.adminUnverifyVendor
                      : l10n.adminVerifyVendor,
              onPressed: isLoading ? null : onToggleVerify,
              icon: Icon(
                vendor.isVerified ? Icons.verified : Icons.verified_outlined,
                color:
                    vendor.isVerified
                        ? Theme.of(context).colorScheme.primary
                        : null,
              ),
            ),
            IconButton(icon: const Icon(Icons.open_in_new), onPressed: onOpen),
          ],
        ),
      ),
    );
  }
}

class _UserAdminTile extends StatelessWidget {
  const _UserAdminTile({
    required this.user,
    required this.l10n,
    required this.isLoading,
    required this.onRoleChanged,
  });

  final AppUser user;
  final AppLocalizations l10n;
  final bool isLoading;
  final void Function(UserRole role) onRoleChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(user.displayName ?? user.email),
        subtitle: Text(user.email),
        trailing: DropdownButton<UserRole>(
          value: user.role,
          underline: const SizedBox.shrink(),
          onChanged:
              isLoading
                  ? null
                  : (role) {
                    if (role != null) onRoleChanged(role);
                  },
          items:
              UserRole.values
                  .map(
                    (r) => DropdownMenuItem(
                      value: r,
                      child: Text(_roleLabel(l10n, r)),
                    ),
                  )
                  .toList(),
        ),
      ),
    );
  }
}

String _roleLabel(AppLocalizations l10n, UserRole r) {
  switch (r) {
    case UserRole.couple:
      return l10n.roleCouple;
    case UserRole.vendor:
      return l10n.roleVendor;
    case UserRole.admin:
      return l10n.roleAdmin;
  }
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

class _CommissionEditor extends ConsumerStatefulWidget {
  const _CommissionEditor({required this.l10n, required this.isLoading});

  final AppLocalizations l10n;
  final bool isLoading;

  @override
  ConsumerState<_CommissionEditor> createState() => _CommissionEditorState();
}

class _CommissionEditorState extends ConsumerState<_CommissionEditor> {
  final _coupleCtrl = TextEditingController();
  final _vendorCtrl = TextEditingController();
  bool _seeded = false;

  @override
  void dispose() {
    _coupleCtrl.dispose();
    _vendorCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final configAsync = ref.watch(platformConfigProvider);
    return configAsync.when(
      loading:
          () => const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
      error:
          (_, __) =>
              Card(child: ListTile(title: Text(widget.l10n.adminStatsError))),
      data: (config) {
        if (!_seeded) {
          _coupleCtrl.text = (config.coupleCommissionRate * 100)
              .toStringAsFixed(1);
          _vendorCtrl.text = (config.vendorCommissionRate * 100)
              .toStringAsFixed(1);
          _seeded = true;
        }
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  controller: _coupleCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: widget.l10n.adminCoupleCommissionPercent,
                    suffixText: '%',
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _vendorCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: widget.l10n.adminVendorCommissionPercent,
                    suffixText: '%',
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(
                    onPressed:
                        widget.isLoading
                            ? null
                            : () async {
                              final c =
                                  double.tryParse(
                                    _coupleCtrl.text.trim().replaceAll(
                                      ',',
                                      '.',
                                    ),
                                  ) ??
                                  1;
                              final v =
                                  double.tryParse(
                                    _vendorCtrl.text.trim().replaceAll(
                                      ',',
                                      '.',
                                    ),
                                  ) ??
                                  2;
                              final ok = await ref
                                  .read(adminControllerProvider.notifier)
                                  .saveCommissionRates(
                                    couplePercent: c,
                                    vendorPercent: v,
                                  );
                              if (ok && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      widget.l10n.adminCommissionSaved,
                                    ),
                                  ),
                                );
                              }
                            },
                    child: Text(widget.l10n.adminSaveCommission),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TemplatesSection extends ConsumerWidget {
  const _TemplatesSection({required this.l10n, required this.isLoading});

  final AppLocalizations l10n;
  final bool isLoading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final templatesAsync = ref.watch(invitationTemplatesProvider(false));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed:
                isLoading ? null : () => _showTemplateSheet(context, ref, l10n),
            icon: const Icon(Icons.add),
            label: Text(l10n.adminAddTemplate),
          ),
        ),
        templatesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, __) => Text(l10n.adminStatsError),
          data: (list) {
            if (list.isEmpty) return Text(l10n.adminNoTemplates);
            return Column(
              children:
                  list
                      .map(
                        (t) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            title: Text(t.title),
                            subtitle: Text(
                              t.bodyEn.length > 80
                                  ? '${t.bodyEn.substring(0, 80)}…'
                                  : t.bodyEn,
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed:
                                  isLoading
                                      ? null
                                      : () => ref
                                          .read(
                                            adminControllerProvider.notifier,
                                          )
                                          .deleteTemplate(t.id),
                            ),
                          ),
                        ),
                      )
                      .toList(),
            );
          },
        ),
      ],
    );
  }
}

Future<void> _showTemplateSheet(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n,
) async {
  final titleCtrl = TextEditingController();
  final amCtrl = TextEditingController();
  final enCtrl = TextEditingController();
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) {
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
                l10n.adminAddTemplate,
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titleCtrl,
                decoration: InputDecoration(labelText: l10n.adminTemplateTitle),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: enCtrl,
                decoration: InputDecoration(
                  labelText: l10n.adminTemplateBodyEn,
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 8),
              TextField(
                controller: amCtrl,
                decoration: InputDecoration(
                  labelText: l10n.adminTemplateBodyAm,
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () async {
                  if (titleCtrl.text.trim().isEmpty) return;
                  await ref
                      .read(adminControllerProvider.notifier)
                      .createTemplate(
                        title: titleCtrl.text,
                        bodyAm: amCtrl.text,
                        bodyEn: enCtrl.text,
                      );
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: Text(l10n.adminSaveTemplate),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _ReportsSection extends ConsumerWidget {
  const _ReportsSection({required this.l10n, required this.isLoading});

  final AppLocalizations l10n;
  final bool isLoading;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportsAsync = ref.watch(contentReportsProvider);
    return reportsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => Text(l10n.adminStatsError),
      data: (list) {
        if (list.isEmpty) return Text(l10n.adminNoReports);
        return Column(
          children:
              list
                  .map(
                    (r) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(r.targetName ?? r.targetId),
                        subtitle: Text(
                          '${r.reason} · ${r.status.firestoreValue}',
                        ),
                        trailing: PopupMenuButton<ReportStatus>(
                          enabled: !isLoading,
                          onSelected: (s) {
                            ref
                                .read(adminControllerProvider.notifier)
                                .updateReportStatus(reportId: r.id, status: s);
                          },
                          itemBuilder:
                              (context) => [
                                PopupMenuItem(
                                  value: ReportStatus.reviewing,
                                  child: Text(l10n.adminReportReviewing),
                                ),
                                PopupMenuItem(
                                  value: ReportStatus.resolved,
                                  child: Text(l10n.adminReportResolved),
                                ),
                                PopupMenuItem(
                                  value: ReportStatus.dismissed,
                                  child: Text(l10n.adminReportDismissed),
                                ),
                              ],
                        ),
                      ),
                    ),
                  )
                  .toList(),
        );
      },
    );
  }
}
