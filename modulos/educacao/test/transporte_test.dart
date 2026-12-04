import 'package:educacao/educacao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucleo/nucleo.dart';

void main() {
  testWidgets('abre TransporteEscolarTela, confere rotas, mapa e itinerário', (tester) async {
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
            body: TransporteEscolarTela(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Transporte Escolar & Frotas'), findsOneWidget);
    expect(find.text('Rotas em operação'), findsOneWidget);
    expect(find.text('Alunos no transporte'), findsOneWidget);
    expect(find.text('Veículos ativos'), findsOneWidget);

    // Confere se as linhas aparecem
    expect(find.text('ROT-01'), findsOneWidget);
    expect(find.text('ROT-02'), findsOneWidget);

    // Confere itinerário da rota selecionada
    expect(find.textContaining('Itinerário & Pontos de Parada'), findsOneWidget);
    expect(find.text('Chamada no Ônibus (QR Code / NFC)'), findsOneWidget);

    // Testa alternância de rota
    final cardRota2 = find.text('ROT-02');
    await tester.tap(cardRota2);
    await tester.pumpAndSettle();

    expect(find.text('Micro-ônibus 02 (AUR-9A10)'), findsOneWidget);
  });
}
