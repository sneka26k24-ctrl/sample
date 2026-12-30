import 'package:flutter_test/flutter_test.dart';
import 'package:meal_connect/services/storage_service.dart';
import 'package:meal_connect/state/app_store.dart';

class _InMemoryStorageService extends StorageService {
  final List<Map<String, dynamic>> registrations = [];
  final List<Map<String, dynamic>> attendance = [];
  final List<Map<String, dynamic>> mealPlans = [];
  final List<Map<String, dynamic>> ingredients = [];
  final List<Map<String, dynamic>> wastage = [];

  @override
  Future<List<Map<String, dynamic>>> loadRegistrations() async =>
      List.from(registrations);

  @override
  Future<void> insertRegistration(Map<String, dynamic> item) async {
    registrations.add(Map.from(item));
  }

  @override
  Future<void> deleteRegistration(String id) async {
    registrations.removeWhere((e) => e['id'] == id);
  }

  @override
  Future<List<Map<String, dynamic>>> loadAttendanceRecords() async =>
      List.from(attendance);

  @override
  Future<void> insertAttendance(Map<String, dynamic> item) async {
    attendance.add(Map.from(item));
  }

  @override
  Future<void> deleteAttendance(String id) async {
    attendance.removeWhere((e) => e['id'] == id);
  }

  @override
  Future<List<Map<String, dynamic>>> loadMealPlans() async =>
      List.from(mealPlans);

  @override
  Future<void> insertMealPlan(Map<String, dynamic> item) async {
    mealPlans.add(Map.from(item));
  }

  @override
  Future<void> updateMealPrep({
    required String id,
    required String prepStatus,
    required int preparedQuantity,
    required int servedQuantity,
  }) async {
    final i = mealPlans.indexWhere((e) => e['id'] == id);
    if (i != -1) {
      mealPlans[i] = {
        ...mealPlans[i],
        'prepStatus': prepStatus,
        'preparedQuantity': preparedQuantity,
        'servedQuantity': servedQuantity,
      };
    }
  }

  @override
  Future<void> deleteMealPlan(String id) async {
    mealPlans.removeWhere((e) => e['id'] == id);
  }

  @override
  Future<List<Map<String, dynamic>>> loadIngredients() async =>
      List.from(ingredients);

  @override
  Future<void> insertIngredient(Map<String, dynamic> item) async {
    ingredients.add(Map.from(item));
  }

  @override
  Future<void> deleteIngredient(String id) async {
    ingredients.removeWhere((e) => e['id'] == id);
  }

  @override
  Future<List<Map<String, dynamic>>> loadWastageRecords() async =>
      List.from(wastage);

  @override
  Future<void> insertWastage(Map<String, dynamic> item) async {
    wastage.add(Map.from(item));
  }

  @override
  Future<void> deleteWastage(String id) async {
    wastage.removeWhere((e) => e['id'] == id);
  }

  @override
  Future<void> clearAll() async {
    registrations.clear();
    attendance.clear();
    mealPlans.clear();
    ingredients.clear();
    wastage.clear();
  }
}

void main() {
  late _InMemoryStorageService storage;
  late AppStore store;

  setUp(() {
    storage = _InMemoryStorageService();
    store = AppStore(storageService: storage);
  });

  test('starts with completely empty storage', () {
    expect(store.registrationCount, 0);
    expect(store.attendanceCount, 0);
    expect(store.mealPlanCount, 0);
    expect(store.ingredientCount, 0);
    expect(store.wastageCount, 0);
    expect(store.expectedAttendance, 0);
    expect(store.requiredMealsPerSession, 0);
    expect(store.generatedIngredientList, isEmpty);
  });

  test('meal registration adds and removes entries and updates totals', () {
    store.addRegistration(
      name: 'Alice',
      contactNumber: '9876543210',
      peopleCount: 4,
      mealDate: DateTime(2026, 12, 31),
    );
    expect(store.registrationCount, 1);
    expect(store.registeredPeopleCount, 4);
    expect(store.expectedAttendance, 4);

    final id = store.registrations.first['id'] as String;
    store.removeRegistration(id);
    expect(store.registrationCount, 0);
    expect(store.registeredPeopleCount, 0);
  });

  test('attendance tracking and prediction blend registrations with history',
      () {
    store.addRegistration(
      name: 'Bob',
      contactNumber: '9999999999',
      peopleCount: 10,
      mealDate: DateTime(2026, 12, 31),
    );
    store.recordAttendance(
      date: DateTime(2026, 12, 29),
      actualCount: 20,
      note: 'Lunch',
      served: true,
    );
    expect(store.totalActualAttendance, 20);
    expect(store.averageHistoricalAttendance, 20);
    // 60% of 10 (6) + 40% of 20 (8) = 14
    expect(store.expectedAttendance, 14);
    expect(store.mealsServed, 20);
  });

  test('ingredient calculation scales with planned meals and attendance', () {
    store.addRegistration(
      name: 'Chef Test',
      contactNumber: '1234567890',
      peopleCount: 10,
      mealDate: DateTime(2026, 12, 31),
    );
    store.addMealPlan(
      mealType: 'Lunch',
      date: DateTime(2026, 12, 31),
      title: 'Rice & Curry',
      details: 'Steamed rice and veg curry',
    );
    store.addMealPlan(
      mealType: 'Dinner',
      date: DateTime(2026, 12, 31),
      title: 'Soup & Bread',
      details: 'Warm soup',
    );
    store.addIngredient(name: 'Rice', quantity: 0.2, unit: 'kg');

    expect(store.requiredMealsPerSession, 10);
    expect(store.totalRequiredMeals, 20);
    final generated = store.generatedIngredientList;
    expect(generated.length, 1);
    expect(generated.first['requiredQuantity'], closeTo(4.0, 0.001));
  });

  test('food preparation updates and wastage report calculations', () {
    store.addMealPlan(
      mealType: 'Lunch',
      date: DateTime(2026, 12, 31),
      title: 'Dal Rice',
      details: 'Mild spice',
    );
    final id = store.mealPlans.first['id'] as String;
    store.updateMealPrep(
      id: id,
      prepStatus: 'Served',
      preparedQuantity: 50,
      servedQuantity: 45,
    );
    expect(store.totalPreparedQuantity, 50);
    expect(store.mealsServed, 45);

    store.recordWastage(
      date: DateTime(2026, 12, 31),
      mealTitle: 'Dal Rice',
      leftoverQuantity: 5,
      unit: 'portions',
      reason: 'Lower turnout',
    );
    expect(store.totalLeftoverQuantity, 5);
    expect(store.wastageRatePercent, closeTo(10.0, 0.001));
  });

  test('clearAllData empties all collections and backing storage', () async {
    store.addRegistration(
      name: 'Temp',
      contactNumber: '12345678',
      peopleCount: 2,
      mealDate: DateTime(2026, 12, 31),
    );
    store.addIngredient(name: 'Salt', quantity: 100, unit: 'g');
    await store.clearAllData();

    expect(store.registrationCount, 0);
    expect(store.ingredientCount, 0);
    expect(storage.registrations, isEmpty);
    expect(storage.ingredients, isEmpty);
  });
}
