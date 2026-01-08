// في ملف lib/expense_card.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; 
import '../expense_model.dart';
import '../expense_provider.dart'; 

class ExpenseCard extends StatelessWidget {
  final Expense expense;

  const ExpenseCard({super.key, required this.expense});

  @override
  Widget build(BuildContext context) {
    // نستخدم listen: false لأننا لا نحتاج لإعادة بناء الواجهة عند الحذف
    final provider = Provider.of<ExpenseProvider>(context, listen: false); 
    
    List<String> categories = [];
    if (expense.category.isNotEmpty) {
      categories = expense.category.split(','); 
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      child: ListTile(
        title: Text(expense.title),
        subtitle: Text(categories.join(' • ')),
        
        // 🛑 إضافة زر الحذف والمبلغ في نهاية البطاقة
        trailing: Row(
          mainAxisSize: MainAxisSize.min, // مهم جداً: لتحديد عرض الـ Row
          children: [
            // النص الأصلي للمبلغ
            Text("${expense.amount.toStringAsFixed(2)} €"), 
            
            const SizedBox(width: 10),

            // 🛑 زر الحذف
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () {
                // التأكد من أن الـ ID ليس فارغاً (يجب أن يكون موجوداً بعد جلبه من الـ API)
                if (expense.id != null) {
                  // استدعاء دالة الحذف في الـ Provider
                  provider.deleteExpense(expense.id!); 
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}