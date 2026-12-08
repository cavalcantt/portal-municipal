import 'package:educacao/educacao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucleo/nucleo.dart';

void main() {
  testWidgets('abre MapaRedeTela, confere camadas, mapa e inspeção de escola', (tester) async {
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
            body: MapaRedeTela(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mapa Territorial da Rede'), findsOneWidget);
    expect(find.text('Todas as Escolas'), findsOneWidget);
    expect(find.text('Risco de Evasão'), findsWidgets);
    expect(find.text('Fila da Creche'), findsOneWidget);
    expect(find.text('Transporte Escolar'), findsOneWidget);

    // Confere se as métricas da escola selecionada aparecem
    expect(find.text('Matriculados'), findsOneWidget);
    expect(find.text('Presença Média'), findsOneWidget);

    // Alterna para camada de Fila da Creche
    final botaoFila = find.text('Fila da Creche');
    await tester.tap(botaoFila);
    await tester.pumpAndSettle();

    expect(find.text('Fila da Creche'), findsWidgets);

    // Testa expansão do mapa em tela cheia e botão Recolher
    final botaoExpandir = find.byTooltip('Expandir mapa em tela cheia');
    expect(botaoExpandir, findsOneWidget);
    await tester.tap(botaoExpandir);
    await tester.pumpAndSettle();

    expect(find.text('Recolher'), findsOneWidget);
    await tester.tap(find.text('Recolher'));
    await tester.pumpAndSettle();
  });
}
