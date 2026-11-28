import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo/nucleo.dart';
import 'package:portal_empresas/casca_celular.dart';
import 'package:portal_empresas/integracoes.dart';
import 'package:portal_empresas/main.dart';
import 'package:portal_empresas/organizacoes.dart';

Future<void> abrirNoCelular(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [organizacaoProvider.overrideWithValue(organizacaoAtual), hojeProvider.overrideWithValue(DateTime(2026, 11, 27, 15)), ...integracoes],
      child: const PortalEmpresasApp(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Roberto Cardoso'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('celular: barra embaixo e início em cartões', (tester) async {
    await abrirNoCelular(tester);
    expect(find.byType(Drawer), findsNothing);
    expect(find.byTooltip('Lançar'), findsOneWidget);
    for (final r in ['Início', 'Mapa', 'Serviço', 'Mais']) {
      expect(find.text(r), findsOneWidget, reason: r);
    }
    expect(find.text('Precisa de atenção'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Últimos lançamentos'), 300, scrollable: find.byType(Scrollable).first);
    expect(find.text('Últimos lançamentos'), findsOneWidget);
    expect(find.text('Ver gráficos'), findsNothing, reason: 'os gráficos ficam no computador');
  });

  testWidgets('celular: Lançar abre entrada, saída e leitura', (tester) async {
    await abrirNoCelular(tester);
    await tester.tap(find.byTooltip('Lançar'));
    await tester.pumpAndSettle();
    for (final r in ['Entrada', 'Saída', 'Transferência', 'Ajuste', 'Ler placa ou código', 'Baixa por serviço']) {
      expect(find.text(r), findsOneWidget, reason: r);
    }
    expect(tester.takeException(), isNull, reason: 'folha do Lançar');
    await tester.tap(find.text('Entrada'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('celular: as telas do dia a dia abrem sem erro', (tester) async {
    await abrirNoCelular(tester);
    final ctx = tester.element(find.byType(Scaffold).first);
    for (final c in telasNoCelular) {
      GoRouter.of(ctx).go(c);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: c);
    }
    await tester.tap(find.text('Mais'));
    await tester.pumpAndSettle();
    expect(find.text('Sair'), findsOneWidget);
    expect(find.text('Categorias de itens'), findsNothing, reason: 'cadastros ficam no computador');
  });
}
