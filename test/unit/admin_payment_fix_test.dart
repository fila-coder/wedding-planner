import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wedding_planner_ethiopia/features/auth/domain/models/app_user.dart';
import 'package:wedding_planner_ethiopia/features/auth/domain/models/user_role.dart';
import 'package:wedding_planner_ethiopia/features/auth/presentation/providers/auth_provider.dart';
import 'package:wedding_planner_ethiopia/features/payments/domain/models/commission_config.dart';
import 'package:wedding_planner_ethiopia/features/payments/domain/models/payment.dart';
import 'package:wedding_planner_ethiopia/features/payments/domain/models/payment_method.dart';
import 'package:wedding_planner_ethiopia/features/payments/domain/models/payment_status.dart';
import 'package:wedding_planner_ethiopia/features/payments/domain/repositories/payment_repository.dart';
import 'package:wedding_planner_ethiopia/features/payments/presentation/providers/payment_provider.dart';

class _MemoryPaymentRepository implements PaymentRepository {
  final Map<String, Payment> store = {};

  @override
  Future<List<Payment>> getPaymentsForCouple(String coupleId) async =>
      store.values.where((p) => p.coupleId == coupleId).toList();

  @override
  Future<List<Payment>> getPaymentsForVendor(String vendorId) async =>
      store.values.where((p) => p.vendorId == vendorId).toList();

  @override
  Future<List<Payment>> getPaymentsForWedding(String weddingId) async =>
      store.values.where((p) => p.weddingId == weddingId).toList();

  @override
  Future<Payment> createPayment(Payment payment) async {
    final saved = Payment.fromMap('p${store.length + 1}', payment.toMap());
    store[saved.id] = saved;
    return saved;
  }

  @override
  Future<void> updateStatus({
    required String paymentId,
    required PaymentStatus status,
  }) async {
    final p = store[paymentId];
    if (p != null) store[paymentId] = p.copyWith(status: status);
  }

  @override
  Future<List<Payment>> getAllPayments({int limit = 100}) async =>
      store.values.toList();

  @override
  Future<void> updatePayment(Payment payment) async {
    store[payment.id] = payment;
  }

  @override
  Future<void> deletePayment(String paymentId) async {
    store.remove(paymentId);
  }
}

Payment _payment() {
  return Payment(
    id: 'pay1',
    weddingId: 'w1',
    coupleId: 'c1',
    vendorId: 'v1',
    vendorName: 'Tsega Decor',
    status: PaymentStatus.pending,
    method: PaymentMethod.cash,
    commission: CommissionBreakdown.fromConfig(
      50000,
      CommissionConfig.standard,
    ),
    createdByRole: 'vendor',
  );
}

AppUser _user(UserRole role) =>
    AppUser(uid: 'admin1', email: 'a@test.et', role: role);

void main() {
  test('admin fix saves the corrected amount with no commission', () {
    final fixed = _payment().copyWith(
      status: PaymentStatus.completed,
      commission: CommissionBreakdown.zero(80000),
    );
    expect(fixed.baseAmountEtb, 80000);
    expect(fixed.couplePaysEtb, 80000);
    expect(fixed.vendorReceivesEtb, 80000);
    expect(fixed.platformEarningEtb, 0);
    expect(fixed.vendorName, 'Tsega Decor');
    expect(fixed.createdByRole, 'vendor');
  });

  test('admin can update and delete; a couple cannot', () async {
    final repo = _MemoryPaymentRepository();
    repo.store['pay1'] = _payment();
    final container = ProviderContainer(
      overrides: [
        paymentRepositoryProvider.overrideWithValue(repo),
        currentUserProvider.overrideWithValue(_user(UserRole.admin)),
      ],
    );
    addTearDown(container.dispose);

    final ok = await container
        .read(paymentControllerProvider.notifier)
        .adminUpdatePayment(
          original: _payment(),
          baseAmountEtb: 80000,
          method: PaymentMethod.telebirr,
          status: PaymentStatus.completed,
        );
    expect(ok, isTrue);
    expect(repo.store['pay1']!.baseAmountEtb, 80000);
    expect(repo.store['pay1']!.method, PaymentMethod.telebirr);
    expect(repo.store['pay1']!.status, PaymentStatus.completed);
    expect(repo.store['pay1']!.completedAt, isNotNull);
    expect(repo.store['pay1']!.platformEarningEtb, 0);
    expect(repo.store['pay1']!.vendorReceivesEtb, 80000);

    final deleted = await container
        .read(paymentControllerProvider.notifier)
        .adminDeletePayment('pay1');
    expect(deleted, isTrue);
    expect(repo.store.containsKey('pay1'), isFalse);

    repo.store['pay1'] = _payment();
    final coupleContainer = ProviderContainer(
      overrides: [
        paymentRepositoryProvider.overrideWithValue(repo),
        currentUserProvider.overrideWithValue(_user(UserRole.couple)),
      ],
    );
    addTearDown(coupleContainer.dispose);
    final denied = await coupleContainer
        .read(paymentControllerProvider.notifier)
        .adminUpdatePayment(
          original: _payment(),
          baseAmountEtb: 1,
          method: PaymentMethod.cash,
          status: PaymentStatus.completed,
        );
    expect(denied, isFalse);
    expect(repo.store['pay1']!.baseAmountEtb, 50000);
  });
}
