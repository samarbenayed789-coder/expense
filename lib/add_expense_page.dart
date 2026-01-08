// في ملف lib/add_expense_page.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'expense_provider.dart'; // ✅ تصحيح المسار

class AddExpensePage extends StatefulWidget {
  const AddExpensePage({super.key});

  @override
  _AddExpensePageState createState() => _AddExpensePageState();
}

class _AddExpensePageState extends State<AddExpensePage> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  String? _selectedCategory;

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _submitData(BuildContext context) async {
    final enteredTitle = _titleController.text;
    final enteredAmount = double.tryParse(_amountController.text) ?? 0.0;
    final provider = Provider.of<ExpenseProvider>(context, listen: false); 

    if (enteredTitle.isEmpty || enteredAmount <= 0 || _selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid title, amount, and select a category.')),
      );
      return;
    }
    
    try {
      await provider.addExpense(
        enteredTitle,
        enteredAmount,
        _selectedCategory!,
      );
      Navigator.of(context).pop(); 

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add expense. Error: ${e.toString()}')),
      );
      debugPrint('API Error: $e'); 
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ExpenseProvider>(context); 
    
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add New Expense"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: _amountController,
              decoration: const InputDecoration(labelText: 'Amount (€)'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            
            const SizedBox(height: 20),

            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Category'),
              value: _selectedCategory,
              items: provider.availableCategories.map((String category) {
                return DropdownMenuItem<String>(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (String? newValue) {
                setState(() {
                  _selectedCategory = newValue;
                });
              },
              validator: (value) {
                if (value == null) return 'Please select a category';
                return null;
              },
            ),
            
            const SizedBox(height: 30),
            
            ElevatedButton(
              onPressed: () => _submitData(context),
              child: const Text('Add Expense'),
            ),
          ],
        ),
      ),
    );
  }
}