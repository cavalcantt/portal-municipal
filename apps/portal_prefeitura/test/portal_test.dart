import 'package:educacao/educacao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucleo/nucleo.dart';
import 'package:portal_prefeitura/main.dart';
import 'package:portal_prefeitura/municipios.dart';

Future<void> abrir(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1440, 1000);
  tester.view.devicePixelRatio = 1;
  // sem animação nos testes (o pulso dos alertas repete para sempre)
  tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        municipioProvider.overrideWithValue(municipioAtual),
        hojeProvider.overrideWithValue(DateTime(2026, 11, 26, 9)),
      ],
      child: const PortalPrefeituraApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('entra como secretária e cai no painel da Educação', (tester) async {
    await abrir(tester);
    expect(find.text('Prefeitura de Guararapes'), findsOneWidget);
    await tester.tap(find.text('Ana Paula Ribeiro'));
    await tester.pumpAndSettle();
    expect(find.text('Bom dia, Ana'), findsOneWidget);
    expect(find.text('Alunos matriculados'), findsOneWidget);
    expect(find.text('Frequência por escola'), findsOneWidget);
  });

  testWidgets('o "Como funciona" abre o passo a passo e avança', (tester) async {
    await abrir(tester);
    await tester.tap(find.text('Ana Paula Ribeiro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Como funciona'));
    await tester.pumpAndSettle();
    expect(find.text('Passo 1 de 5'), findsOneWidget);
    await tester.tap(find.text('Próximo'));
    await tester.pumpAndSettle();
    expect(find.text('Os números principais'), findsOneWidget);
  });

  testWidgets('módulo não contratado aparece com cadeado', (tester) async {
    await abrir(tester);
    await tester.tap(find.text('Ana Paula Ribeiro'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Saúde'), 100, scrollable: find.byType(Scrollable).first);
    expect(find.text('Saúde'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline_rounded), findsWidgets);
  });

  testWidgets('novo pedido de vaga em passos com preenchimento rápido', (tester) async {
    await abrir(tester);
    await tester.tap(find.text('Ana Paula Ribeiro'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Vagas e matrícula'), 150, scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Vagas e matrícula').first);
    await tester.pumpAndSettle();
    final antes = tester.widgetList(find.text('Laura Martins Ribeiro')).length;
    await tester.tap(find.text('Novo pedido'));
    await tester.pumpAndSettle();
    expect(find.text('Novo pedido de vaga'), findsOneWidget);
    await tester.tap(find.text('Preenchimento rápido'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Próximo'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Confira antes de concluir'), findsOneWidget);
    await tester.tap(find.text('Concluir'));
    await tester.pumpAndSettle();
    expect(find.text('Novo pedido de vaga'), findsNothing);
    expect(tester.widgetList(find.text('Laura Martins Ribeiro')).length, antes + 1);
  });

  test('matrícula automática respeita prioridade, idade e vaga livre', () {
    final hoje = DateTime(2026, 11, 26);
    final container = ProviderContainer(overrides: [hojeProvider.overrideWithValue(hoje)]);
    addTearDown(container.dispose);
    final rede = container.read(redeProvider);
    final antes = container.read(filaVagasProvider);
    final n = container.read(filaVagasProvider.notifier).encaixar();
    final depois = container.read(filaVagasProvider);
    expect(n, greaterThan(0));
    for (final p in depois.where((p) => p.situacao == SituacaoPedido.encaixado)) {
      expect(rede.escola(p.escolaSugeridaId!).tipo, isNot(TipoEscola.emeb));
    }
    expect(depois.length, antes.length);
  });
}
