import 'dart:async';
import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../models/menu_item.dart';
import '../models/transaction.dart' as models;
import '../models/summary.dart';
import '../models/user.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;

  DatabaseService._internal();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'chaifi.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Create users table
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        username TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL
      )
    ''');

    // Create menu_items table
    await db.execute('''
      CREATE TABLE menu_items (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        price TEXT NOT NULL,
        category TEXT NOT NULL,
        image TEXT NOT NULL,
        available INTEGER NOT NULL DEFAULT 1
      )
    ''');

    // Create transactions table
    await db.execute('''
      CREATE TABLE transactions (
        id TEXT PRIMARY KEY,
        items TEXT NOT NULL, -- JSON string
        total_amount TEXT NOT NULL,
        payment_method TEXT NOT NULL,
        biller_name TEXT NOT NULL DEFAULT 'Sriram',
        split_payment TEXT, -- JSON string
        extras TEXT, -- JSON string
        creditor TEXT, -- JSON string
        created_at TEXT NOT NULL,
        date TEXT NOT NULL,
        day_name TEXT NOT NULL,
        time TEXT NOT NULL
      )
    ''');

    // Create daily_summaries table
    await db.execute('''
      CREATE TABLE daily_summaries (
        id TEXT PRIMARY KEY,
        date TEXT UNIQUE NOT NULL,
        total_amount TEXT NOT NULL,
        gpay_amount TEXT NOT NULL,
        cash_amount TEXT NOT NULL,
        order_count INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Create weekly_summaries table
    await db.execute('''
      CREATE TABLE weekly_summaries (
        id TEXT PRIMARY KEY,
        week_start TEXT UNIQUE NOT NULL,
        week_end TEXT NOT NULL,
        total_amount TEXT NOT NULL,
        gpay_amount TEXT NOT NULL,
        cash_amount TEXT NOT NULL,
        order_count INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Create monthly_summaries table
    await db.execute('''
      CREATE TABLE monthly_summaries (
        id TEXT PRIMARY KEY,
        month TEXT UNIQUE NOT NULL,
        total_amount TEXT NOT NULL,
        gpay_amount TEXT NOT NULL,
        cash_amount TEXT NOT NULL,
        order_count INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Initialize default data
    await _initializeDefaultData(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle database upgrades if needed
  }

  Future<void> _initializeDefaultData(Database db) async {
    // Create default users
    await db.insert('users', {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'username': 'admin',
      'password': 'admin@2020'
    });

    await db.insert('users', {
      'id': DateTime.now().millisecondsSinceEpoch.toString() + '1',
      'username': 'Chai-fi',
      'password': 'Chai-fi@2025'
    });

    // Initialize menu items
    final defaultItems = [
      {
        'id': DateTime.now().millisecondsSinceEpoch.toString() + '2',
        'name': 'Masala Chai',
        'description': 'Traditional spiced tea',
        'price': '25.00',
        'category': 'Tea',
        'image': 'https://images.unsplash.com/photo-1571934811356-5cc061b6821f?ixlib=rb-4.0.3&auto=format&fit=crop&w=400&h=250',
        'available': 1,
      },
      {
        'id': DateTime.now().millisecondsSinceEpoch.toString() + '3',
        'name': 'Green Tea',
        'description': 'Healthy herbal tea',
        'price': '30.00',
        'category': 'Tea',
        'image': 'https://images.unsplash.com/photo-1556909114-f6e7ad7d3136?ixlib=rb-4.0.3&auto=format&fit=crop&w=400&h=250',
        'available': 1,
      },
      {
        'id': DateTime.now().millisecondsSinceEpoch.toString() + '4',
        'name': 'Cappuccino',
        'description': 'Rich coffee with foam',
        'price': '80.00',
        'category': 'Coffee',
        'image': 'https://images.unsplash.com/photo-1509042239860-f550ce710b93?ixlib=rb-4.0.3&auto=format&fit=crop&w=400&h=250',
        'available': 1,
      },
      {
        'id': DateTime.now().millisecondsSinceEpoch.toString() + '5',
        'name': 'Black Coffee',
        'description': 'Strong black coffee',
        'price': '50.00',
        'category': 'Coffee',
        'image': 'https://images.unsplash.com/photo-1447933601403-0c6688de566e?ixlib=rb-4.0.3&auto=format&fit=crop&w=400&h=250',
        'available': 1,
      },
      {
        'id': DateTime.now().millisecondsSinceEpoch.toString() + '6',
        'name': 'Samosa',
        'description': 'Crispy fried snack',
        'price': '20.00',
        'category': 'Snacks',
        'image': 'https://images.unsplash.com/photo-1601050690597-df0568f70950?ixlib=rb-4.0.3&auto=format&fit=crop&w=400&h=250',
        'available': 1,
      },
      {
        'id': DateTime.now().millisecondsSinceEpoch.toString() + '7',
        'name': 'Veg Sandwich',
        'description': 'Fresh vegetable sandwich',
        'price': '60.00',
        'category': 'Snacks',
        'image': 'https://images.unsplash.com/photo-1509722747041-616f39b57569?ixlib=rb-4.0.3&auto=format&fit=crop&w=400&h=250',
        'available': 1,
      },
      {
        'id': DateTime.now().millisecondsSinceEpoch.toString() + '8',
        'name': 'Orange Juice',
        'description': 'Fresh squeezed orange',
        'price': '40.00',
        'category': 'Beverages',
        'image': 'https://images.unsplash.com/photo-1621506289937-a8e4df240d0b?ixlib=rb-4.0.3&auto=format&fit=crop&w=400&h=250',
        'available': 1,
      },
      {
        'id': DateTime.now().millisecondsSinceEpoch.toString() + '9',
        'name': 'Mango Lassi',
        'description': 'Sweet yogurt drink',
        'price': '45.00',
        'category': 'Beverages',
        'image': 'https://images.unsplash.com/photo-1571091718767-18b5b1457add?ixlib=rb-4.0.3&auto=format&fit=crop&w=400&h=250',
        'available': 1,
      },
    ];

    for (final item in defaultItems) {
      await db.insert('menu_items', item);
    }
  }

  // Helper methods for date calculations
  String getWeekStart(DateTime date) {
    final monday = date.subtract(Duration(days: date.weekday - 1));
    return monday.toIso8601String().substring(0, 10);
  }

  String getWeekEnd(DateTime date) {
    final sunday = date.add(Duration(days: 7 - date.weekday));
    return sunday.toIso8601String().substring(0, 10);
  }

  // User methods
  Future<User?> getUser(String id) async {
    final db = await database;
    final maps = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) {
      return User.fromJson(maps.first);
    }
    return null;
  }

  Future<User?> getUserByUsername(String username) async {
    final db = await database;
    final maps = await db.query('users', where: 'username = ?', whereArgs: [username]);
    if (maps.isNotEmpty) {
      return User.fromJson(maps.first);
    }
    return null;
  }

  Future<User> createUser(String username, String password) async {
    final db = await database;
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final user = User(id: id, username: username, password: password);

    await db.insert('users', user.toJson());
    return user;
  }

  // Menu Item methods
  Future<List<MenuItem>> getMenuItems() async {
    final db = await database;
    final maps = await db.query('menu_items');
    return maps.map((map) => MenuItem.fromJson(map)).toList();
  }

  Future<MenuItem?> getMenuItem(String id) async {
    final db = await database;
    final maps = await db.query('menu_items', where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) {
      return MenuItem.fromJson(maps.first);
    }
    return null;
  }

  Future<MenuItem> createMenuItem(MenuItem item) async {
    final db = await database;
    await db.insert('menu_items', item.toJson());
    return item;
  }

  Future<MenuItem?> updateMenuItem(String id, Map<String, dynamic> updates) async {
    final db = await database;
    final existing = await getMenuItem(id);
    if (existing != null) {
      final updated = MenuItem(
        id: existing.id,
        name: updates['name'] ?? existing.name,
        description: updates['description'] ?? existing.description,
        price: updates['price'] ?? existing.price,
        category: updates['category'] ?? existing.category,
        image: updates['image'] ?? existing.image,
        available: updates['available'] ?? existing.available,
      );

      await db.update('menu_items', updated.toJson(), where: 'id = ?', whereArgs: [id]);
      return updated;
    }
    return null;
  }

  // Transaction methods
  Future<models.Transaction> createTransaction(models.Transaction transaction) async {
    final db = await database;

    final transactionData = {
      'id': transaction.id,
      'items': jsonEncode(transaction.items.map((item) => item.toJson()).toList()),
      'total_amount': transaction.totalAmount,
      'payment_method': transaction.paymentMethod,
      'biller_name': transaction.billerName,
      'split_payment': transaction.splitPayment != null ? jsonEncode(transaction.splitPayment) : null,
      'extras': transaction.extras != null ? jsonEncode(transaction.extras) : null,
      'creditor': transaction.creditor != null ? jsonEncode(transaction.creditor) : null,
      'created_at': transaction.createdAt.toIso8601String(),
      'date': transaction.date,
      'day_name': transaction.dayName,
      'time': transaction.time,
    };

    await db.insert('transactions', transactionData);
    await _updateSummaries(transaction);

    return transaction;
  }

  Future<List<models.Transaction>> getTransactions({int? limit}) async {
    final db = await database;
    final maps = await db.query(
      'transactions',
      orderBy: 'created_at DESC',
      limit: limit,
    );

    return maps.map((map) => _transactionFromMap(map)).toList();
  }

  Future<List<models.Transaction>> getTransactionsByDate(String date) async {
    final db = await database;
    final maps = await db.query(
      'transactions',
      where: 'date = ?',
      whereArgs: [date],
      orderBy: 'created_at DESC',
    );

    return maps.map((map) => _transactionFromMap(map)).toList();
  }

  Future<List<models.Transaction>> getTransactionsByDateRange(String startDate, String endDate) async {
    final db = await database;
    final maps = await db.query(
      'transactions',
      where: 'date >= ? AND date <= ?',
      whereArgs: [startDate, endDate],
      orderBy: 'created_at DESC',
    );

    return maps.map((map) => _transactionFromMap(map)).toList();
  }

  models.Transaction _transactionFromMap(Map<String, dynamic> map) {
    return models.Transaction(
      id: map['id'],
      items: (jsonDecode(map['items']) as List<dynamic>)
          .map((item) => CartItem.fromJson(item))
          .toList(),
      totalAmount: map['total_amount'],
      paymentMethod: map['payment_method'],
      billerName: map['biller_name'],
      splitPayment: map['split_payment'] != null ? jsonDecode(map['split_payment']) : null,
      extras: map['extras'] != null ? List<Map<String, dynamic>>.from(jsonDecode(map['extras'])) : null,
      creditor: map['creditor'] != null ? jsonDecode(map['creditor']) : null,
      createdAt: DateTime.parse(map['created_at']),
      date: map['date'],
      dayName: map['day_name'],
      time: map['time'],
    );
  }

  // Summary methods
  Future<DailySummary?> getDailySummary(String date) async {
    final db = await database;
    final maps = await db.query('daily_summaries', where: 'date = ?', whereArgs: [date]);
    if (maps.isNotEmpty) {
      return DailySummary.fromJson(maps.first);
    }
    return null;
  }

  Future<List<DailySummary>> getDailySummaries({int? limit}) async {
    final db = await database;
    final maps = await db.query(
      'daily_summaries',
      orderBy: 'date DESC',
      limit: limit,
    );

    return maps.map((map) => DailySummary.fromJson(map)).toList();
  }

  Future<WeeklySummary?> getWeeklySummary(String weekStart) async {
    final db = await database;
    final maps = await db.query('weekly_summaries', where: 'week_start = ?', whereArgs: [weekStart]);
    if (maps.isNotEmpty) {
      return WeeklySummary.fromJson(maps.first);
    }
    return null;
  }

  Future<List<WeeklySummary>> getWeeklySummaries({int? limit}) async {
    final db = await database;
    final maps = await db.query(
      'weekly_summaries',
      orderBy: 'week_start DESC',
      limit: limit,
    );

    return maps.map((map) => WeeklySummary.fromJson(map)).toList();
  }

  Future<MonthlySummary?> getMonthlySummary(String month) async {
    final db = await database;
    final maps = await db.query('monthly_summaries', where: 'month = ?', whereArgs: [month]);
    if (maps.isNotEmpty) {
      return MonthlySummary.fromJson(maps.first);
    }
    return null;
  }

  Future<List<MonthlySummary>> getMonthlySummaries({int? limit}) async {
    final db = await database;
    final maps = await db.query(
      'monthly_summaries',
      orderBy: 'month DESC',
      limit: limit,
    );

    return maps.map((map) => MonthlySummary.fromJson(map)).toList();
  }

  // Clear data methods
  Future<void> clearDataByDay(String date) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('transactions', where: 'date = ?', whereArgs: [date]);
      await txn.delete('daily_summaries', where: 'date = ?', whereArgs: [date]);
      // Note: Weekly and monthly summaries would need to be recalculated
    });
  }

  Future<void> clearDataByWeek(String weekStart) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('transactions', where: 'date >= ? AND date <= ?',
          whereArgs: [weekStart, getWeekEnd(DateTime.parse(weekStart))]);
      await txn.delete('weekly_summaries', where: 'week_start = ?', whereArgs: [weekStart]);
      // Note: Monthly summaries would need to be recalculated
    });
  }

  Future<void> clearDataByMonth(String month) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('transactions', where: 'date LIKE ?', whereArgs: ['$month%']);
      await txn.delete('monthly_summaries', where: 'month = ?', whereArgs: [month]);
      // Note: Weekly summaries within this month would need to be recalculated
    });
  }

  // Private method to update summaries when transactions are created
  Future<void> _updateSummaries(models.Transaction transaction) async {
    final db = await database;

    double gpayAmount = 0;
    double cashAmount = 0;

    if (transaction.paymentMethod == 'gpay') {
      gpayAmount = double.parse(transaction.totalAmount);
    } else if (transaction.paymentMethod == 'cash') {
      cashAmount = double.parse(transaction.totalAmount);
    } else if (transaction.paymentMethod == 'split' && transaction.splitPayment != null) {
      final splitData = transaction.splitPayment!;
      gpayAmount = (splitData['gpayAmount'] as num?)?.toDouble() ?? 0;
      cashAmount = (splitData['cashAmount'] as num?)?.toDouble() ?? 0;
    }

    // Update daily summary
    final existingDaily = await getDailySummary(transaction.date);
    if (existingDaily != null) {
      final newTotalAmount = (double.parse(existingDaily.totalAmount) + double.parse(transaction.totalAmount)).toStringAsFixed(2);
      final newGpayAmount = (double.parse(existingDaily.gpayAmount) + gpayAmount).toStringAsFixed(2);
      final newCashAmount = (double.parse(existingDaily.cashAmount) + cashAmount).toStringAsFixed(2);
      final newOrderCount = existingDaily.orderCount + 1;

      await db.update(
        'daily_summaries',
        {
          'total_amount': newTotalAmount,
          'gpay_amount': newGpayAmount,
          'cash_amount': newCashAmount,
          'order_count': newOrderCount,
        },
        where: 'date = ?',
        whereArgs: [transaction.date],
      );
    } else {
      await db.insert('daily_summaries', {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'date': transaction.date,
        'total_amount': transaction.totalAmount,
        'gpay_amount': gpayAmount.toStringAsFixed(2),
        'cash_amount': cashAmount.toStringAsFixed(2),
        'order_count': 1,
        'created_at': DateTime.now().toIso8601String(),
      });
    }

    // Update weekly summary
    final weekStart = getWeekStart(DateTime.parse(transaction.date));
    final weekEnd = getWeekEnd(DateTime.parse(transaction.date));
    final existingWeekly = await getWeeklySummary(weekStart);

    if (existingWeekly != null) {
      final newTotalAmount = (double.parse(existingWeekly.totalAmount) + double.parse(transaction.totalAmount)).toStringAsFixed(2);
      final newGpayAmount = (double.parse(existingWeekly.gpayAmount) + gpayAmount).toStringAsFixed(2);
      final newCashAmount = (double.parse(existingWeekly.cashAmount) + cashAmount).toStringAsFixed(2);
      final newOrderCount = existingWeekly.orderCount + 1;

      await db.update(
        'weekly_summaries',
        {
          'total_amount': newTotalAmount,
          'gpay_amount': newGpayAmount,
          'cash_amount': newCashAmount,
          'order_count': newOrderCount,
        },
        where: 'week_start = ?',
        whereArgs: [weekStart],
      );
    } else {
      await db.insert('weekly_summaries', {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'week_start': weekStart,
        'week_end': weekEnd,
        'total_amount': transaction.totalAmount,
        'gpay_amount': gpayAmount.toStringAsFixed(2),
        'cash_amount': cashAmount.toStringAsFixed(2),
        'order_count': 1,
        'created_at': DateTime.now().toIso8601String(),
      });
    }

    // Update monthly summary
    final month = transaction.date.substring(0, 7);
    final existingMonthly = await getMonthlySummary(month);

    if (existingMonthly != null) {
      final newTotalAmount = (double.parse(existingMonthly.totalAmount) + double.parse(transaction.totalAmount)).toStringAsFixed(2);
      final newGpayAmount = (double.parse(existingMonthly.gpayAmount) + gpayAmount).toStringAsFixed(2);
      final newCashAmount = (double.parse(existingMonthly.cashAmount) + cashAmount).toStringAsFixed(2);
      final newOrderCount = existingMonthly.orderCount + 1;

      await db.update(
        'monthly_summaries',
        {
          'total_amount': newTotalAmount,
          'gpay_amount': newGpayAmount,
          'cash_amount': newCashAmount,
          'order_count': newOrderCount,
        },
        where: 'month = ?',
        whereArgs: [month],
      );
    } else {
      await db.insert('monthly_summaries', {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'month': month,
        'total_amount': transaction.totalAmount,
        'gpay_amount': gpayAmount.toStringAsFixed(2),
        'cash_amount': cashAmount.toStringAsFixed(2),
        'order_count': 1,
        'created_at': DateTime.now().toIso8601String(),
      });
    }
  }
}