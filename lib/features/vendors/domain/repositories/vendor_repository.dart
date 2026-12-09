import '../models/vendor.dart';
import '../models/vendor_category.dart';
import '../models/vendor_package.dart';
import '../models/vendor_service.dart';

/// Filters for marketplace listing.
class VendorFilters {
  const VendorFilters({
    this.category,
    this.city,
    this.searchQuery,
    this.includeUnlisted = false,
  });

  final VendorCategory? category;
  final String? city;
  final String? searchQuery;

  /// Admin/owner views pass true to see expired vendors too.
  /// The marketplace (default false) shows only listed vendors.
  final bool includeUnlisted;

  VendorFilters copyWith({
    VendorCategory? category,
    String? city,
    String? searchQuery,
    bool clearCategory = false,
    bool clearCity = false,
    bool clearSearch = false,
    bool? includeUnlisted,
  }) {
    return VendorFilters(
      category: clearCategory ? null : (category ?? this.category),
      city: clearCity ? null : (city ?? this.city),
      searchQuery: clearSearch ? null : (searchQuery ?? this.searchQuery),
      includeUnlisted: includeUnlisted ?? this.includeUnlisted,
    );
  }
}

abstract class VendorRepository {
  Future<List<Vendor>> listVendors(VendorFilters filters);

  Future<Vendor?> getVendorById(String vendorId);

  Future<List<VendorService>> getServices(String vendorId);

  Future<List<VendorPackage>> getPackages(String vendorId);

  Future<VendorService> addService(VendorService service);

  Future<void> deleteService(String vendorId, String serviceId);

  Future<VendorPackage> addPackage(VendorPackage package);

  Future<void> deletePackage(String vendorId, String packageId);

  /// Create a new vendor profile owned by a user.
  Future<Vendor> createVendor(Vendor vendor);

  Future<void> updateVendor(Vendor vendor);

  Future<void> deleteVendor(String vendorId);

  Future<List<Vendor>> getVendorsByOwner(String ownerId);

  Future<void> setVendorVerified({
    required String vendorId,
    required bool isVerified,
  });
}


