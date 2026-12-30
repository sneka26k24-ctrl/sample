import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Local SQLite storage service for MealConnect.
/// Initializes empty tables with no demo data or predefined ingredients.
class StorageService {
  static const String _dbName = 'meal_connect.db';
  static const int _dbVersion = 1;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, _dbName);
    _database = await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
    );
    return _database!;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE registrations (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        contact_number TEXT NOT NULL,
        people_count INTEGER NOT NULL,
        meal_date TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE attendance_records (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        actual_count INTEGER NOT NULL,
        note TEXT NOT NULL,
        served INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE meal_plans (
        id TEXT PRIMARY KEY,
        meal_type TEXT NOT NULL,
        date TEXT NOT NULL,
        title TEXT NOT NULL,
        details TEXT NOT NULL,
        prep_status TEXT NOT NULL,
        prepared_quantity INTEGER NOT NULL,
        served_quantity INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ingredients (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        quantity REAL NOT NULL,
        unit TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE wastage_records (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        meal_title TEXT NOT NULL,
        leftover_quantity REAL NOT NULL,
        unit TEXT NOT NULL,
        reason TEXT NOT NULL
      )
    ''');
  }

  // --- Registrations ---
  Future<List<Map<String, dynamic>>> loadRegistrations() async {
    final db = await database;
    final rows = await db.query('registrations');
    return rows
        .map(
          (r) => {
            'id': r['id'] as String,
            'name': r['name'] as String,
            'contactNumber': r['contact_number'] as String,
            'peopleCount': r['people_count'] as int,
            'mealDate': DateTime.parse(r['meal_date'] as String),
          },
        )
        .toList();
  }

  Future<void> insertRegistration(Map<String, dynamic> item) async {
    final db = await database;
    await db.insert(
      'registrations',
      {
        'id': item['id'],
        'name': item['name'],
        'contact_number': item['contactNumber'],
        'people_count': item['peopleCount'],
        'meal_date': (item['mealDate'] as DateTime).toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteRegistration(String id) async {
    final db = await database;
    await db.delete('registrations', where: 'id = ?', whereArgs: [id]);
  }

  // --- Attendance Records ---
  Future<List<Map<String, dynamic>>> loadAttendanceRecords() async {
    final db = await database;
    final rows = await db.query('attendance_records');
    return rows
        .map(
          (r) => {
            'id': r['id'] as String,
            'date': DateTime.parse(r['date'] as String),
            'actualCount': r['actual_count'] as int,
            'note': r['note'] as String,
            'served': (r['served'] as int) == 1,
          },
        )
        .toList();
  }

  Future<void> insertAttendance(Map<String, dynamic> item) async {
    final db = await database;
    await db.insert(
      'attendance_records',
      {
        'id': item['id'],
        'date': (item['date'] as DateTime).toIso8601String(),
        'actual_count': item['actualCount'],
        'note': item['note'],
        'served': item['served'] == true ? 1 : 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteAttendance(String id) async {
    final db = await database;
    await db.delete('attendance_records', where: 'id = ?', whereArgs: [id]);
  }

  // --- Meal Plans & Food Preparation Details ---
  Future<List<Map<String, dynamic>>> loadMealPlans() async {
    final db = await database;
    final rows = await db.query('meal_plans');
    return rows
        .map(
          (r) => {
            'id': r['id'] as String,
            'mealType': r['meal_type'] as String,
            'date': DateTime.parse(r['date'] as String),
            'title': r['title'] as String,
            'details': r['details'] as String,
            'prepStatus': r['prep_status'] as String,
            'preparedQuantity': r['prepared_quantity'] as int,
            'servedQuantity': r['served_quantity'] as int,
          },
        )
        .toList();
  }

  Future<void> insertMealPlan(Map<String, dynamic> item) async {
    final db = await database;
    await db.insert(
      'meal_plans',
      {
        'id': item['id'],
        'meal_type': item['mealType'],
        'date': (item['date'] as DateTime).toIso8601String(),
        'title': item['title'],
        'details': item['details'],
        'prep_status': item['prepStatus'],
        'prepared_quantity': item['preparedQuantity'],
        'served_quantity': item['servedQuantity'],
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateMealPrep({
    required String id,
    required String prepStatus,
    required int preparedQuantity,
    required int servedQuantity,
  }) async {
    final db = await database;
    await db.update(
      'meal_plans',
      {
        'prep_status': prepStatus,
        'prepared_quantity': preparedQuantity,
        'served_quantity': servedQuantity,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteMealPlan(String id) async {
    final db = await database;
    await db.delete('meal_plans', where: 'id = ?', whereArgs: [id]);
  }

  // --- Ingredients ---
  Future<List<Map<String, dynamic>>> loadIngredients() async {
    final db = await database;
    final rows = await db.query('ingredients');
    return rows
        .map(
          (r) => {
            'id': r['id'] as String,
            'name': r['name'] as String,
            'quantity': (r['quantity'] as num).toDouble(),
            'unit': r['unit'] as String,
          },
        )
        .toList();
  }

  Future<void> insertIngredient(Map<String, dynamic> item) async {
    final db = await database;
    await db.insert(
      'ingredients',
      {
        'id': item['id'],
        'name': item['name'],
        'quantity': item['quantity'],
        'unit': item['unit'],
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteIngredient(String id) async {
    final db = await database;
    await db.delete('ingredients', where: 'id = ?', whereArgs: [id]);
  }

  // --- Wastage Records ---
  Future<List<Map<String, dynamic>>> loadWastageRecords() async {
    final db = await database;
    final rows = await db.query('wastage_records');
    return rows
        .map(
          (r) => {
            'id': r['id'] as String,
            'date': DateTime.parse(r['date'] as String),
            'mealTitle': r['meal_title'] as String,
            'leftoverQuantity': (r['leftover_quantity'] as num).toDouble(),
            'unit': r['unit'] as String,
            'reason': r['reason'] as String,
          },
        )
        .toList();
  }

  Future<void> insertWastage(Map<String, dynamic> item) async {
    final db = await database;
    await db.insert(
      'wastage_records',
      {
        'id': item['id'],
        'date': (item['date'] as DateTime).toIso8601String(),
        'meal_title': item['mealTitle'],
        'leftover_quantity': item['leftoverQuantity'],
        'unit': item['unit'],
        'reason': item['reason'],
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteWastage(String id) async {
    final db = await database;
    await db.delete('wastage_records', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> clearAll() async {
    final db = await database;
    await db.delete('registrations');
    await db.delete('attendance_records');
    await db.delete('meal_plans');
    await db.delete('ingredients');
    await db.delete('wastage_records');
  }
}
