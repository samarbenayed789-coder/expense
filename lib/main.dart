// في ملف lib/main.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// ✅ الـ Imports كلها مباشرة بدون مجلد pages/
import 'expense_provider.dart';
import 'home_page.dart';        
import 'add_expense_page.dart'; 
import 'statistics_page.dart';  
import 'settings_page.dart';    

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => ExpenseProvider()..loadExpenses(), 
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ExpenseProvider>(context);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: provider.isDarkMode ? ThemeData.dark() : ThemeData.light(),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomePage(), 
        '/add': (context) => const AddExpensePage(),
        '/stats': (context) => const StatisticsPage(), 
        '/settings': (context) => const SettingsPage(), 
      },
    );
  }
}