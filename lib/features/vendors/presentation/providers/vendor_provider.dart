import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/models/user_role.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../wedding/domain/models/religion.dart';
import '../../../wedding/presentation/providers/wedding_provider.dart';
import '../../data/repositories/firestore_vendor_repository.dart';
import '../../domain/models/vendor.dart';
import '../../domain/models/vendor_category.dart';
import '../../domain/models/vendor_package.dart';
import '../../domain/models/vendor_service.dart';
import '../../domain/repositories/vendor_repository.dart';

final vendorRepositoryProvider = Provider<VendorRepository>((ref) {
  return FirestoreVendorRepository();
});

class MarketplaceFilterNotifier extends Notifier<VendorFilters> {
  @override
  VendorFilters build() {
    final wedding = ref.watch(currentWeddingProvider).valueOrNull;
    return VendorFilters(city: wedding?.city);
  }

  void setCategory(VendorCategory? category) {
    state = state.copyWith(category: category, clearCategory: category == null);
  }

  void setCity(String? city) {
    state = state.copyWith(city: city, clearCity: city == null || city.isEmpty);
  }

  void setSearch(String? query) {
    state = state.copyWith(
      searchQuery: query,
      clearSearch: query == null || query.trim().isEmpty,
    );
  }

  void clearAll() {
    state = const VendorFilters();
  }
}

final marketplaceFilterProvider =
    NotifierProvider<MarketplaceFilterNotifier, VendorFilters>(
      MarketplaceFilterNotifier.new,
    );

final vendorsListProvider = FutureProvider<List<Vendor>>((ref) async {
  final filters = ref.watch(marketplaceFilterProvider);
  final repo = ref.watch(vendorRepositoryProvider);
  return repo.listVendors(filters);
});

final vendorDetailProvider = FutureProvider.family<Vendor?, String>((
  ref,
  vendorId,
) async {
  final repo = ref.watch(vendorRepositoryProvider);
  return repo.getVendorById(vendorId);
});

final vendorServicesProvider =
    FutureProvider.family<List<VendorService>, String>((ref, vendorId) async {
      final repo = ref.watch(vendorRepositoryProvider);
      return repo.getServices(vendorId);
    });

final vendorPackagesProvider =
    FutureProvider.family<List<VendorPackage>, String>((ref, vendorId) async {
      final repo = ref.watch(vendorRepositoryProvider);
      return repo.getPackages(vendorId);
    });

/// True when the signed-in vendor owns this vendor profile.
final canManageVendorProvider = Provider.family<bool, String>((ref, vendorId) {
  final user = ref.watch(currentUserProvider);
  final vendor = ref.watch(vendorDetailProvider(vendorId)).valueOrNull;
  if (user == null || vendor == null) return false;
  if (user.role != UserRole.vendor) return false;
  return vendor.ownerId != null && vendor.ownerId == user.uid;
});

enum VendorProfileActionStatus { idle, loading, success, error }

class VendorProfileActionState {
  const VendorProfileActionState({
    this.status = VendorProfileActionStatus.idle,
    this.errorMessage,
  });

  final VendorProfileActionStatus status;
  final String? errorMessage;

  bool get isLoading => status == VendorProfileActionStatus.loading;

  VendorProfileActionState copyWith({
    VendorProfileActionStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return VendorProfileActionState(
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class VendorProfileController extends Notifier<VendorProfileActionState> {
  @override
  VendorProfileActionState build() => const VendorProfileActionState();

  VendorRepository get _repo => ref.read(vendorRepositoryProvider);

  Future<bool> addService({
    required String vendorId,
    required String name,
    String? description,
    double? priceEtb,
    bool isFree = false,
    String? imageUrl,
    List<String> imageUrls = const [],
  }) async {
    state = state.copyWith(
      status: VendorProfileActionStatus.loading,
      clearError: true,
    );
    try {
      final urls = imageUrls.where((e) => e.trim().isNotEmpty).toList();
      final primary =
          imageUrl?.trim().isNotEmpty == true
              ? imageUrl!.trim()
              : (urls.isNotEmpty ? urls.first : null);
      await _repo.addService(
        VendorService(
          id: '',
          vendorId: vendorId,
          name: name.trim(),
          description:
              description?.trim().isEmpty == true ? null : description?.trim(),
          priceEtb: isFree ? null : priceEtb,
          isFree: isFree,
          imageUrl: primary,
          imageUrls: urls,
        ),
      );
      state = state.copyWith(status: VendorProfileActionStatus.success);
      ref.invalidate(vendorServicesProvider(vendorId));
      return true;
    } catch (e) {
      state = state.copyWith(
        status: VendorProfileActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> deleteService({
    required String vendorId,
    required String serviceId,
  }) async {
    state = state.copyWith(
      status: VendorProfileActionStatus.loading,
      clearError: true,
    );
    try {
      await _repo.deleteService(vendorId, serviceId);
      state = state.copyWith(status: VendorProfileActionStatus.success);
      ref.invalidate(vendorServicesProvider(vendorId));
      return true;
    } catch (e) {
      state = state.copyWith(
        status: VendorProfileActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> addPackage({
    required String vendorId,
    required String name,
    String? description,
    required double priceEtb,
    List<String> includedItems = const [],
    String? imageUrl,
    List<String> imageUrls = const [],
  }) async {
    state = state.copyWith(
      status: VendorProfileActionStatus.loading,
      clearError: true,
    );
    try {
      final urls = imageUrls.where((e) => e.trim().isNotEmpty).toList();
      final primary =
          imageUrl?.trim().isNotEmpty == true
              ? imageUrl!.trim()
              : (urls.isNotEmpty ? urls.first : null);
      await _repo.addPackage(
        VendorPackage(
          id: '',
          vendorId: vendorId,
          name: name.trim(),
          description:
              description?.trim().isEmpty == true ? null : description?.trim(),
          priceEtb: priceEtb,
          includedItems: includedItems,
          imageUrl: primary,
          imageUrls: urls,
        ),
      );
      state = state.copyWith(status: VendorProfileActionStatus.success);
      ref.invalidate(vendorPackagesProvider(vendorId));
      return true;
    } catch (e) {
      state = state.copyWith(
        status: VendorProfileActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> deletePackage({
    required String vendorId,
    required String packageId,
  }) async {
    state = state.copyWith(
      status: VendorProfileActionStatus.loading,
      clearError: true,
    );
    try {
      await _repo.deletePackage(vendorId, packageId);
      state = state.copyWith(status: VendorProfileActionStatus.success);
      ref.invalidate(vendorPackagesProvider(vendorId));
      return true;
    } catch (e) {
      state = state.copyWith(
        status: VendorProfileActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }
}

final vendorProfileControllerProvider =
    NotifierProvider<VendorProfileController, VendorProfileActionState>(
      VendorProfileController.new,
    );

final ownedVendorsProvider = FutureProvider<List<Vendor>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const [];
  return ref.watch(vendorRepositoryProvider).getVendorsByOwner(user.uid);
});

enum VendorDashActionStatus { idle, loading, success, error }

class VendorDashActionState {
  const VendorDashActionState({
    this.status = VendorDashActionStatus.idle,
    this.errorMessage,
  });

  final VendorDashActionStatus status;
  final String? errorMessage;

  bool get isLoading => status == VendorDashActionStatus.loading;

  VendorDashActionState copyWith({
    VendorDashActionStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return VendorDashActionState(
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class VendorDashboardController extends Notifier<VendorDashActionState> {
  @override
  VendorDashActionState build() => const VendorDashActionState();

  Future<Vendor?> createProfile({
    required String businessName,
    required VendorCategory category,
    Religion? religion,
    required String city,
    String? description,
    String? address,
    String? phone,
    String? tiktokUrl,
    String? instagramUrl,
    String? facebookUrl,
    double? minPriceEtb,
    double? maxPriceEtb,
    List<String> photoUrls = const [],
  }) async {
    state = state.copyWith(
      status: VendorDashActionStatus.loading,
      clearError: true,
    );
    try {
      final user = ref.read(currentUserProvider);
      if (user == null) {
        state = state.copyWith(
          status: VendorDashActionStatus.error,
          errorMessage: 'auth',
        );
        return null;
      }
      final vendor = await ref
          .read(vendorRepositoryProvider)
          .createVendor(
            Vendor(
              id: '',
              businessName: businessName.trim(),
              category: category,
              religion:
                  category == VendorCategory.churchReligious ? religion : null,
              city: city,
              description:
                  description?.trim().isEmpty == true
                      ? null
                      : description?.trim(),
              address: address?.trim().isEmpty == true ? null : address?.trim(),
              phone: phone?.trim().isEmpty == true ? null : phone?.trim(),
              tiktokUrl:
                  tiktokUrl?.trim().isEmpty == true ? null : tiktokUrl?.trim(),
              instagramUrl:
                  instagramUrl?.trim().isEmpty == true
                      ? null
                      : instagramUrl?.trim(),
              facebookUrl:
                  facebookUrl?.trim().isEmpty == true
                      ? null
                      : facebookUrl?.trim(),
              minPriceEtb: minPriceEtb,
              maxPriceEtb: maxPriceEtb,
              photoUrls: photoUrls,
              ownerId: user.uid,
              isVerified: false,
            ),
          );
      state = state.copyWith(status: VendorDashActionStatus.success);
      ref.invalidate(ownedVendorsProvider);
      ref.invalidate(vendorsListProvider);
      return vendor;
    } catch (e) {
      state = state.copyWith(
        status: VendorDashActionStatus.error,
        errorMessage: e.toString(),
      );
      return null;
    }
  }

  Future<bool> updateProfile(Vendor vendor) async {
    state = state.copyWith(
      status: VendorDashActionStatus.loading,
      clearError: true,
    );
    try {
      await ref.read(vendorRepositoryProvider).updateVendor(vendor);
      state = state.copyWith(status: VendorDashActionStatus.success);
      ref.invalidate(ownedVendorsProvider);
      ref.invalidate(vendorsListProvider);
      ref.invalidate(vendorDetailProvider(vendor.id));
      return true;
    } catch (e) {
      state = state.copyWith(
        status: VendorDashActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> deleteProfile(String vendorId) async {
    state = state.copyWith(
      status: VendorDashActionStatus.loading,
      clearError: true,
    );
    try {
      await ref.read(vendorRepositoryProvider).deleteVendor(vendorId);
      state = state.copyWith(status: VendorDashActionStatus.success);
      ref.invalidate(ownedVendorsProvider);
      ref.invalidate(vendorsListProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: VendorDashActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }
}

final vendorDashboardControllerProvider =
    NotifierProvider<VendorDashboardController, VendorDashActionState>(
      VendorDashboardController.new,
    );
