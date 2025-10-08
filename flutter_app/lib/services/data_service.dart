import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'database_service.dart';
import '../models/menu_item.dart';
import '../models/transaction.dart';
import '../models/summary.dart';
import '../models/user.dart';

enum DataSource { online, offline }

class DataService {
  static final DataService _instance = DataService._internal();
  factory DataService() => _instance;

  DataService._internal();

  DataSource _currentSource = DataSource.offline; // Default to offline
  final DatabaseService _dbService = DatabaseService();

  DataSource get currentSource => _currentSource;

  void setDataSource(DataSource source) {
    _currentSource = source;
  }

  // Test online connectivity
  Future<bool> testOnlineConnection() async {
    try {
      final baseUrl = dotenv.env['API_BASE_URL'] ?? 'http://localhost:5000';
      final response = await http.get(Uri.parse('$baseUrl/health')).timeout(
        const Duration(seconds: 5),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // Menu Items
  Future<List<MenuItem>> getMenuItems() async {
    if (_currentSource == DataSource.online) {
      try {
        final baseUrl = dotenv.env['API_BASE_URL'] ?? 'http://localhost:5000';
        final response = await http.get(Uri.parse('$baseUrl/api/menu'));
        if (response.statusCode == 200) {
          final List<dynamic> data = jsonDecode(response.body);
          return data.map((item) => MenuItem.fromJson(item)).toList();
        } else {
          throw Exception('Failed to load menu items');
        }
      } catch (e) {
        // Fallback to offline
        return await _dbService.getMenuItems();
      }
    } else {
      return await _dbService.getMenuItems();
    }
  }

  // Transactions
  Future<List<Map<String, dynamic>>> getSummary() async {
    if (_currentSource == DataSource.online) {
      try {
        final baseUrl = dotenv.env['API_BASE_URL'] ?? 'http://localhost:5000';
        final response = await http.get(Uri.parse('$baseUrl/api/summary'));
        if (response.statusCode == 200) {
          return [jsonDecode(response.body)];
        } else {
          throw Exception('Failed to load summary');
        }
      } catch (e) {
        // Fallback to offline - get daily summaries
        final summaries = await _dbService.getDailySummaries(limit: 1);
        if (summaries.isNotEmpty) {
          return [summaries.first.toJson()];
        }
        return [];
      }
    } else {
      final summaries = await _dbService.getDailySummaries(limit: 1);
      if (summaries.isNotEmpty) {
        return [summaries.first.toJson()];
      }
      return [];
    }
  }

  Future<void> createTransaction(Map<String, dynamic> transactionData) async {
    if (_currentSource == DataSource.online) {
      try {
        final baseUrl = dotenv.env['API_BASE_URL'] ?? 'http://localhost:5000';
        final response = await http.post(
          Uri.parse('$baseUrl/api/transactions'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode(transactionData),
        );
        if (response.statusCode != 201) {
          throw Exception('Failed to create transaction');
        }
      } catch (e) {
        // Fallback to offline storage
        final transaction = Transaction(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          items: (transactionData['items'] as List<dynamic>)
              .map((item) => CartItem.fromJson(item))
              .toList(),
          totalAmount: transactionData['total_amount'],
          paymentMethod: transactionData['payment_method'],
          billerName: transactionData['biller_name'] ?? 'Sriram',
          splitPayment: transactionData['split_payment'],
          extras: transactionData['extras'],
          creditor: transactionData['creditor'],
          createdAt: DateTime.now(),
          date: transactionData['date'],
          dayName: transactionData['day_name'],
          time: transactionData['time'],
        );
        await _dbService.createTransaction(transaction);
      }
    } else {
      final transaction = Transaction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        items: (transactionData['items'] as List<dynamic>)
            .map((item) => CartItem.fromJson(item))
            .toList(),
        totalAmount: transactionData['total_amount'],
        paymentMethod: transactionData['payment_method'],
        billerName: transactionData['biller_name'] ?? 'Sriram',
        splitPayment: transactionData['split_payment'],
        extras: transactionData['extras'],
        creditor: transactionData['creditor'],
        createdAt: DateTime.now(),
        date: transactionData['date'],
        dayName: transactionData['day_name'],
        time: transactionData['time'],
      );
      await _dbService.createTransaction(transaction);
    }
  }

  Future<void> clearData(String period) async {
    if (_currentSource == DataSource.online) {
      try {
        final baseUrl = dotenv.env['API_BASE_URL'] ?? 'http://localhost:5000';
        final response = await http.post(
          Uri.parse('$baseUrl/api/clear-data'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'period': period}),
        );
        if (response.statusCode != 200) {
          throw Exception('Failed to clear data');
        }
      } catch (e) {
        // Fallback to offline clearing
        await _clearOfflineData(period);
      }
    } else {
      await _clearOfflineData(period);
    }
  }

  Future<void> _clearOfflineData(String period) async {
    final now = DateTime.now();
    final today = now.toIso8601String().substring(0, 10);

    switch (period) {
      case 'day':
        await _dbService.clearDataByDay(today);
        break;
      case 'week':
        final weekStart = _dbService.getWeekStart(now);
        await _dbService.clearDataByWeek(weekStart);
        break;
      case 'month':
        final month = today.substring(0, 7);
        await _dbService.clearDataByMonth(month);
        break;
    }
  }

  // Additional methods for local database access
  Future<List<Transaction>> getTransactions({int? limit}) async {
    return await _dbService.getTransactions(limit: limit);
  }

  Future<List<DailySummary>> getDailySummaries({int? limit}) async {
    return await _dbService.getDailySummaries(limit: limit);
  }

  Future<List<WeeklySummary>> getWeeklySummaries({int? limit}) async {
    return await _dbService.getWeeklySummaries(limit: limit);
  }

  Future<List<MonthlySummary>> getMonthlySummaries({int? limit}) async {
    return await _dbService.getMonthlySummaries(limit: limit);
  }

  Future<User?> getUserByUsername(String username) async {
    return await _dbService.getUserByUsername(username);
  }

  Future<MenuItem?> updateMenuItem(String id, Map<String, dynamic> updates) async {
    return await _dbService.updateMenuItem(id, updates);
  }
}