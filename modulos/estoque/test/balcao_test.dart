import 'package:estoque/estoque.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

void main() {
  testWidgets('balcão: toca no nome, na categoria, no material e pede; o pedido cai em Requisições', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final telaBalcao = moduloEstoque.todasAsTelas.firstWhere((t) => t.caminho == '/estoque/balcao');
    final rotas = GoRouter(
      initialLocation: '/estoque/balcao?local=ALM',
      routes: [GoRoute(path: '/estoque/balcao', builder: (c, _) => Scaffold(body: telaBalcao.construir(c)))],
    );
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: MaterialApp.router(theme: temaPlataforma(), routerConfig: rotas)));
    await tester.pumpAndSettle();

    expect(find.text('Quem é você?'), findsOneWidget);
    expect(find.text('Não achei meu nome'), findsOneWidget, reason: 'a contingência está sempre à vista');
    await tester.tap(find.text('Marta Ribeiro'));
    await tester.pumpAndSettle();
    expect(find.text('Olá, Marta!'), findsOneWidget);

    // cerimonial: as categorias do setor vêm primeiro
    await tester.tap(find.text('Velório e cerimônia').first);
    await tester.pumpAndSettle();
    final material = find.textContaining('Tem ').first;
    await tester.tap(material);
    await tester.pumpAndSettle();
    expect(find.text('PEDIR'), findsOneWidget);
    await tester.tap(find.text('PEDIR'));
    await tester.pumpAndSettle();
    expect(find.text('Pedido feito!'), findsOneWidget);

    final aberta = container.read(requisicoesEstoqueProvider).first;
    expect(aberta.solicitante, 'Marta Ribeiro');
    expect(aberta.situacao, SituacaoRequisicao.aberta);
    expect(aberta.canal, CanalPedido.balcao);

    // volta sozinho para o começo
    await tester.pump(const Duration(seconds: 13));
    await tester.pumpAndSettle();
    expect(find.text('Quem é você?'), findsOneWidget);
  });
}
