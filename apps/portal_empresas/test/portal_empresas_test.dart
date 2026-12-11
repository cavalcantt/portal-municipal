import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo/nucleo.dart';
import 'package:portal_empresas/catalogo.dart';
import 'package:portal_empresas/integracoes.dart';
import 'package:portal_empresas/main.dart';
import 'package:portal_empresas/organizacoes.dart';

Future<void> abrir(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1440, 1000);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        organizacaoProvider.overrideWithValue(organizacaoAtual),
        hojeProvider.overrideWithValue(DateTime(2026, 11, 27, 15)),
        ...integracoes,
      ],
      child: const PortalEmpresasApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('entra como diretoria e cai no painel do estoque', (tester) async {
    await abrir(tester);
    expect(find.text('Cardassi'), findsWidgets);
    await tester.tap(find.text('Guilherme Cardassi'));
    await tester.pumpAndSettle();
    expect(find.text('Painel do estoque'), findsWidgets);
    expect(find.text('Valor em estoque'), findsOneWidget);
    expect(find.text('Agora no estoque'), findsOneWidget);
  });

  testWidgets('todas as telas dos módulos abrem sem erro', (tester) async {
    await abrir(tester);
    await tester.tap(find.text('Guilherme Cardassi'));
    await tester.pumpAndSettle();
    final ctx = tester.element(find.byType(Scaffold).first);
    // só os módulos do contrato (hoje a Cardassi tem só o estoque)
    for (final m in catalogoModulos.values.where((m) => organizacaoAtual.contratou(m.id))) {
      for (final tela in m.todasAsTelas.where((t) => t.mostrarNoMenu)) {
        GoRouter.of(ctx).go(tela.caminho);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: tela.caminho);
        expect(find.text(tela.titulo), findsWidgets, reason: tela.caminho);
      }
    }
  });

  testWidgets('painel do estoque: números e atenção no topo, gráficos trocam a página', (tester) async {
    await abrir(tester);
    await tester.tap(find.text('Guilherme Cardassi'));
    await tester.pumpAndSettle();
    expect(find.text('Valor em estoque'), findsOneWidget);
    expect(find.text('Precisa de atenção'), findsOneWidget);
    expect(find.text('Agora no estoque'), findsOneWidget);
    await tester.dragUntilVisible(find.text('Ver em gráficos'), find.byType(ListView).last, const Offset(0, -300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ver em gráficos'));
    await tester.pumpAndSettle();
    expect(find.text('Entrou hoje'), findsOneWidget);
    await tester.dragUntilVisible(find.text('Ver gráficos'), find.byType(ListView).last, const Offset(0, 300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ver gráficos'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Precisa de atenção'), findsNothing);
    await tester.dragUntilVisible(find.text('Quem mais consome'), find.byType(ListView).last, const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Onde está o dinheiro'), findsOneWidget);
    expect(find.text('Saúde por categoria'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('placa de saída: abre a operação, tira, confere e lança o ajuste', (tester) async {
    await abrir(tester);
    await tester.tap(find.text('Guilherme Cardassi'));
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/i/EST-0002');
    await tester.pumpAndSettle();
    expect(find.text('Saída de material'), findsWidgets);
    expect(find.textContaining('Almoxarifado central'), findsWidgets);
    await tester.enterText(find.widgetWithText(TextField, 'Qual item? (número ou nome)'), '29');
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('29 · Máscara PFF2'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Tirar 1'));
    await tester.pumpAndSettle();
    expect(find.text('Saída registrada'), findsOneWidget);
    expect(find.text('Conferência rápida: quantos ficaram aqui?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('placa lida sem login: entra e volta para a operação', (tester) async {
    await abrir(tester);
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go('/i/EST-0001');
    await tester.pumpAndSettle();
    expect(find.text('Guilherme Cardassi'), findsOneWidget);
    await tester.tap(find.text('Guilherme Cardassi'));
    await tester.pumpAndSettle();
    expect(find.text('Entrada de material'), findsWidgets);
  });
}
