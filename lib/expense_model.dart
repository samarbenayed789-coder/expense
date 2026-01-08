// في ملف lib/expense_model.dart (أو lib/models/expense_model.dart)
import 'package:flutter/material.dart'; // نحتاجها لـ debugPrint

class Expense {
  final String? id; 
  final String title;
  final double amount;
  final String category;
  final DateTime date;

  Expense({
    this.id, 
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
  });

  // 2. دالة الجلب (fromJson - تصحيح التاريخ)
  factory Expense.fromJson(Map<String, dynamic> json) {
    // 🛑 تصحيح FormatException: إضافة try-catch للتعامل مع التاريخ الفاسد
    DateTime parsedDate;
    try {
      parsedDate = DateTime.parse(json['date'].toString()); 
    } catch (e) {
      debugPrint("Warning: Invalid date format found. Using current date.");
      parsedDate = DateTime.now(); 
    }
    
    return Expense(
      id: json['id'] as String?, 
      title: json['title'] as String,
      // ✅ التعامل المرن مع المبلغ (String to double)
      amount: double.tryParse(json['amount'].toString()) ?? 0.0, 
      category: json['category'] as String,
      date: parsedDate, 
    );
  }

  // 3. دالة الإرسال (toJson - لحل خطأ 400)
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      // 🛑 الحل لخطأ 400: تحويل المبلغ إلى String قبل الإرسال
      'amount': amount.toString(), 
      'category': category,
      'date': date.toIso8601String(),
    };
  }
}