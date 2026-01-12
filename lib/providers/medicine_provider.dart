import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../data/models/medicine.dart';
import '../data/repositories/medicine_repository.dart';
import '../services/notification_service.dart';

// Repository provider
final medicineRepositoryProvider = Provider<MedicineRepository>((ref) {
  return MedicineRepository();
});

// Notification service provider
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

// Medicine list state
class MedicineListState {
  final List<Medicine> medicines;
  final bool isLoading;
  final String? error;

  const MedicineListState({
    this.medicines = const [],
    this.isLoading = false,
    this.error,
  });

  MedicineListState copyWith({
    List<Medicine>? medicines,
    bool? isLoading,
    String? error,
  }) {
    return MedicineListState(
      medicines: medicines ?? this.medicines,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

// Medicine list notifier
class MedicineListNotifier extends StateNotifier<MedicineListState> {
  final MedicineRepository _repository;
  final NotificationService _notificationService;
  final Uuid _uuid = const Uuid();

  MedicineListNotifier(this._repository, this._notificationService)
      : super(const MedicineListState(isLoading: true)) {
    loadMedicines();
  }

  Future<void> loadMedicines() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final medicines = await _repository.getAllMedicines();
      state = state.copyWith(medicines: medicines, isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load medicines: $e',
      );
    }
  }

  Future<bool> addMedicine({
    required String name,
    required String dosage,
    required int hour,
    required int minute,
    String? notes,
  }) async {
    try {
      final medicine = Medicine(
        id: _uuid.v4(),
        name: name,
        dosage: dosage,
        hour: hour,
        minute: minute,
        notes: notes,
      );

      await _repository.addMedicine(medicine);
      await _notificationService.scheduleMedicineReminder(medicine);
      await loadMedicines();
      return true;
    } catch (e) {
      state = state.copyWith(error: 'Failed to add medicine: $e');
      return false;
    }
  }

  Future<bool> updateMedicine({
    required String id,
    required String name,
    required String dosage,
    required int hour,
    required int minute,
    String? notes,
    bool? isActive,
  }) async {
    try {
      final existingMedicine = await _repository.getMedicineById(id);
      if (existingMedicine == null) return false;

      final updatedMedicine = existingMedicine.copyWith(
        name: name,
        dosage: dosage,
        hour: hour,
        minute: minute,
        notes: notes,
        isActive: isActive,
      );

      await _repository.updateMedicine(updatedMedicine);

      // Reschedule notification
      await _notificationService.cancelMedicineReminder(id);
      if (updatedMedicine.isActive) {
        await _notificationService.scheduleMedicineReminder(updatedMedicine);
      }

      await loadMedicines();
      return true;
    } catch (e) {
      state = state.copyWith(error: 'Failed to update medicine: $e');
      return false;
    }
  }

  Future<bool> deleteMedicine(String id) async {
    try {
      await _notificationService.cancelMedicineReminder(id);
      await _repository.deleteMedicine(id);
      await loadMedicines();
      return true;
    } catch (e) {
      state = state.copyWith(error: 'Failed to delete medicine: $e');
      return false;
    }
  }

  Future<void> toggleMedicineActive(String id) async {
    try {
      final medicine = await _repository.getMedicineById(id);
      if (medicine == null) return;

      final updatedMedicine = medicine.copyWith(isActive: !medicine.isActive);
      await _repository.updateMedicine(updatedMedicine);

      if (updatedMedicine.isActive) {
        await _notificationService.scheduleMedicineReminder(updatedMedicine);
      } else {
        await _notificationService.cancelMedicineReminder(id);
      }

      await loadMedicines();
    } catch (e) {
      state = state.copyWith(error: 'Failed to toggle medicine: $e');
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

// Main medicine list provider
final medicineListProvider =
    StateNotifierProvider<MedicineListNotifier, MedicineListState>((ref) {
  final repository = ref.watch(medicineRepositoryProvider);
  final notificationService = ref.watch(notificationServiceProvider);
  return MedicineListNotifier(repository, notificationService);
});

// Filtered medicines by time of day
final morningMedicinesProvider = Provider<List<Medicine>>((ref) {
  final state = ref.watch(medicineListProvider);
  return state.medicines.where((m) => m.hour >= 5 && m.hour < 12).toList();
});

final afternoonMedicinesProvider = Provider<List<Medicine>>((ref) {
  final state = ref.watch(medicineListProvider);
  return state.medicines.where((m) => m.hour >= 12 && m.hour < 17).toList();
});

final eveningMedicinesProvider = Provider<List<Medicine>>((ref) {
  final state = ref.watch(medicineListProvider);
  return state.medicines.where((m) => m.hour >= 17 && m.hour < 21).toList();
});

final nightMedicinesProvider = Provider<List<Medicine>>((ref) {
  final state = ref.watch(medicineListProvider);
  return state.medicines.where((m) => m.hour >= 21 || m.hour < 5).toList();
});
