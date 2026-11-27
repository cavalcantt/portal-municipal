import 'package:cadastros/cadastros.dart';
import 'package:compras/compras.dart';
import 'package:estoque/estoque.dart';
import 'package:financeiro/financeiro.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucleo/nucleo.dart';
import 'package:portal_empresas/integracoes.dart';

void main() {
  ProviderContainer criar() {
    final c = ProviderContainer(overrides: [hojeProvider.overrideWithValue(DateTime(2026, 11, 27, 15)), ...integracoes]);
    c.read(usuarioProvider.notifier).entrar(const Usuario(nome: 'Patrícia Gomes', cargo: Cargo.comprador, modulos: {ModuloId.compras, ModuloId.almoxarifado}));
    addTearDown(c.dispose);
    return c;
  }

  test('receber o pedido em Compras dá entrada no Estoque com o preço do pedido', () {
    final c = criar();
    final pedido = c.read(pedidosProvider).firstWhere((p) => p.codigo == 'PC-0417');
    final antes = c.read(motorProvider).saldoItem('1');
    c.read(pedidosProvider.notifier).receber(pedido.codigo, notaFiscal: 'NF 777');
    final motor = c.read(motorProvider);
    expect(motor.saldoItem('1'), antes + 5);
    expect(motor.movimentos.any((m) => m.documento?.contains('PC-0417') ?? false), isTrue);
  });

  test('o Estoque manda para Compras o que está abaixo do mínimo', () {
    final c = criar();
    final necessidades = c.read(necessidadesCompraProvider);
    expect(necessidades, isNotEmpty);
    final r = c.read(requisicoesProvider.notifier).gerarDasSugestoes(necessidades);
    expect(r?.automatica, isTrue);
  });

  test('a nota recebida em Compras vira conta a pagar no Financeiro', () {
    final c = criar();
    c.read(pedidosProvider.notifier).receber('PC-0417', notaFiscal: 'NF 778');
    final contas = c.read(contasProvider);
    final boleto = contas.firstWhere((x) => x.codigo == 'CP-PC-0417');
    expect(boleto.valor, closeTo(5 * 2790 + 4 * 1455, .01));
    expect(boleto.tipo, TipoConta.pagar);
  });

  test('o resultado por plano recebe do Estoque o custo de material', () {
    final c = criar();
    final s = c.read(resumoServicosProvider);
    expect(s, isNotEmpty);
    expect(s.every((x) => x.custoMaterial > 0 && x.receita > x.custoMaterial), isTrue);
  });
}
