import 'package:financeiro/financeiro.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final hoje = DateTime(2026, 11, 27);

  test('situação da conta pelo vencimento', () {
    Conta c(DateTime v, {DateTime? paga}) => Conta(codigo: 'x', categoria: CategoriaFinanceira.estrutura, descricao: 'd', contraparte: 'c', vencimento: v, valor: 10, pagaEm: paga);
    expect(c(DateTime(2026, 11, 20)).situacao(hoje), SituacaoConta.vencida);
    expect(c(DateTime(2026, 11, 20)).diasAtraso(hoje), 7);
    expect(c(DateTime(2026, 11, 27, 18)).situacao(hoje), SituacaoConta.hoje);
    expect(c(DateTime(2026, 12, 1)).situacao(hoje), SituacaoConta.aVencer);
    expect(c(DateTime(2026, 11, 1), paga: DateTime(2026, 11, 1)).situacao(hoje), SituacaoConta.paga);
  });

  test('fluxo projetado soma recebimentos e tira pagamentos, vencidas a pagar entram hoje', () {
    final contas = [
      Conta(codigo: 'a', categoria: CategoriaFinanceira.estrutura, descricao: 'aluguel', contraparte: 'x', vencimento: DateTime(2026, 11, 20), valor: 100),
      Conta(codigo: 'b', categoria: CategoriaFinanceira.servicos, descricao: 'serviço', contraparte: 'y', vencimento: DateTime(2026, 11, 29), valor: 300),
    ];
    final f = projetarFluxo(saldoInicial: 1000, contas: contas, hoje: hoje, dias: 5, recebimentoRecorrentePorDia: 10);
    expect(f.first.saldo, 900);
    expect(f[2].saldo, 900 + 10 + 10 + 300);
    expect(f.last.saldo, 900 + 4 * 10 + 300);
  });

  test('faixa de atraso', () {
    expect(FaixaAtraso.de(10), FaixaAtraso.ate30);
    expect(FaixaAtraso.de(45), FaixaAtraso.ate60);
    expect(FaixaAtraso.de(120), FaixaAtraso.mais90);
  });
}
