import 'package:flutter/material.dart';
import '../services/storage_service.dart';

/// Holds MealConnect data in memory starting completely empty.
/// No demo registrations, attendance records, meal plans, or predefined ingredients.
class AppStore extends ChangeNotifier {
  final StorageService storageService;

  AppStore({this.storageService = const StorageService()});

  final List<Map<String, dynamic>> _registrations = [];
  final List<Map<String, dynamic>> _attendanceRecords = [];
  final List<Map<String, dynamic>> _mealPlans = [];
  final List<Map<String, dynamic>> _ingredients = [];
  final List<Map<String, dynamic>> _wastageRecords = [];

  List<Map<String, dynamic>> get registrations =>
      List.unmodifiable(_registrations);
  List<Map<String, dynamic>> get attendanceRecords =>
      List.unmodifiable(_attendanceRecords);
  List<Map<String, dynamic>> get mealPlans => List.unmodifiable(_mealPlans);
  List<Map<String, dynamic>> get ingredients => List.unmodifiable(_ingredients);
  List<Map<String, dynamic>> get wastageRecords =>
      List.unmodifiable(_wastageRecords);

  int get registrationCount => _registrations.length;
  int get registeredPeopleCount => _registrations.fold<int>(
        0,
        (sum, item) => sum + ((item['peopleCount'] as int?) ?? 1),
      );
  int get averageHistoricalAttendance {
    if (_attendanceRecords.isEmpty) return 0;
    return (totalActualAttendance / _attendanceRecords.length).round();
  }

  /// Estimates expected attendees using both current meal registrations
  /// and previous attendance records.
  int get expectedAttendance {
    final registered = registeredPeopleCount;
    final avgPast = averageHistoricalAttendance;
    if (registered == 0 && avgPast == 0) return 0;
    if (_attendanceRecords.isEmpty) return registered;
    if (_registrations.isEmpty) return avgPast;
    return (registered * 0.6 + avgPast * 0.4).round();
  }

  String get estimationBasis {
    if (_registrations.isEmpty && _attendanceRecords.isEmpty) {
      return 'Add registrations or past attendance to estimate';
    }
    if (_attendanceRecords.isEmpty) {
      return 'Based on current meal registrations';
    }
    if (_registrations.isEmpty) {
      return 'Based on average of ${_attendanceRecords.length} past record(s)';
    }
    return 'Blended: 60% registrations ($registeredPeopleCount) + 40% past avg ($averageHistoricalAttendance)';
  }

  /// Automatically calculates required meals per session using both
  /// registered participants and estimated attendance.
  int get requiredMealsPerSession {
    final registered = registeredPeopleCount;
    final estimated = expectedAttendance;
    if (registered == 0 && estimated == 0) return 0;
    return registered > estimated ? registered : estimated;
  }

  /// Total required meals across all scheduled meal plans.
  int get totalRequiredMeals {
    if (requiredMealsPerSession == 0) return 0;
    final sessions = _mealPlans.isEmpty ? 1 : _mealPlans.length;
    return requiredMealsPerSession * sessions;
  }

  String get requiredMealsBasis {
    if (requiredMealsPerSession == 0) {
      return 'Add registrations or attendance records to calculate required meals';
    }
    final sessions = _mealPlans.isEmpty ? 1 : _mealPlans.length;
    return 'Covers max of registered ($registeredPeopleCount) & estimated ($expectedAttendance) × $sessions meal session(s)';
  }

  /// Generates scaled ingredient quantities based on planned meals
  /// and estimated attendance. Uses only user-added ingredients.
  List<Map<String, dynamic>> get generatedIngredientList {
    if (_ingredients.isEmpty) return const [];
    final factor = totalRequiredMeals == 0 ? 1 : totalRequiredMeals;
    return _ingredients.map((item) {
      final baseQty = (item['quantity'] as num?)?.toDouble() ?? 0;
      return {
        'id': item['id'],
        'name': item['name'],
        'unit': item['unit'],
        'perMealQuantity': baseQty,
        'requiredQuantity': baseQty * factor,
        'mealsFactor': factor,
      };
    }).toList();
  }
  int get totalActualAttendance => _attendanceRecords.fold<int>(
        0,
        (sum, item) => sum + ((item['actualCount'] as int?) ?? 0),
      );
  int get mealPlanCount => _mealPlans.length;
  int get mealsServed {
    final fromAttendance = _attendanceRecords
        .where((r) => r['served'] == true)
        .fold<int>(
          0,
          (sum, item) => sum + ((item['actualCount'] as int?) ?? 0),
        );
    final fromMealPlans = _mealPlans.fold<int>(
      0,
      (sum, item) => sum + ((item['servedQuantity'] as int?) ?? 0),
    );
    return fromAttendance + fromMealPlans;
  }
  int get attendanceCount => _attendanceRecords.length;
  int get ingredientCount => _ingredients.length;
  int get wastageCount => _wastageRecords.length;
  double get totalLeftoverQuantity => _wastageRecords.fold<double>(
        0,
        (sum, item) => sum + ((item['leftoverQuantity'] as num?)?.toDouble() ?? 0),
      );
  int get totalPreparedQuantity => _mealPlans.fold<int>(
        0,
        (sum, item) => sum + ((item['preparedQuantity'] as int?) ?? 0),
      );
  double get wastageRatePercent {
    if (totalPreparedQuantity <= 0 || totalLeftoverQuantity <= 0) return 0;
    final rate = (totalLeftoverQuantity / totalPreparedQuantity) * 100;
    return rate > 100 ? 100 : rate;
  }

  void addRegistration({
    required String name,
    required String contactNumber,
    required int peopleCount,
    required DateTime mealDate,
  }) {
    _registrations.add({
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'name': name.trim(),
      'contactNumber': contactNumber.trim(),
      'peopleCount': peopleCount,
      'mealDate': mealDate,
    });
    notifyListeners();
  }

  void removeRegistration(String id) {
    _registrations.removeWhere((item) => item['id'] == id);
    notifyListeners();
  }

  void recordAttendance({
    required DateTime date,
    required int actualCount,
    String note = '',
    bool served = true,
  }) {
    _attendanceRecords.add({
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'date': date,
      'actualCount': actualCount,
      'note': note.trim(),
      'served': served,
    });
    notifyListeners();
  }

  void removeAttendance(String id) {
    _attendanceRecords.removeWhere((item) => item['id'] == id);
    notifyListeners();
  }

  void addMealPlan({
    required String mealType,
    required DateTime date,
    required String title,
    required String details,
  }) {
    _mealPlans.add({
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'mealType': mealType,
      'date': date,
      'title': title.trim(),
      'details': details.trim(),
      'prepStatus': 'Planned',
      'preparedQuantity': 0,
      'servedQuantity': 0,
    });
    notifyListeners();
  }

  void updateMealPrep({
    required String id,
    required String prepStatus,
    required int preparedQuantity,
    required int servedQuantity,
  }) {
    final index = _mealPlans.indexWhere((item) => item['id'] == id);
    if (index == -1) return;
    _mealPlans[index] = {
      ..._mealPlans[index],
      'prepStatus': prepStatus,
      'preparedQuantity': preparedQuantity,
      'servedQuantity': servedQuantity,
    };
    notifyListeners();
  }

  void removeMealPlan(String id) {
    _mealPlans.removeWhere((item) => item['id'] == id);
    notifyListeners();
  }

  void addIngredient({
    required String name,
    required double quantity,
    required String unit,
  }) {
    _ingredients.add({
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'name': name.trim(),
      'quantity': quantity,
      'unit': unit,
    });
    notifyListeners();
  }

  void removeIngredient(String id) {
    _ingredients.removeWhere((item) => item['id'] == id);
    notifyListeners();
  }

  void recordWastage({
    required DateTime date,
    required String mealTitle,
    required double leftoverQuantity,
    required String unit,
    String reason = '',
  }) {
    _wastageRecords.add({
      'id': DateTime.now().microsecondsSinceEpoch.toString(),
      'date': date,
      'mealTitle': mealTitle.trim(),
      'leftoverQuantity': leftoverQuantity,
      'unit': unit,
      'reason': reason.trim(),
    });
    notifyListeners();
  }

  void removeWastage(String id) {
    _wastageRecords.removeWhere((item) => item['id'] == id);
    notifyListeners();
  }
}
