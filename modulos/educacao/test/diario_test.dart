import 'package:educacao/educacao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucleo/nucleo.dart';

void main() {
  testWidgets('abre DiarioTela, confere indicadores e alterna modo notas', (tester) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          hojeProvider.overrideWithValue(DateTime(2026, 11, 26, 9)),
        ],
        child: const MaterialApp(
          home: Scaffold(
            body: DiarioTela(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Diário de classe'), findsOneWidget);
    expect(find.text('Aulas registradas'), findsOneWidget);
    expect(find.text('Pendências de supervisão'), findsOneWidget);

    // Alterna para modo notas em tabela
    await tester.tap(find.text('Lançar notas em tabela'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Lançamento de notas bimestrais'), findsOneWidget);
  });
}
