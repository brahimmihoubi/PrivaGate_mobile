import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:himayagate_mobile/core/widgets/curved_bottom_nav_bar.dart';

void main() {
  testWidgets(
      'CurvedBottomNavBar.privagate renders all 4 PRIVAGATE tabs, animates active notch, and invokes onTap',
      (WidgetTester tester) async {
    var selected = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            return Scaffold(
              body: Center(child: Text('Tab $selected')),
              bottomNavigationBar: CurvedBottomNavBar.privagate(
                currentIndex: selected,
                onTap: (idx) => setState(() => selected = idx),
              ),
            );
          },
        ),
      ),
    );

    expect(find.text('Shield'), findsOneWidget);
    expect(find.text('Vault'), findsOneWidget);
    expect(find.text('Policy'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.byIcon(Icons.shield_rounded), findsOneWidget);

    await tester.tap(find.text('Policy'));
    await tester.pumpAndSettle();

    expect(selected, 2);
    expect(find.text('Tab 2'), findsOneWidget);
    expect(find.byIcon(Icons.verified_user_rounded), findsOneWidget);
  });
}
