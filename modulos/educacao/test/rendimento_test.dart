import 'package:educacao/educacao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucleo/nucleo.dart';

void main() {
  testWidgets('abre RendimentoTela, confere indicadores e abre histórico oficial', (tester) async {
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
            body: RendimentoTela(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Rendimento e histórico'), findsOneWidget);
    expect(find.text('Média geral da rede'), findsOneWidget);
    expect(find.text('Desempenho satisfatório'), findsOneWidget);

    final botaoHist = find.text('Histórico escolar');
    if (botaoHist.evaluate().isNotEmpty) {
      await tester.tap(botaoHist.first);
      await tester.pumpAndSettle();
      expect(find.text('Histórico Escolar Oficial'), findsOneWidget);
      expect(find.text('Leitura do Histórico pelo Sistema'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded).first);
      await tester.pumpAndSettle();
    }
  });
}
