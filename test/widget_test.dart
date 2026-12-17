import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vasool_pro/core/widgets/glass_card.dart';
import 'package:vasool_pro/core/widgets/stat_card.dart';

void main() {
  group('Core Widgets Tests', () {
    testWidgets('StatCard renders label, value and icon', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: StatCard(
              label: 'Total Collection',
              value: '₹10,000',
              icon: Icons.payments,
            ),
          ),
        ),
      );

      expect(find.text('Total Collection'), findsOneWidget);
      expect(find.text('₹10,000'), findsOneWidget);
      expect(find.byIcon(Icons.payments), findsOneWidget);
    });

    testWidgets('GlassCard handles tap', (WidgetTester tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GlassCard(
              onTap: () => tapped = true,
              child: const Text('Tap Me'),
            ),
          ),
        ),
      );

      expect(find.text('Tap Me'), findsOneWidget);
      await tester.tap(find.text('Tap Me'));
      expect(tapped, isTrue);
    });
  });
}
