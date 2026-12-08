import 'package:educacao/educacao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucleo/nucleo.dart';

void main() {
  testWidgets('abre a tela de risco de evasão, confere indicadores e ajuda', (tester) async {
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
            body: RiscoEvasaoTela(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Título e subtítulo
    expect(find.text('Risco de evasão'), findsOneWidget);
    expect(find.textContaining('Monitoramento da frequência e busca ativa'), findsOneWidget);

    // Indicadores do topo
    expect(find.text('Risco crítico'), findsWidgets);
    expect(find.text('Risco alto'), findsWidgets);
    expect(find.text('Bolsa Família em risco'), findsOneWidget);
    expect(find.text('Buscas ativas ativas'), findsOneWidget);

    // Passo a passo "Como funciona"
    expect(find.text('Como funciona'), findsOneWidget);
    await tester.tap(find.text('Como funciona'));
    await tester.pumpAndSettle();
    expect(find.text('Passo 1 de 4'), findsOneWidget);
    expect(find.text('Risco de evasão escolar'), findsOneWidget);

    await tester.tap(find.text('Próximo'));
    await tester.pumpAndSettle();
    expect(find.text('Passo 2 de 4'), findsOneWidget);
    expect(find.text('Indicadores de risco'), findsOneWidget);

    // Fecha a ajuda pelo botão fechar
    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    // Filtros rápidos
    expect(find.text('Todos'), findsOneWidget);
    await tester.tap(find.text('Bolsa Família').first);
    await tester.pumpAndSettle();

    // Disparar aviso à família se houver botão
    final botaoAviso = find.text('Avisar família');
    if (botaoAviso.evaluate().isNotEmpty) {
      await tester.tap(botaoAviso.first);
      await tester.pumpAndSettle();
      expect(find.textContaining('Aviso automático enviado'), findsOneWidget);
    }
  });

  test('cálculo de risco de evasão gera pontuação e motivos coerentes', () {
    final hoje = DateTime(2026, 11, 26);
    final container = ProviderContainer(overrides: [hojeProvider.overrideWithValue(hoje)]);
    addTearDown(container.dispose);
    final rede = container.read(redeProvider);
    final alunoCritico = rede.alunos.firstWhere((a) => a.frequencia < .70, orElse: () => rede.alunos.first);
    final risco = calcularRiscoAluno(alunoCritico, rede);

    expect(risco.pontuacao, inInclusiveRange(0, 100));
    expect(risco.motivos, isNotEmpty);
    expect(risco.escola.nome, isNotEmpty);
    expect(risco.turma.nome, isNotEmpty);
  });
}
