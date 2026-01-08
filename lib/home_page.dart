// في ملف lib/home_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'expense_provider.dart'; 
import 'expense_card.dart';     // ✅ استيراد بطاقة المصروفات

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? selectedCategory;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ExpenseProvider>(context);

    final filtered = selectedCategory == null
        ? provider.expenses
        : provider.expenses.where((e) => e.category == selectedCategory).toList();

    return Scaffold(
      appBar: AppBar(title: const Text("API Expenses")),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue),
              child: Text('Expense Tracker', style: TextStyle(color: Colors.white, fontSize: 24)),
            ),
            ListTile(
              title: const Text('Statistics'),
              leading: const Icon(Icons.show_chart),
              onTap: () {
                Navigator.pop(context); 
                Navigator.pushNamed(context, '/stats');
              },
            ),
            ListTile(
              title: const Text('Settings'),
              leading: const Icon(Icons.settings),
              onTap: () {
                Navigator.pop(context); 
                Navigator.pushNamed(context, '/settings');
              },
            ),
          ],
        ),
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                DropdownButton<String?>(
                  hint: const Text("Filter by Category"),
                  value: selectedCategory,
                  items: [null, ...provider.usedCategories].map((c) {
                    return DropdownMenuItem(value: c, child: Text(c ?? "All"));
                  }).toList(),
                  onChanged: (val) => setState(() => selectedCategory = val),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      final e = filtered[i];
                      return Dismissible( 
                        key: ValueKey(e.id),
                        onDismissed: (direction) {
                          if (e.id != null) {
                            provider.deleteExpense(e.id!);
                          }
                        },
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        child: ExpenseCard(expense: e), 
                      );
                    },
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.pushNamed(context, '/add'),
        child: const Icon(Icons.add),
      ),
    );
  }
}