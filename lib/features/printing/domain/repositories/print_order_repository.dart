import '../models/print_order.dart';
import '../models/print_order_status.dart';

abstract class PrintOrderRepository {
  Future<List<PrintOrder>> getOrdersForCouple(String coupleId);

  Future<List<PrintOrder>> getOrdersForVendor(String vendorId);

  Future<PrintOrder> createOrder(PrintOrder order);

  Future<void> updateStatus({
    required String orderId,
    required PrintOrderStatus status,
  });
}
