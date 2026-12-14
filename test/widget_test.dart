import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:himayagate_mobile/core/config/api_constants.dart';
import 'package:himayagate_mobile/core/config/runtime_config.dart';
import 'package:himayagate_mobile/injection_container.dart';
import 'package:himayagate_mobile/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() async {
    await sl.reset();
    SharedPreferences.setMockInitialValues({});
    await initDependencies();
    await sl<RuntimeConfig>().updateApiMode(ApiMode.mock);
  });

  testWidgets(
      'HimayaGateApp boots to LoginPage, signs into BNA-DZ, and navigates all 4 MainShellPage tabs',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const HimayaGateApp(skipSplash: true));
    await tester.pumpAndSettle();

    expect(find.text('HimayaGate'), findsOneWidget);
    expect(find.text('BNA-DZ'), findsOneWidget);
    expect(find.text('CPA-DZ'), findsOneWidget);
    expect(find.text('AGB-DZ'), findsOneWidget);

    // Scroll to quick sandbox demo login chip for BNA-DZ -> navigates to MainShellPage
    await tester.ensureVisible(find.text('BNA-DZ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('BNA-DZ'));
    await tester.pumpAndSettle();

    // Tab 1: Overview (HomeDashboardPage)
    expect(find.text('BNA — Sandbox Demo'), findsOneWidget);
    expect(find.text('Quick Actions'), findsOneWidget);

    // Tab 2: Shield (ShieldInputPage)
    await tester.tap(find.text('Shield'));
    await tester.pumpAndSettle();
    expect(find.text('Shield Text Before AI Use'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);

    // Tab 3: Eval Lab (EvaluationLabPage)
    await tester.tap(find.text('Eval Lab'));
    await tester.pumpAndSettle();
    expect(find.text('Detection & Utility Loss Lab'), findsOneWidget);

    // Tab 4: Governance (GovControlPage)
    await tester.tap(find.text('Governance'));
    await tester.pumpAndSettle();
    expect(find.text('Global Protection Gateway'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Demo & Connectivity Settings'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Demo & Connectivity Settings'), findsOneWidget);
  });
}
