import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../bookings/domain/models/booking_status.dart';
import '../../../bookings/presentation/providers/booking_provider.dart';
import '../../../payments/domain/models/payment.dart';
import '../../../payments/domain/models/payment_status.dart';
import '../../../payments/presentation/providers/payment_provider.dart';
import '../../../timeline/domain/models/task_category.dart';
import '../../../timeline/domain/models/task_priority.dart';
import '../../../timeline/domain/models/task_status.dart';
import '../../../timeline/domain/models/wedding_task.dart';
import '../../../timeline/presentation/providers/task_provider.dart';
import '../../../vendors/presentation/providers/vendor_provider.dart';
import '../../../wedding/domain/models/wedding.dart';
import '../../../wedding/presentation/providers/wedding_provider.dart';

class VendorContact {
  const VendorContact({
    required this.name,
    this.phone,
    this.bookingStatus,
  });

  final String name;
  final String? phone;
  final BookingStatus? bookingStatus;
}

class WeddingDaySnapshot {
  const WeddingDaySnapshot({
    required this.wedding,
    required this.todayTasks,
    required this.importantTasks,
    required this.vendorContacts,
    required this.pendingPayments,
    required this.photographyTasks,
    required this.decorationTasks,
  });

  final Wedding wedding;
  final List<WeddingTask> todayTasks;
  final List<WeddingTask> importantTasks;
  final List<VendorContact> vendorContacts;
  final List<Payment> pendingPayments;
  final List<WeddingTask> photographyTasks;
  final List<WeddingTask> decorationTasks;
}

final weddingDaySnapshotProvider =
    FutureProvider<WeddingDaySnapshot?>((ref) async {
  final wedding = await ref.watch(currentWeddingProvider.future);
  if (wedding == null) return null;

  final tasks = await ref.watch(weddingTasksProvider.future);
  final bookings = await ref.watch(coupleBookingsProvider.future);
  final payments = await ref.watch(couplePaymentsProvider.future);

  final day = DateTime(
    wedding.weddingDate.year,
    wedding.weddingDate.month,
    wedding.weddingDate.day,
  );

  bool sameDay(DateTime? d) {
    if (d == null) return false;
    return d.year == day.year && d.month == day.month && d.day == day.day;
  }

  final openTasks =
      tasks.where((t) => t.status != TaskStatus.done).toList();
  final todayTasks = openTasks.where((t) => sameDay(t.dueDate)).toList();
  final importantTasks = openTasks
      .where((t) => t.priority == TaskPriority.high)
      .take(8)
      .toList();

  final photographyTasks = openTasks
      .where((t) => t.category == TaskCategory.photography)
      .toList();
  final decorationTasks = openTasks
      .where((t) => t.category == TaskCategory.decorations)
      .toList();

  final activeBookings = bookings
      .where(
        (b) =>
            b.status == BookingStatus.accepted ||
            b.status == BookingStatus.pending ||
            b.status == BookingStatus.completed,
      )
      .toList();

  final contacts = <VendorContact>[];
  for (final b in activeBookings) {
    String? phone;
    try {
      final vendor =
          await ref.read(vendorDetailProvider(b.vendorId).future);
      phone = vendor?.phone;
    } catch (_) {}
    contacts.add(
      VendorContact(
        name: b.vendorName,
        phone: phone,
        bookingStatus: b.status,
      ),
    );
  }

  final pendingPayments =
      payments.where((p) => p.status == PaymentStatus.pending).toList();

  return WeddingDaySnapshot(
    wedding: wedding,
    todayTasks: todayTasks.isNotEmpty ? todayTasks : importantTasks,
    importantTasks: importantTasks,
    vendorContacts: contacts,
    pendingPayments: pendingPayments,
    photographyTasks: photographyTasks,
    decorationTasks: decorationTasks,
  );
});
