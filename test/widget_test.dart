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
      'PRIVAGATE boots to LoginPage, signs into BNA-DZ, and navigates all 4 tabs (Shield, Vault, Policy, Settings)',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const HimayaGateApp(skipSplash: true));
    await tester.pumpAndSettle();

    expect(find.text('PRIVAGATE'), findsOneWidget);
    expect(find.text('BNA-DZ'), findsOneWidget);

    await tester.ensureVisible(find.text('BNA-DZ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('BNA-DZ'));
    await tester.pumpAndSettle();

    // Tab 1: Shield (File view + 3 protection levels + Scan switcher)
    expect(find.text('Protect Document'), findsOneWidget);
    expect(find.text('Personal'), findsOneWidget);
    expect(find.text('Financial'), findsOneWidget);
    expect(find.text('Strict'), findsOneWidget);

    // Switch to OpenCV Scan view inside Shield tab
    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();
    expect(find.text('OpenCV Document Alignment'), findsOneWidget);

    // Tab 2: Vault (Ephemeral Vault)
    await tester.tap(find.text('Vault').last);
    await tester.pumpAndSettle();
    expect(find.text('Ephemeral Vault • الخزنة المؤقتة'), findsOneWidget);
    expect(find.text('Extrait_CCP_Benali.pdf'), findsOneWidget);

    // Tab 3: Policy (Policy & Audit)
    await tester.tap(find.text('Policy'));
    await tester.pumpAndSettle();
    expect(find.text('Policy & Audit'), findsOneWidget);
    expect(find.text('Compliant • Law 18-07 & 25-11'), findsOneWidget);
    expect(find.text('Digitally Certified'), findsOneWidget);

    // Tab 4: Settings (Gateway Controls & Runtime Connectivity)
    await tester.tap(find.text('Settings'));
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
