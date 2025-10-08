import 'package:flutter/foundation.dart';
import '../services/data_service.dart';
import '../models/menu_item.dart';
import '../models/transaction.dart';
import '../models/summary.dart';
import '../models/user.dart';

class DataProvider with ChangeNotifier {
  final DataService _dataService = DataService();
  bool _isOnline = false;

  bool get isOnline => _isOnline;
  DataSource get currentSource => _dataService.currentSource;

  Future<void> initialize() async {
    await testConnection();
  }

  Future<void> testConnection() async {
    final wasOnline = _isOnline;
    _isOnline = await _dataService.testOnlineConnection();

    if (wasOnline != _isOnline) {
      notifyListeners();
    }
  }

  void setDataSource(DataSource source) {
    _dataService.setDataSource(source);
    notifyListeners();
  }

  // Menu Items
  Future<List<MenuItem>> getMenuItems() async {
    return await _dataService.getMenuItems();
  }

  // Summary
  Future<List<Map<String, dynamic>>> getSummary() async {
    return await _dataService.getSummary();
  }

  // Transactions
  Future<void> createTransaction(Map<String, dynamic> transactionData) async {
    await _dataService.createTransaction(transactionData);
  }

  Future<void> clearData(String period) async {
    await _dataService.clearData(period);
  }

  // Additional methods for local database access
  Future<List<Transaction>> getTransactions({int? limit}) async {
    return await _dataService.getTransactions(limit: limit);
  }

  Future<List<DailySummary>> getDailySummaries({int? limit}) async {
    return await _dataService.getDailySummaries(limit: limit);
  }

  Future<List<WeeklySummary>> getWeeklySummaries({int? limit}) async {
    return await _dataService.getWeeklySummaries(limit: limit);
  }

  Future<List<MonthlySummary>> getMonthlySummaries({int? limit}) async {
    return await _dataService.getMonthlySummaries(limit: limit);
  }

  Future<User?> getUserByUsername(String username) async {
    return await _dataService.getUserByUsername(username);
  }

  Future<MenuItem?> updateMenuItem(String id, Map<String, dynamic> updates) async {
    final result = await _dataService.updateMenuItem(id, updates);
    notifyListeners();
    return result;
  }
}