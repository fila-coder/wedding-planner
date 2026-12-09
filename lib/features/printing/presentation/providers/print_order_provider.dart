import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/models/user_role.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../vendors/domain/models/vendor.dart';
import '../../../vendors/domain/models/vendor_category.dart';
import '../../../vendors/domain/repositories/vendor_repository.dart';
import '../../../vendors/presentation/providers/vendor_provider.dart';
import '../../../wedding/presentation/providers/wedding_provider.dart';
import '../../data/repositories/firestore_print_order_repository.dart';
import '../../domain/models/print_order.dart';
import '../../domain/models/print_order_status.dart';
import '../../domain/repositories/print_order_repository.dart';

final printOrderRepositoryProvider = Provider<PrintOrderRepository>((ref) {
  return FirestorePrintOrderRepository();
});

final couplePrintOrdersProvider = FutureProvider<List<PrintOrder>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const [];
  return ref.watch(printOrderRepositoryProvider).getOrdersForCouple(user.uid);
});

final vendorPrintOrdersProvider = FutureProvider<List<PrintOrder>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null || user.role != UserRole.vendor) return const [];
  final owned =
      await ref.watch(vendorRepositoryProvider).getVendorsByOwner(user.uid);
  final repo = ref.watch(printOrderRepositoryProvider);
  final all = <PrintOrder>[];
  for (final v in owned) {
    all.addAll(await repo.getOrdersForVendor(v.id));
  }
  all.sort((a, b) => (b.createdAt ?? DateTime(0))
      .compareTo(a.createdAt ?? DateTime(0)));
  return all;
});

final invitationPrintingVendorsProvider =
    FutureProvider<List<Vendor>>((ref) async {
  return ref.watch(vendorRepositoryProvider).listVendors(
        const VendorFilters(category: VendorCategory.invitationPrinting),
      );
});

enum PrintActionStatus { idle, loading, success, error }

class PrintActionState {
  const PrintActionState({
    this.status = PrintActionStatus.idle,
    this.errorMessage,
  });

  final PrintActionStatus status;
  final String? errorMessage;

  bool get isLoading => status == PrintActionStatus.loading;

  PrintActionState copyWith({
    PrintActionStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PrintActionState(
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class PrintOrderController extends Notifier<PrintActionState> {
  @override
  PrintActionState build() => const PrintActionState();

  PrintOrderRepository get _repo => ref.read(printOrderRepositoryProvider);

  Future<bool> createOrder({
    required String vendorId,
    required String vendorName,
    required int quantity,
    String? templateId,
    String? templateTitle,
    String? notes,
    double? estimatedPriceEtb,
  }) async {
    state = state.copyWith(status: PrintActionStatus.loading, clearError: true);
    try {
      final user = ref.read(currentUserProvider);
      final wedding = await ref.read(currentWeddingProvider.future);
      if (user == null || wedding == null || quantity <= 0) {
        state = state.copyWith(
          status: PrintActionStatus.error,
          errorMessage: 'invalid',
        );
        return false;
      }
      await _repo.createOrder(
        PrintOrder(
          id: '',
          weddingId: wedding.id,
          coupleId: user.uid,
          vendorId: vendorId,
          vendorName: vendorName,
          quantity: quantity,
          status: PrintOrderStatus.requested,
          templateId: templateId,
          templateTitle: templateTitle,
          notes: notes,
          estimatedPriceEtb: estimatedPriceEtb,
        ),
      );
      state = state.copyWith(status: PrintActionStatus.success);
      ref.invalidate(couplePrintOrdersProvider);
      ref.invalidate(vendorPrintOrdersProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: PrintActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> updateStatus({
    required String orderId,
    required PrintOrderStatus status,
  }) async {
    state = state.copyWith(status: PrintActionStatus.loading, clearError: true);
    try {
      await _repo.updateStatus(orderId: orderId, status: status);
      state = state.copyWith(status: PrintActionStatus.success);
      ref.invalidate(couplePrintOrdersProvider);
      ref.invalidate(vendorPrintOrdersProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: PrintActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }
}

final printOrderControllerProvider =
    NotifierProvider<PrintOrderController, PrintActionState>(
  PrintOrderController.new,
);
