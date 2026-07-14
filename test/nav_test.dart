import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:vesta/features/dashboard/dashboard_screen.dart';
import 'package:vesta/features/history/history_screen.dart';
import 'package:vesta/features/statistics/statistics_screen.dart';

void main() {
  testWidgets('Bottom nav switches screens', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    
    // initially dashboard content is shown
    expect(find.text('Total Balance'), findsOneWidget);
    expect(find.byType(HistoryScreen), findsNothing);
    
    // Tap History
    await tester.tap(find.byIcon(Icons.history).last);
    await tester.pumpAndSettle();
    
    // HistoryScreen should be visible
    expect(find.byType(HistoryScreen), findsOneWidget);
    
    // Tap Statistics
    await tester.tap(find.byIcon(Icons.bar_chart).last);
    await tester.pumpAndSettle();
    
    expect(find.byType(StatisticsScreen), findsOneWidget);
  });
}
