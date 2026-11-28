import 'package:cadastros/cadastros.dart';
import 'package:estoque/src/dados/providers.dart';
import 'package:estoque/src/widgets/dica_posicao.dart';
import 'package:estoque/src/widgets/mapa_galpao.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucleo/nucleo.dart';

/// O mapa acompanha o cadastro e os movimentos: o que entra aparece, o que
/// sai some, e prateleira nova vira estante nova. (Nos testes não há WebGL,
/// então aparece a versão desenhada, que usa os mesmos dados.)
void main() {
  Future<ProviderContainer> abrir(WidgetTester t) async {
    t.view.physicalSize = const Size(1600, 1400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final c = ProviderContainer(overrides: [hojeProvider.overrideWithValue(DateTime(2026, 11, 27, 15))]);
    addTearDown(c.dispose);
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: Consumer(builder: (context, ref, _) => MapaGalpao(local: ref.watch(cadastrosProvider).local('ALM')!)),
            ),
          ),
        ),
      ),
    );
    await esperar(t);
    return c;
  }

  testWidgets('tirar da prateleira some; guardar aparece', (t) async {
    final c = await abrir(t);
    expect(find.text('1'), findsOneWidget, reason: 'o item 1 fica em A-1');

    c.read(enderecosProvider.notifier).tirar('1');
    await esperar(t);
    expect(find.text('1'), findsNothing);

    c.read(enderecosProvider.notifier).definir('39', 'ALM', 'A-1');
    await esperar(t);
    expect(find.text('39'), findsOneWidget, reason: 'a bolacha foi guardada em A-1');
  });

  testWidgets('corredor novo no cadastro vira estante nova no mapa', (t) async {
    final c = await abrir(t);
    expect(find.text('E'), findsNothing);
    final alm = c.read(cadastrosProvider).local('ALM')!;
    c.read(cadastrosProvider.notifier).salvarLocal(alm.copyWith(corredores: [...alm.corredores, 'E']));
    await esperar(t);
    expect(find.text('E'), findsOneWidget);

    c.read(enderecosProvider.notifier).definir('39', 'ALM', 'E-1');
    await esperar(t);
    expect(find.text('39'), findsOneWidget, reason: 'item guardado na estante nova');
  });

  test('a quantidade de volumes segue a situação do saldo', () {
    const item = ItemCadastro(codigo: '1', descricao: 'Teste', categoria: CatalogoDemo.urnas, unidade: 'un', minimo: 4, maximo: 12);
    expect(SituacaoPosicao.de(0, item).volumes, 0);
    expect(SituacaoPosicao.de(1, item).volumes, 1);
    expect(SituacaoPosicao.de(3, item).volumes, 2);
    expect(SituacaoPosicao.de(6, item).volumes, 3);
    expect(SituacaoPosicao.de(10, item).volumes, 5);
  });

  testWidgets('baixa até zerar muda a posição para "acabou"', (t) async {
    final c = await abrir(t);
    final saldo = c.read(motorProvider).saldoItem('2', local: 'ALM');
    final item = c.read(cadastrosProvider).item('2')!;
    expect(SituacaoPosicao.de(saldo, item), isNot(SituacaoPosicao.acabou));
    c.read(acoesEstoqueProvider).ajustar(item: '2', local: 'ALM', diferenca: -saldo, justificativa: 'Teste');
    await esperar(t);
    expect(SituacaoPosicao.de(c.read(motorProvider).saldoItem('2', local: 'ALM'), item), SituacaoPosicao.acabou);
  });
}

Future<void> esperar(WidgetTester t) async {
  for (var i = 0; i < 20; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}
