import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/repositories/firestore_wedding_repository.dart';
import '../../domain/models/religion.dart';
import '../../domain/models/wedding.dart';
import '../../domain/models/wedding_type.dart';
import '../../domain/repositories/wedding_repository.dart';

final weddingRepositoryProvider = Provider<WeddingRepository>((ref) {
  return FirestoreWeddingRepository();
});

/// Loads the current user's primary wedding (if any).
final currentWeddingProvider = FutureProvider<Wedding?>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  final repo = ref.watch(weddingRepositoryProvider);
  return repo.getWeddingForOwner(user.uid);
});

enum WeddingActionStatus { idle, loading, success, error }

class WeddingActionState {
  const WeddingActionState({
    this.status = WeddingActionStatus.idle,
    this.errorMessage,
    this.createdWedding,
  });

  final WeddingActionStatus status;
  final String? errorMessage;
  final Wedding? createdWedding;

  bool get isLoading => status == WeddingActionStatus.loading;

  WeddingActionState copyWith({
    WeddingActionStatus? status,
    String? errorMessage,
    Wedding? createdWedding,
    bool clearError = false,
  }) {
    return WeddingActionState(
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      createdWedding: createdWedding ?? this.createdWedding,
    );
  }
}

class WeddingController extends Notifier<WeddingActionState> {
  @override
  WeddingActionState build() => const WeddingActionState();

  WeddingRepository get _repo => ref.read(weddingRepositoryProvider);

  Future<bool> createWedding({
    required String ownerId,
    required String brideName,
    required String groomName,
    required DateTime weddingDate,
    required WeddingType weddingType,
    Religion? religion,
    required String city,
    String? venueName,
    required int expectedGuests,
    required double totalBudgetEtb,
    String? contactPhone,
  }) async {
    state = state.copyWith(
      status: WeddingActionStatus.loading,
      clearError: true,
    );

    try {
      if (weddingType == WeddingType.churchReligious && religion == null) {
        throw const ValidationException(
          message: 'Religion is required for church/religious weddings.',
        );
      }

      final wedding = Wedding(
        id: '',
        ownerId: ownerId,
        brideName: brideName.trim(),
        groomName: groomName.trim(),
        weddingDate: weddingDate,
        weddingType: weddingType,
        religion: religion,
        city: city,
        venueName: venueName?.trim().isEmpty == true ? null : venueName?.trim(),
        expectedGuests: expectedGuests,
        totalBudgetEtb: totalBudgetEtb,
        contactPhone:
            contactPhone?.trim().isEmpty == true ? null : contactPhone?.trim(),
      );

      final created = await _repo.createWedding(wedding);
      state = state.copyWith(
        status: WeddingActionStatus.success,
        createdWedding: created,
      );
      ref.invalidate(currentWeddingProvider);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: WeddingActionStatus.error,
        errorMessage: e.toString(),
      );
      return false;
    }
  }

  void clearError() {
    state = state.copyWith(
      clearError: true,
      status: WeddingActionStatus.idle,
    );
  }
}

final weddingControllerProvider =
    NotifierProvider<WeddingController, WeddingActionState>(
  WeddingController.new,
);
