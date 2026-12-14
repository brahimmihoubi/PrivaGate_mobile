import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:himayagate_mobile/core/widgets/curved_bottom_nav_bar.dart';

void main() {
  testWidgets(
      'CurvedBottomNavBar renders all items, animates active notch, and invokes onTap',
      (WidgetTester tester) async {
    var selected = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) {
            return Scaffold(
              body: Center(child: Text('Tab $selected')),
              bottomNavigationBar: CurvedBottomNavBar(
                currentIndex: selected,
                onTap: (idx) => setState(() => selected = idx),
                items: const [
                  CurvedNavItem(
                    icon: Icons.dashboard_outlined,
                    activeIcon: Icons.dashboard_rounded,
                    label: 'Overview',
                  ),
                  CurvedNavItem(
                    icon: Icons.shield_outlined,
                    activeIcon: Icons.shield_rounded,
                    label: 'Shield',
                  ),
                  CurvedNavItem(
                    icon: Icons.analytics_outlined,
                    activeIcon: Icons.analytics_rounded,
                    label: 'Eval Lab',
                  ),
                  CurvedNavItem(
                    icon: Icons.admin_panel_settings_outlined,
                    activeIcon: Icons.admin_panel_settings_rounded,
                    label: 'Governance',
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );

    expect(find.text('Overview'), findsOneWidget);
    expect(find.text('Shield'), findsOneWidget);
    expect(find.text('Eval Lab'), findsOneWidget);
    expect(find.text('Governance'), findsOneWidget);
    expect(find.byIcon(Icons.dashboard_rounded), findsOneWidget);

    await tester.tap(find.text('Governance'));
    await tester.pumpAndSettle();

    expect(selected, 3);
    expect(find.text('Tab 3'), findsOneWidget);
    expect(find.byIcon(Icons.admin_panel_settings_rounded), findsOneWidget);
  });
}
