import 'dart:math';

import '../dominio/financas.dart';

/// Contas bancárias e saldo de hoje (demonstração).
const contasBancariasDemo = [
  (nome: 'Banco do Brasil · conta corrente', saldo: 182400.0),
  (nome: 'Sicredi · conta corrente', saldo: 64900.0),
  (nome: 'Caixa da recepção', saldo: 3200.0),
];

/// Carteira de planos (demonstração): contratos ativos e mensalidade média.
const carteiraPlanosDemo = (contratos: 2640, mensalidadeMedia: 54.9, adimplencia: .93);

const _familias = ['Oliveira', 'Santos', 'Ferreira', 'Pereira', 'Almeida', 'Costa', 'Rodrigues', 'Gomes', 'Martins', 'Araújo', 'Barbosa', 'Ribeiro', 'Carvalho', 'Rocha', 'Dias', 'Moreira', 'Nunes', 'Mendes'];
const _nomes = ['Maria', 'José', 'Antônia', 'João', 'Francisca', 'Antônio', 'Ana', 'Luiz', 'Rosa', 'Paulo', 'Sebastiana', 'Pedro'];

List<Conta> contasDemo(DateTime hoje) {
  final d = DateTime(hoje.year, hoje.month, hoje.day);
  final rnd = Random(11);
  DateTime dia(int n) => d.add(Duration(days: n));
  var n = 0;
  String cod(String p) => '$p-${(++n).toString().padLeft(4, '0')}';
  final r = <Conta>[];

  // Despesas fixas do mês corrente e do próximo.
  for (final mes in [0, 1]) {
    final base = DateTime(d.year, d.month + mes, 1);
    DateTime em(int dd) => DateTime(base.year, base.month, dd);
    bool pago(DateTime v) => v.isBefore(d.subtract(const Duration(days: 1)));
    r.addAll([
      Conta(codigo: cod('CP'), categoria: CategoriaFinanceira.estrutura, descricao: 'Aluguel do prédio da sede', contraparte: 'Imobiliária Centro', vencimento: em(5), valor: 18500, pagaEm: pago(em(5)) ? em(5) : null),
      Conta(codigo: cod('CP'), categoria: CategoriaFinanceira.estrutura, descricao: 'Energia elétrica (sede e velórios)', contraparte: 'Distribuidora de energia', vencimento: em(12), valor: 9800 + rnd.nextInt(1500).toDouble(), pagaEm: pago(em(12)) ? em(12) : null),
      Conta(codigo: cod('CP'), categoria: CategoriaFinanceira.estrutura, descricao: 'Gás do crematório', contraparte: 'Distribuidora de gás', vencimento: em(15), valor: 14200, pagaEm: pago(em(15)) ? em(15) : null),
      Conta(codigo: cod('CP'), categoria: CategoriaFinanceira.impostos, descricao: 'Impostos sobre o faturamento', contraparte: 'Receita Federal', vencimento: em(20), valor: 21400 + rnd.nextInt(3000).toDouble(), pagaEm: pago(em(20)) ? em(20) : null),
      Conta(codigo: cod('CP'), categoria: CategoriaFinanceira.frota, descricao: 'Combustível da frota', contraparte: 'Posto Rodovia', vencimento: em(10), valor: 7400, pagaEm: pago(em(10)) ? em(10) : null),
      Conta(codigo: cod('CP'), categoria: CategoriaFinanceira.comercial, descricao: 'Comissões de venda de planos', contraparte: 'Equipe comercial', vencimento: em(8), valor: 6200, pagaEm: pago(em(8)) ? em(8) : null),
      Conta(codigo: cod('CP'), categoria: CategoriaFinanceira.folha, descricao: 'FGTS do mês', contraparte: 'Caixa Econômica', vencimento: em(7), valor: 5600, pagaEm: pago(em(7)) ? em(7) : null),
    ]);
  }

  // Fornecedores de material (boletos das notas).
  const fornecedores = ['Urnas Vale Paulista', 'Hospitalar Oeste', 'Jardim das Flores', 'Atacado Bom Preço', 'Noroeste Artefatos', 'Química Preservar'];
  for (var i = 0; i < 16; i++) {
    final v = dia(-24 + i * 4);
    r.add(Conta(
      codigo: cod('CP'),
      categoria: CategoriaFinanceira.fornecedores,
      descricao: 'Boleto da NF ${18100 + i * 7}',
      contraparte: fornecedores[i % fornecedores.length],
      vencimento: v,
      valor: 1800 + rnd.nextInt(9000).toDouble(),
      pagaEm: v.isBefore(d.subtract(const Duration(days: 3))) && i != 3 ? v : null,
      documento: 'NF ${18100 + i * 7}',
      origem: 'Compras',
    ));
  }

  // Serviços particulares (famílias sem plano) e cremações para parceiros.
  for (var i = 0; i < 14; i++) {
    final v = dia(-20 + i * 3);
    final cremacao = i % 4 == 0;
    r.add(Conta(
      codigo: cod('CR'),
      categoria: cremacao ? CategoriaFinanceira.cremacao : CategoriaFinanceira.servicos,
      descricao: cremacao ? 'Cremação para funerária parceira' : 'Serviço funeral particular · AT-${2410 + i * 9}',
      contraparte: cremacao ? 'Funerária parceira de ${['Birigui', 'Penápolis', 'Guararapes'][i % 3]}' : 'Família ${_familias[i % _familias.length]}',
      vencimento: v,
      valor: cremacao ? 3200 : 4800 + rnd.nextInt(7000).toDouble(),
      pagaEm: v.isBefore(d) && i % 5 != 2 ? v : null,
      origem: cremacao ? 'Crematório' : 'Atendimento',
    ));
  }
  return r;
}

List<ParcelaAtrasada> parcelasAtrasadasDemo(DateTime hoje) {
  final d = DateTime(hoje.year, hoje.month, hoje.day);
  final rnd = Random(5);
  const planos = [('Plano familiar', 49.9), ('Plano familiar plus', 69.9), ('Plano individual', 34.9)];
  return [
    for (var i = 0; i < 38; i++)
      () {
        final p = planos[i % planos.length];
        final parcelas = 1 + (i % 7 == 0 ? 3 : (i % 3 == 0 ? 1 : 0));
        return ParcelaAtrasada(
          contrato: 'PL-${(10230 + i * 37).toString()}',
          titular: '${_nomes[rnd.nextInt(_nomes.length)]} ${_familias[rnd.nextInt(_familias.length)]}',
          plano: p.$1,
          valor: p.$2,
          parcelas: parcelas,
          vencimento: d.subtract(Duration(days: 4 + rnd.nextInt(28) + (parcelas - 1) * 30)),
          telefone: '(18) 9${9000 + rnd.nextInt(999)}-${1000 + rnd.nextInt(8999)}',
        );
      }(),
  ];
}
