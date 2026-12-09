import '../models/payment.dart';
import '../models/payment_status.dart';

abstract class PaymentRepository {
  Future<List<Payment>> getPaymentsForCouple(String coupleId);

  Future<List<Payment>> getPaymentsForVendor(String vendorId);

  Future<List<Payment>> getPaymentsForWedding(String weddingId);

  Future<Payment> createPayment(Payment payment);

  Future<void> updateStatus({
    required String paymentId,
    required PaymentStatus status,
  });

  /// Admin only: every payment, newest first.
  Future<List<Payment>> getAllPayments({int limit = 100});

  /// Admin only: correct a record. Only the editable fields are
  /// written; ids, dates, and who recorded it are never changed.
  Future<void> updatePayment(Payment payment);

  /// Admin only: remove a wrong record for good.
  Future<void> deletePayment(String paymentId);
}
