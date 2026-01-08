// في ملف lib/statistics_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart'; // ✅ لاستخدام المخطط الدائري
import 'expense_provider.dart';
import 'package:intl/intl.dart'; // ✅ لتنسيق العملة

class StatisticsPage extends StatelessWidget {
  const StatisticsPage({super.key});

  // دالة لمطابقة الألوان مع الفئات
  Color getColorForCategory(String category) {
    switch (category) {
      case 'Food':
        return Colors.green.shade600;
      case 'Transport':
        return Colors.blue.shade600;
      case 'Bills':
        return Colors.red.shade600;
      case 'Entertainment':
        return Colors.purple.shade600;
      default:
        return Colors.grey.shade600;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ExpenseProvider>(
      builder: (context, provider, child) {
        final totals = provider.totalsByCategory();
        final totalOverall = totals.values.fold(0.0, (sum, amount) => sum + amount);
        final todayTotal = provider.todayTotal;
        final formatter = NumberFormat.currency(locale: 'fr_FR', symbol: '€');
        
        // تحويل المجاميع إلى بيانات مناسبة للمخطط الدائري
        List<PieChartSectionData> pieSections = [];
        int index = 0;
        
        totals.forEach((category, amount) {
          final isTouched = index == 0; // تمييز أول قسم (يمكن تعديله لاحقاً)
          final percentage = (amount / totalOverall) * 100;

          pieSections.add(
            PieChartSectionData(
              color: getColorForCategory(category),
              value: amount,
              title: totalOverall > 0 ? '${percentage.toStringAsFixed(1)}%' : '0%',
              radius: isTouched ? 100 : 90,
              titleStyle: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          );
          index++;
        });

        return Scaffold(
          appBar: AppBar(
            title: const Text('Statistics'),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. إجمالي اليوم (Today's Total)
                Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Today\'s Total',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          formatter.format(todayTotal),
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),
                const Text(
                  'Expenses by Category',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                // 2. المخطط الدائري (Pie Chart)
                if (totalOverall > 0)
                  Container(
                    height: 250,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: PieChart(
                      PieChartData(
                        sections: pieSections,
                        borderData: FlBorderData(show: false),
                        sectionsSpace: 0,
                        centerSpaceRadius: 40,
                      ),
                    ),
                  )
                else
                  const Center(child: Text("No expenses recorded yet.")),
                  
                const SizedBox(height: 20),

                // 3. مؤشر الألوان والمجاميع
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: totals.length,
                  itemBuilder: (context, i) {
                    final category = totals.keys.elementAt(i);
                    final amount = totals.values.elementAt(i);
                    final percentage = (amount / totalOverall) * 100;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Row(
                        children: [
                          // مؤشر اللون
                          Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: getColorForCategory(category),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // اسم الفئة والنسبة
                          Text(
                            '$category (${percentage.toStringAsFixed(1)}%)',
                            style: const TextStyle(fontSize: 16),
                          ),
                          const Spacer(),
                          // المبلغ الإجمالي للفئة
                          Text(
                            formatter.format(amount),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}