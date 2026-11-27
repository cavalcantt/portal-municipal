import 'package:educacao/educacao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucleo/nucleo.dart';

void main() {
  testWidgets('abre InclusaoTela com mapa sensorial, metas PEI e currículo adaptado', (tester) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [hojeProvider.overrideWithValue(DateTime(2026, 11, 26, 9))],
        child: const MaterialApp(home: Scaffold(body: InclusaoTela())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Educação inclusiva'), findsOneWidget);
    expect(find.text('Comunicação e Fala'), findsOneWidget);
    expect(find.text('Currículo Adaptado'), findsOneWidget);

    await tester.ensureVisible(find.text('Currículo Adaptado'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Currículo Adaptado'));
    await tester.pumpAndSettle();
    expect(find.text('Adaptações Curriculares Ativas'), findsOneWidget);

    await tester.tap(find.text('PTI Clínica'));
    await tester.pumpAndSettle();
    expect(find.text('Integrar PTI'), findsOneWidget);

    await tester.tap(find.text('Diário AEE'));
    await tester.pumpAndSettle();
    expect(find.text('Registrar dia'), findsOneWidget);
  });
}
