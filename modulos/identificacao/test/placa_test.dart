import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:identificacao/identificacao.dart';
import 'package:nucleo/nucleo.dart';

final _acoes = [
  AcaoPlaca(id: 'estoque.entrada', rotulo: 'Entrada', descricao: '', icone: Icons.south_west, prefixo: 'EST', rota: (l, e, p) => '/estoque/operacao?tipo=entrada&local=$l'),
  AcaoPlaca(id: 'estoque.saida', rotulo: 'Saída', descricao: '', icone: Icons.north_east, prefixo: 'EST', rota: (l, e, p) => '/estoque/operacao?tipo=saida&local=$l'),
];

void main() {
  test('código sequencial por prefixo e link estável', () {
    final hoje = DateTime(2026, 11, 27);
    final ps = [Placa(codigo: 'EST-0007', acao: 'x', local: 'ALM', criadaEm: hoje), Placa(codigo: 'MAN-0002', acao: 'x', local: 'ALM', criadaEm: hoje)];
    expect(RegrasPlaca.proximoCodigo('EST', ps), 'EST-0008');
    expect(RegrasPlaca.proximoCodigo('VEI', ps), 'VEI-0001');
    expect(RegrasPlaca.link('https://app.cardassi.com.br/', 'EST-0001'), 'https://app.cardassi.com.br/i/EST-0001');
    expect(RegrasPlaca.codigoDoLink('https://app.cardassi.com.br/i/est-0001'), 'EST-0001');
    expect(RegrasPlaca.codigoDoLink('https://outra.coisa/x'), isNull);
  });

  test('conjunto de placas e leitura contada; mudar a ação não muda o código', () {
    final c = ProviderContainer(overrides: [hojeProvider.overrideWithValue(DateTime(2026, 11, 27)), acoesPlacaProvider.overrideWithValue(_acoes)]);
    addTearDown(c.dispose);
    final n = c.read(placasProvider.notifier);
    final novas = n.criarConjunto(local: 'DEP', endereco: 'E-1', acoes: ['estoque.entrada', 'estoque.saida']);
    expect(novas.map((p) => p.codigo), ['EST-0008', 'EST-0009']);
    n.alterar('EST-0008', acao: 'estoque.saida');
    expect(c.read(placasProvider).firstWhere((p) => p.codigo == 'EST-0008').acao, 'estoque.saida');
    expect(() => n.criar(acao: 'nao.existe', local: 'ALM'), throwsArgumentError);
    n.registrarLeitura('EST-0008', quem: 'Teste');
    final lida = c.read(placasProvider).firstWhere((p) => p.codigo == 'EST-0008');
    expect(lida.leituras, 1);
    expect(lida.ultimoLeitor, 'Teste');
  });
}
