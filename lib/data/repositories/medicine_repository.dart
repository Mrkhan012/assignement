import 'package:hive/hive.dart';
import '../models/medicine.dart';

class MedicineRepository {
  static const String _boxName = 'medicines';
  Box<Medicine>? _box;

  Future<Box<Medicine>> get box async {
    if (_box != null && _box!.isOpen) {
      return _box!;
    }
    _box = await Hive.openBox<Medicine>(_boxName);
    return _box!;
  }

  Future<List<Medicine>> getAllMedicines() async {
    final medicineBox = await box;
    final medicines = medicineBox.values.toList();
    // Sort by time
    medicines.sort((a, b) => a.timeInMinutes.compareTo(b.timeInMinutes));
    return medicines;
  }

  Future<Medicine?> getMedicineById(String id) async {
    final medicineBox = await box;
    try {
      return medicineBox.values.firstWhere((m) => m.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<void> addMedicine(Medicine medicine) async {
    final medicineBox = await box;
    await medicineBox.put(medicine.id, medicine);
  }

  Future<void> updateMedicine(Medicine medicine) async {
    final medicineBox = await box;
    await medicineBox.put(medicine.id, medicine);
  }

  Future<void> deleteMedicine(String id) async {
    final medicineBox = await box;
    await medicineBox.delete(id);
  }

  Future<void> toggleMedicineActive(String id) async {
    final medicine = await getMedicineById(id);
    if (medicine != null) {
      final updatedMedicine = medicine.copyWith(isActive: !medicine.isActive);
      await updateMedicine(updatedMedicine);
    }
  }

  Future<void> deleteAllMedicines() async {
    final medicineBox = await box;
    await medicineBox.clear();
  }
}
