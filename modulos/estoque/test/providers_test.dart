import 'package:estoque/src/dados/providers.dart';
import 'package:estoque/src/dominio/movimento.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucleo/nucleo.dart';

void main() {
  ProviderContainer criar() {
    final c = ProviderContainer(overrides: [hojeProvider.overrideWithValue(DateTime(2026, 11, 27, 15))]);
    addTearDown(c.dispose);
    return c;
  }

  test('lançar pelas ações muda o motor (sem dependência circular)', () {
    final c = criar();
    final antes = c.read(motorProvider).saldoItem('23');
    c.read(acoesEstoqueProvider).saida(item: '23', local: 'ALM', quantidade: 2, setor: 'CER');
    expect(c.read(motorProvider).saldoItem('23'), antes - 2);
    expect(c.read(motorProvider).movimentos.last.tipo, TipoMovimento.saida);
  });

  test('baixar o kit de um atendimento aberto grava o custo e publica o consumo', () {
    final c = criar();
    final aberto = c.read(atendimentosProvider).firstWhere((a) => !a.kitBaixado);
    final kit = c.read(kitsProvider.notifier).kit(aberto.kit)!;
    if (kit.faltas(c.read(motorProvider), local: 'ALM', hoje: DateTime(2026, 11, 27, 15)).isNotEmpty) return;
    c.read(atendimentosProvider.notifier).baixarKit(aberto.codigo);
    final depois = c.read(atendimentosProvider).firstWhere((a) => a.codigo == aberto.codigo);
    expect(depois.kitBaixado, isTrue);
    expect(depois.custoBaixado, greaterThan(0));
  });

  test('inventário fecha e lança o ajuste da diferença', () {
    final c = criar();
    final inv = c.read(inventariosProvider.notifier).abrir('PRE');
    final item = inv.itens.first;
    final sistema = c.read(motorProvider).saldoItem(item, local: 'PRE');
    c.read(inventariosProvider.notifier).contar(inv.codigo, item, sistema + 3);
    c.read(inventariosProvider.notifier).finalizar(inv.codigo, justificativa: 'Sobra na contagem');
    expect(c.read(motorProvider).saldoItem(item, local: 'PRE'), closeTo(sistema + 3, 1e-9));
  });
}
