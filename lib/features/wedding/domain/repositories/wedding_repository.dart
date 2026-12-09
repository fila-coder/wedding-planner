import '../models/wedding.dart';

/// Abstract wedding repository.
abstract class WeddingRepository {
  /// Create a new wedding profile for the given owner.
  Future<Wedding> createWedding(Wedding wedding);

  /// Get the primary wedding for a user (owner).
  Future<Wedding?> getWeddingForOwner(String ownerId);

  /// Stream the wedding document by id.
  Stream<Wedding?> watchWedding(String weddingId);
}
