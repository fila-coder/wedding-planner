import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../wedding/presentation/providers/wedding_provider.dart';
import '../../data/repositories/firestore_guest_repository.dart';
import '../../domain/models/guest.dart';
import '../../domain/models/guest_rsvp_status.dart';
import '../../domain/models/guest_side.dart';
import '../../domain/repositories/guest_repository.dart';

final guestRepositoryProvider = Provider<GuestRepository>((ref) {
  return FirestoreGuestRepository();
});

final weddingGuestsProvider = FutureProvider<List<Guest>>((ref) async {
  final wedding = await ref.watch(currentWeddingProvider.future);
  if (wedding == null) return const [];
  return ref.watch(guestRepositoryProvider).getGuests(wedding.id);
});

/// Filter by side for the guest list UI.
enum GuestListFilter { all, bride, groom }

class GuestListFilterNotifier extends Notifier<GuestListFilter> {
  @override
  GuestListFilter build() => GuestListFilter.all;

  void setFilter(GuestListFilter filter) => state = filter;
}

final guestListFilterProvider =
    NotifierProvider<GuestListFilterNotifier, GuestListFilter>(
  GuestListFilterNotifier.new,
);

final filteredGuestsProvider = Provider<AsyncValue<List<Guest>>>((ref) {
  final filter = ref.watch(guestListFilterProvider);
  final guestsAsync = ref.watch(weddingGuestsProvider);
  return guestsAsync.whenData((guests) {
    switch (filter) {
      case GuestListFilter.all:
        return guests;
      case GuestListFilter.bride:
        return guests
            .where((g) =>
                g.side == GuestSide.bride || g.side == GuestSide.both)
            .toList();
      case GuestListFilter.groom:
        return guests
            .where((g) =>
                g.side == GuestSide.groom || g.side == GuestSide.both)
            .toList();
    }
  });
});

class GuestStats {
  const GuestStats({
    required this.total,
    required this.attending,
    required this.declined,
    required this.pending,
    required this.maybe,
    required this.plusOnes,
  });

  final int total;
  final int attending;
  final int declined;
  final int pending;
  final int maybe;
  final int plusOnes;

  int get headcount => attending + plusOnes;
}

final guestStatsProvider = Provider<GuestStats>((ref) {
  final guests = ref.watch(weddingGuestsProvider).valueOrNull ?? const [];
  return GuestStats(
    total: guests.length,
    attending:
        guests.where((g) => g.rsvpStatus == GuestRsvpStatus.attending).length,
    declined:
        guests.where((g) => g.rsvpStatus == GuestRsvpStatus.declined).length,
    pending:
        guests.where((g) => g.rsvpStatus == GuestRsvpStatus.pending).length,
    maybe: guests.where((g) => g.rsvpStatus == GuestRsvpStatus.maybe).length,
    plusOnes: guests
        .where((g) => g.rsvpStatus == GuestRsvpStatus.attending)
        .fold(0, (sum, g) => sum + g.plusOnes),
  );
});

enum GuestActionStatus { idle, loading, success, error }

class GuestActionState {
  const GuestActionState({
    this.status = GuestActionStatus.idle,
    this.errorMessage,
  });

  final GuestActionStatus status;
  final String? errorMessage;

  bool get isLoading => status == GuestActionStatus.loading;

  GuestActionState copyWith({
    GuestActionStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return GuestActionState(
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class GuestController extends Notifier<GuestActionState> {
  @override
  GuestActionState build() => const GuestActionState();

  GuestRepository get _repo => ref.read(guestRepositoryProvider);

  Future<bool> addGuest({
    required String name,
    required GuestSide side,
    GuestRsvpStatus rsvpStatus = GuestRsvpStatus.pending,
    String? phone,
    String? email,
    int plusOnes = 0,
    String? notes,
  }) async {
    state = state.copyWith(status: GuestActionStatus.loading, clearError: true);
    try {
      final wedding = await ref.read(currentWeddingProvider.future);
      if (wedding == null) {
        state = state.copyWith(
          status: GuestActionStatus.error,
          errorMessage: 'No wedding',
        );
        return false;
      }
      await _repo.addGuest(
        Guest(
          id: '',
          weddingId: wedding.id,
          name: name.trim(),
          side: side,
          rsvpStatus: rsvpStatus,
          phone: phone?.trim().isEmpty == true ? null : phone?.trim(),
          email: email?.trim().isEmpty == true ? null : email?.trim(),
          plusOnes: plusOnes,
          notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
        ),
      );
      state = state.copyWith(status: GuestActionStatus.success);
      ref.invalidate(weddingGuestsProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: GuestActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> updateGuest(Guest guest) async {
    state = state.copyWith(status: GuestActionStatus.loading, clearError: true);
    try {
      await _repo.updateGuest(guest);
      state = state.copyWith(status: GuestActionStatus.success);
      ref.invalidate(weddingGuestsProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: GuestActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  Future<bool> deleteGuest(Guest guest) async {
    state = state.copyWith(status: GuestActionStatus.loading, clearError: true);
    try {
      await _repo.deleteGuest(weddingId: guest.weddingId, guestId: guest.id);
      state = state.copyWith(status: GuestActionStatus.success);
      ref.invalidate(weddingGuestsProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: GuestActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }
}

final guestControllerProvider =
    NotifierProvider<GuestController, GuestActionState>(GuestController.new);
