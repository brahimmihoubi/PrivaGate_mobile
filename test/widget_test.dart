import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:privagate_mobile/core/config/api_constants.dart';
import 'package:privagate_mobile/core/config/runtime_config.dart';
import 'package:privagate_mobile/core/l10n/locale_controller.dart';
import 'package:privagate_mobile/injection_container.dart';
import 'package:privagate_mobile/main.dart';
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

    await tester.pumpWidget(const PrivaGateApp(skipSplash: true));
    await tester.pumpAndSettle();

    expect(find.text('PRIVAGATE'), findsOneWidget);
    expect(find.text('BNA-DZ'), findsOneWidget);

    await tester.ensureVisible(find.text('BNA-DZ'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('BNA-DZ'));
    await tester.pumpAndSettle();

    // Tab 0: Home Overview (Default landing screen)
    expect(find.text('QUICK ACTIONS'), findsOneWidget);
    expect(find.text('OVERVIEW'), findsOneWidget);
    expect(find.text('Protect a Document'), findsOneWidget);

    // Navigate to Tab 1: Shield via the hero CTA
    await tester.tap(find.text('Protect a Document'));
    await tester.pumpAndSettle();

    // Tab 1: Shield Step 1 (Source Input) -> Step 2 (Protection Level) -> Scan
    expect(find.text('Choose Protection Level'), findsOneWidget);
    await tester.tap(find.text('Choose Protection Level'));
    await tester.pumpAndSettle();

    expect(find.text('Protect Document'), findsOneWidget);
    expect(find.text('Personal'), findsOneWidget);
    expect(find.text('Financial'), findsOneWidget);
    expect(find.text('Strict'), findsOneWidget);

    // Go back to Step 1 and switch to OpenCV Scan view inside Shield tab
    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Scan'));
    await tester.pumpAndSettle();
    expect(find.text('OpenCV Document Alignment'), findsOneWidget);

    // Tab 2: Vault (Ephemeral Vault)
    await tester.tap(find.text('Vault').last);
    await tester.pumpAndSettle();
    expect(find.text('Ephemeral Vault'), findsOneWidget);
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

    // Open modern PrivagateDrawer from the streamlined AppBar menu button
    await tester.tap(find.byTooltip('Open navigation menu').last);
    await tester.pumpAndSettle();
    expect(find.text('WORKSPACE'), findsOneWidget);
    expect(find.text('LANGUAGE'), findsOneWidget);
    expect(find.text('اللغة'), findsOneWidget);
    expect(find.text('Sign Out'), findsOneWidget);

    // Switch language to FR inside the drawer -> verify live French UI updates!
    await tester.ensureVisible(find.text('Français'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Français'));
    await tester.pumpAndSettle();
    expect(sl<RuntimeConfig>().languageCode, 'FR');
    expect(find.text('Se déconnecter'), findsOneWidget);

    // Navigate back to Shield Workspace via the French drawer item
    await tester.ensureVisible(find.text('Espace de protection'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Espace de protection'));
    await tester.pumpAndSettle();
    expect(find.text('Alignement de document OpenCV'), findsOneWidget);
    expect(find.text('Protection'), findsOneWidget);
    expect(find.text('Coffre'), findsOneWidget);
    expect(find.text('Audit'), findsOneWidget);
    expect(find.text('Paramètres'), findsOneWidget);

    // Verify Policy & Audit tab is also live-translated to French
    await tester.tap(find.text('Audit'));
    await tester.pumpAndSettle();
    expect(find.text('Politique & Audit'), findsOneWidget);
    expect(find.text('Conforme • Lois 18-07 & 25-11'), findsOneWidget);

    // Open drawer and switch to Arabic (عربي) -> verify live Arabic + RTL!
    await tester.tap(
      find
          .descendant(
            of: find.byTooltip('Open navigation menu'),
            matching: find.byType(InkWell),
          )
          .hitTestable()
          .first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Se déconnecter'), findsOneWidget);
    final drawerScrollable = find.descendant(
      of: find.byType(Drawer),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('عربي'),
      120,
      scrollable: drawerScrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('عربي'));
    await tester.pumpAndSettle();

    expect(sl<RuntimeConfig>().languageCode, 'AR');
    expect(sl<LocaleController>().isRtl, isTrue);
    expect(find.text('تسجيل الخروج'), findsOneWidget);

    // Navigate to Shield tab via Arabic drawer item and verify Arabic NavBar + RTL
    await tester.scrollUntilVisible(
      find.text('مساحة الحماية'),
      -120,
      scrollable: drawerScrollable,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('مساحة الحماية'));
    await tester.pumpAndSettle();

    final shieldContext = tester.element(find.text('الحماية'));
    expect(Directionality.of(shieldContext), TextDirection.rtl);
    expect(find.text('الحماية'), findsOneWidget);
    expect(find.text('الخزنة'), findsOneWidget);
    expect(find.text('التدقيق'), findsOneWidget);
    expect(find.text('الإعدادات'), findsOneWidget);
    expect(find.text('محاذاة الوثيقة عبر OpenCV'), findsOneWidget);

    // Verify Policy & Audit tab is live-translated to Arabic
    await tester.tap(find.text('التدقيق'));
    await tester.pumpAndSettle();
    expect(find.text('السياسة والتدقيق'), findsOneWidget);
    expect(find.text('متوافق • القانون 18-07 و 25-11'), findsOneWidget);
  });
}
