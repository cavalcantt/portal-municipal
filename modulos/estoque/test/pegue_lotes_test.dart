import 'package:cadastros/cadastros.dart';
import 'package:estoque/src/dados/providers.dart';
import 'package:estoque/src/dominio/motor.dart';
import 'package:estoque/src/dominio/operacoes.dart';
import 'package:estoque/src/widgets/pegue_lotes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucleo/nucleo.dart';

const _cad = Cadastros(
  categorias: CatalogoDemo.categorias,
  unidades: CatalogoDemo.unidades,
  itens: CatalogoDemo.itens,
  fornecedores: CatalogoDemo.fornecedores,
  locais: CatalogoDemo.locais,
  setores: CatalogoDemo.setores,
);

void main() {
  final hoje = DateTime(2026, 11, 27, 15);
  var n = 0;

  testWidgets('antes da saída: pegue primeiro o lote que vence antes e não use o vencido', (tester) async {
    final m = MotorEstoque(const [], _cad);
    OperacoesEstoque op() => OperacoesEstoque(m, quem: 'Teste', agora: hoje, novoId: () => 'T${n++}');
    m.registrarTodos(op().entrada(item: '8', local: 'ALM', quantidade: 10, custoUnitario: 70, lote: 'NOVO', validade: hoje.add(const Duration(days: 200))));
    m.registrarTodos(op().entrada(item: '8', local: 'ALM', quantidade: 2, custoUnitario: 70, lote: 'VELHO', validade: hoje.add(const Duration(days: 15))));
    m.registrarTodos(op().entrada(item: '8', local: 'ALM', quantidade: 4, custoUnitario: 70, lote: 'PASSOU', validade: hoje.subtract(const Duration(days: 3))));

    await tester.pumpWidget(ProviderScope(
      overrides: [motorProvider.overrideWithValue(m), hojeProvider.overrideWithValue(hoje)],
      child: const MaterialApp(home: Scaffold(body: PegueLotes(item: '8', local: 'ALM', quantidade: 3))),
    ));

    expect(find.textContaining('nesta ordem'), findsOneWidget);
    final velho = tester.getTopLeft(find.textContaining('Lote VELHO'));
    final novo = tester.getTopLeft(find.textContaining('Lote NOVO'));
    expect(velho.dy, lessThan(novo.dy), reason: 'o que vence antes vem primeiro');
    expect(find.textContaining('Lote PASSOU vencido'), findsOneWidget);
    expect(PegueLotes.retiradas(m, '8', 'ALM', 3, hoje).map((r) => (r.lote, r.quantidade)), [('VELHO', 2.0), ('NOVO', 1.0)]);
  });
}
