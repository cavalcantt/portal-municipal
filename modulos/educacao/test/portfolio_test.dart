import 'package:educacao/educacao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucleo/nucleo.dart';

void main() {
  testWidgets('abre PortfolioTela e alterna cápsula para cobertura BNCC', (tester) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [hojeProvider.overrideWithValue(DateTime(2026, 11, 26, 9))],
        child: const MaterialApp(home: Scaffold(body: PortfolioTela())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Portfólio Infantil (BNCC)'), findsOneWidget);
    expect(find.text('Novo registro'), findsOneWidget);
    expect(find.text('Cobertura BNCC'), findsOneWidget);

    await tester.tap(find.text('Cobertura BNCC'));
    await tester.pumpAndSettle();
    expect(find.textContaining('EO · O eu, o outro e o nós'), findsOneWidget);
  });
}
