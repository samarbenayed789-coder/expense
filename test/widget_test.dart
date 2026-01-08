import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:expense/main.dart';
import 'package:expense/expense_provider.dart';

void main() {
  testWidgets('Smoke test with provider', (WidgetTester tester) async {
    await tester.pumpWidget(
    ChangeNotifierProvider(
         create: (_) => ExpenseProvider(),  // ← provider متاعك
          child: MyApp(),
                       ),
    );

    // Verify that initial UI is correct
    expect(find.text('0'), findsOneWidget); // حسب ما عندك في HomePage
    expect(find.text('1'), findsNothing);

    // Example: Tap the FloatingActionButton
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    // Verify expected result after tap
    expect(find.text('0'), findsNothing);
  });
}
