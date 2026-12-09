import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/models/app_user.dart';
import '../../../auth/domain/models/user_role.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../payments/domain/models/commission_config.dart';
import '../../../payments/presentation/providers/payment_provider.dart';
import '../../../vendors/domain/models/vendor.dart';
import '../../../vendors/domain/repositories/vendor_repository.dart';
import '../../../vendors/presentation/providers/vendor_provider.dart';
import '../../data/repositories/firestore_admin_repository.dart';
import '../../domain/models/content_report.dart';
import '../../domain/models/invitation_template.dart';
import '../../domain/models/platform_config.dart';
import '../../domain/models/platform_stats.dart';
import '../../domain/repositories/admin_repository.dart';

final adminRepositoryProvider = Provider<AdminRepository>((ref) {
  return FirestoreAdminRepository();
});

final isAdminProvider = Provider<bool>((ref) {
  final user = ref.watch(currentUserProvider);
  return user?.role == UserRole.admin;
});

final platformStatsProvider = FutureProvider<PlatformStats>((ref) async {
  return ref.watch(adminRepositoryProvider).getPlatformStats();
});

final adminUsersProvider = FutureProvider<List<AppUser>>((ref) async {
  return ref.watch(adminRepositoryProvider).listUsers();
});

final adminVendorsProvider = FutureProvider<List<Vendor>>((ref) async {
  return ref.watch(vendorRepositoryProvider).listVendors(
        const VendorFilters(includeUnlisted: true),
      );
});

final platformConfigProvider = FutureProvider<PlatformConfig>((ref) async {
  return ref.watch(adminRepositoryProvider).getPlatformConfig();
});

final invitationTemplatesProvider =
    FutureProvider.family<List<InvitationTemplate>, bool>((ref, activeOnly) async {
  return ref
      .watch(adminRepositoryProvider)
      .listInvitationTemplates(activeOnly: activeOnly);
});

final contentReportsProvider = FutureProvider<List<ContentReport>>((ref) async {
  return ref.watch(adminRepositoryProvider).listReports();
});

enum AdminActionStatus { idle, loading, success, error }

class AdminActionState {
  const AdminActionState({
    this.status = AdminActionStatus.idle,
    this.errorMessage,
  });

  final AdminActionStatus status;
  final String? errorMessage;

  bool get isLoading => status == AdminActionStatus.loading;

  AdminActionState copyWith({
    AdminActionStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AdminActionState(
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AdminController extends Notifier<AdminActionState> {
  @override
  AdminActionState build() => const AdminActionState();

  bool get _isAdmin {
    final user = ref.read(currentUserProvider);
    return user?.role == UserRole.admin;
  }

  AdminRepository get _repo => ref.read(adminRepositoryProvider);

  Future<bool> setVendorVerified({
    required String vendorId,
    required bool isVerified,
  }) async {
    if (!_isAdmin) return false;
    state = state.copyWith(status: AdminActionStatus.loading, clearError: true);
    try {
      await ref.read(vendorRepositoryProvider).setVendorVerified(
            vendorId: vendorId,
            isVerified: isVerified,
          );
      state = state.copyWith(status: AdminActionStatus.success);
      ref.invalidate(adminVendorsProvider);
      ref.invalidate(vendorsListProvider);
      ref.invalidate(platformStatsProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: AdminActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> updateUserRole({
    required String uid,
    required UserRole role,
  }) async {
    if (!_isAdmin) return false;
    state = state.copyWith(status: AdminActionStatus.loading, clearError: true);
    try {
      await _repo.updateUserRole(uid: uid, role: role);
      state = state.copyWith(status: AdminActionStatus.success);
      ref.invalidate(adminUsersProvider);
      ref.invalidate(platformStatsProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: AdminActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> saveCommissionRates({
    required double couplePercent,
    required double vendorPercent,
  }) async {
    if (!_isAdmin) return false;
    state = state.copyWith(status: AdminActionStatus.loading, clearError: true);
    try {
      final config = PlatformConfig(
        coupleCommissionRate: couplePercent / 100.0,
        vendorCommissionRate: vendorPercent / 100.0,
      );
      await _repo.savePlatformConfig(config);
      state = state.copyWith(status: AdminActionStatus.success);
      ref.invalidate(platformConfigProvider);
      ref.invalidate(commissionConfigProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: AdminActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> createTemplate({
    required String title,
    required String bodyAm,
    required String bodyEn,
  }) async {
    if (!_isAdmin) return false;
    state = state.copyWith(status: AdminActionStatus.loading, clearError: true);
    try {
      await _repo.createInvitationTemplate(
        InvitationTemplate(
          id: '',
          title: title.trim(),
          bodyAm: bodyAm.trim(),
          bodyEn: bodyEn.trim(),
        ),
      );
      state = state.copyWith(status: AdminActionStatus.success);
      ref.invalidate(invitationTemplatesProvider(false));
      ref.invalidate(invitationTemplatesProvider(true));
      return true;
    } catch (e) {
      state = state.copyWith(
        status: AdminActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> deleteTemplate(String id) async {
    if (!_isAdmin) return false;
    try {
      await _repo.deleteInvitationTemplate(id);
      ref.invalidate(invitationTemplatesProvider(false));
      ref.invalidate(invitationTemplatesProvider(true));
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> updateReportStatus({
    required String reportId,
    required ReportStatus status,
  }) async {
    if (!_isAdmin) return false;
    try {
      await _repo.updateReportStatus(reportId: reportId, status: status);
      ref.invalidate(contentReportsProvider);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> reportVendor({
    required String vendorId,
    required String vendorName,
    required String reason,
    String? details,
  }) async {
    final user = ref.read(currentUserProvider);
    if (user == null) return false;
    try {
      await _repo.createReport(
        ContentReport(
          id: '',
          reporterId: user.uid,
          targetType: ReportTargetType.vendor,
          targetId: vendorId,
          targetName: vendorName,
          reason: reason,
          details: details,
          status: ReportStatus.open,
        ),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  CommissionConfig get commissionConfig =>
      ref.read(commissionConfigSyncProvider);
}

final adminControllerProvider =
    NotifierProvider<AdminController, AdminActionState>(AdminController.new);
