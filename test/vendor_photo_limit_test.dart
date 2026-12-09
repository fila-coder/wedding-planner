import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_planner_ethiopia/features/vendors/domain/models/vendor.dart';
import 'package:wedding_planner_ethiopia/features/vendors/domain/models/vendor_category.dart';

void main() {
  test('vendor photos cap at 3 and keep the first photos', () {
    expect(Vendor.maxPhotos, 3);
    expect(
      Vendor.cappedPhotoUrls(['a', 'b'], ['c', 'd']),
      ['a', 'b', 'c'],
    );
    expect(
      Vendor.cappedPhotoUrls(['a', 'b', 'c'], ['d']),
      ['a', 'b', 'c'],
    );
    expect(Vendor.cappedPhotoUrls([], ['a']), ['a']);
    expect(Vendor.cappedPhotoUrls(['a'], []), ['a']);
  });

  test('a vendor with no photos round-trips through toMap/fromMap', () {
    const vendor = Vendor(
      id: 'v1',
      businessName: 'Sewit Decore',
      category: VendorCategory.decorations,
      city: 'Addis Ababa',
    );
    final restored = Vendor.fromMap('v1', vendor.toMap());
    expect(restored.photoUrls, isEmpty);
    expect(restored.businessName, 'Sewit Decore');
  });
}
