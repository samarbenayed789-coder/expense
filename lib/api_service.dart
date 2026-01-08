// في ملف lib/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../expense_model.dart';

class ApiService {
  static const String baseUrl = "https://693c7dc0b762a4f15c40a0df.mockapi.io/api/v1";

  // 1. جلب المصاريف
  Future<List<Expense>> fetchExpenses() async {
    final response = await http.get(Uri.parse('$baseUrl/expenses'));
    if (response.statusCode == 200) {
      List data = json.decode(response.body); 
      return data.map((item) => Expense.fromJson(item)).toList();
    } else {
      print('Error GET: ${response.body}');
      throw Exception('Failed to load data: ${response.statusCode}');
    }
  }

  // 2. إنشاء مصروف
  Future<void> createExpense(Expense expense) async {
    final response = await http.post(
      Uri.parse('$baseUrl/expenses'),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(expense.toJson()),
    );
    if (response.statusCode != 201) {
      print('Error POST: ${response.body}');
      throw Exception('Failed to add: ${response.statusCode}');
    }
  }

  // 3. حذف مصروف
  Future<void> deleteExpense(dynamic id) async { 
    final response = await http.delete(Uri.parse('$baseUrl/expenses/$id'));
    if (response.statusCode != 200) {
      print('Error DELETE: ${response.body}');
      throw Exception('Failed to delete: ${response.statusCode}');
    }
  }
}