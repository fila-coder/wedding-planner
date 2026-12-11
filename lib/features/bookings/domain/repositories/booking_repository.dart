import '../models/agreement_status.dart';
import '../models/booking.dart';
import '../models/booking_status.dart';

abstract class BookingRepository {
  Future<Booking> createBooking(Booking booking);

  Future<List<Booking>> getBookingsForCouple(String coupleId);

  Future<List<Booking>> getBookingsForVendor(String vendorId);

  Future<Booking?> getBookingById(String bookingId);

  /// Sets the price the couple and vendor agreed after talking.
  /// Only the agreed price (plus the timestamp) may change.
  Future<void> updateAgreedPrice({
    required String bookingId,
    required double agreedPriceEtb,
  });

  Future<void> updateBookingStatus({
    required String bookingId,
    required BookingStatus status,
    String? vendorMessage,
  });

  /// Sets the couple's agreed / not-agreed choice after the visit.
  /// Only the agreement choice (plus the timestamp) may change.
  Future<void> updateAgreementStatus({
    required String bookingId,
    required AgreementStatus agreementStatus,
  });
}
