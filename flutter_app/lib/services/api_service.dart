import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiService {
  static String get baseUrl => dotenv.env['API_BASE_URL'] ?? 'http://localhost:5000';

  static Future<List<dynamic>> getMenuItems() async {
    final response = await http.get(Uri.parse('$baseUrl/api/menu'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load menu items');
    }
  }

  static Future<Map<String, dynamic>> getSummary() async {
    final response = await http.get(Uri.parse('$baseUrl/api/summary'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to load summary');
    }
  }

  static Future<void> createTransaction(Map<String, dynamic> transactionData) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/transactions'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(transactionData),
    );
    if (response.statusCode != 201) {
      throw Exception('Failed to create transaction');
    }
  }

  static Future<void> clearData(String period) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/clear-data'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'period': period}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to clear data');
    }
  }
}