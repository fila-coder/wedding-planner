import '../models/guest.dart';

abstract class GuestRepository {
  Future<List<Guest>> getGuests(String weddingId);

  Future<Guest> addGuest(Guest guest);

  /// Create or replace the guest row for one general-invitation answer,
  /// keyed by responder name, so a second answer from the same person
  /// updates the same row instead of adding a duplicate.
  Future<Guest> upsertGeneralGuest(Guest guest);

  Future<void> updateGuest(Guest guest);

  Future<void> deleteGuest({
    required String weddingId,
    required String guestId,
  });
}
