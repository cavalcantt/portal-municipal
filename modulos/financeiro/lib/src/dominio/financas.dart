import 'package:flutter/material.dart';

enum TipoConta { pagar, receber }

enum CategoriaFinanceira {
  planos('Mensalidades dos planos', TipoConta.receber, Icons.family_restroom_rounded),
  servicos('Serviços particulares', TipoConta.receber, Icons.assignment_outlined),
  cremacao('Cremações', TipoConta.receber, Icons.local_fire_department_outlined),
  outrasReceitas('Outras receitas', TipoConta.receber, Icons.add_card_outlined),
  fornecedores('Fornecedores (material)', TipoConta.pagar, Icons.inventory_2_outlined),
  folha('Folha e encargos', TipoConta.pagar, Icons.badge_outlined),
  impostos('Impostos', TipoConta.pagar, Icons.account_balance_outlined),
  estrutura('Aluguel, energia e água', TipoConta.pagar, Icons.home_work_outlined),
  frota('Frota e combustível', TipoConta.pagar, Icons.local_gas_station_outlined),
  comercial('Comercial e marketing', TipoConta.pagar, Icons.campaign_outlined);

  const CategoriaFinanceira(this.rotulo, this.tipo, this.icone);
  final String rotulo;
  final TipoConta tipo;
  final IconData icone;
}

enum SituacaoConta {
  paga('Paga'),
  vencida('Vencida'),
  hoje('Vence hoje'),
  aVencer('A vencer');

  const SituacaoConta(this.rotulo);
  final String rotulo;
}

/// Uma conta a pagar ou a receber.
@immutable
class Conta {
  const Conta({
    required this.codigo,
    required this.categoria,
    required this.descricao,
    required this.contraparte,
    required this.vencimento,
    required this.valor,
    this.pagaEm,
    this.documento,
    this.origem = 'Lançamento manual',
  });

  final String codigo;
  final CategoriaFinanceira categoria;
  final String descricao;
  final String contraparte;
  final DateTime vencimento;
  final double valor;
  final DateTime? pagaEm;
  final String? documento;

  /// De onde veio (Compras, RH, Planos, manual).
  final String origem;

  TipoConta get tipo => categoria.tipo;

  SituacaoConta situacao(DateTime hoje) {
    if (pagaEm != null) return SituacaoConta.paga;
    final d0 = DateTime(hoje.year, hoje.month, hoje.day);
    final v = DateTime(vencimento.year, vencimento.month, vencimento.day);
    if (v.isBefore(d0)) return SituacaoConta.vencida;
    if (v == d0) return SituacaoConta.hoje;
    return SituacaoConta.aVencer;
  }

  int diasAtraso(DateTime hoje) => situacao(hoje) == SituacaoConta.vencida ? DateTime(hoje.year, hoje.month, hoje.day).difference(DateTime(vencimento.year, vencimento.month, vencimento.day)).inDays : 0;

  Conta baixar(DateTime quando) => Conta(
    codigo: codigo,
    categoria: categoria,
    descricao: descricao,
    contraparte: contraparte,
    vencimento: vencimento,
    valor: valor,
    pagaEm: quando,
    documento: documento,
    origem: origem,
  );
}

/// Faixas de atraso da inadimplência.
enum FaixaAtraso {
  ate30('1 a 30 dias'),
  ate60('31 a 60 dias'),
  ate90('61 a 90 dias'),
  mais90('Mais de 90 dias');

  const FaixaAtraso(this.rotulo);
  final String rotulo;

  static FaixaAtraso de(int dias) => dias <= 30
      ? ate30
      : dias <= 60
      ? ate60
      : dias <= 90
      ? ate90
      : mais90;
}

/// Um dia do fluxo de caixa projetado.
typedef DiaFluxo = ({DateTime dia, double entradas, double saidas, double saldo});

/// Projeta o saldo dia a dia: saldo de hoje + o que vence para receber − o
/// que vence para pagar. Contas vencidas e não pagas entram no primeiro dia.
List<DiaFluxo> projetarFluxo({required double saldoInicial, required List<Conta> contas, required DateTime hoje, int dias = 60, double recebimentoRecorrentePorDia = 0}) {
  final d0 = DateTime(hoje.year, hoje.month, hoje.day);
  var saldo = saldoInicial;
  final r = <DiaFluxo>[];
  for (var i = 0; i < dias; i++) {
    final dia = d0.add(Duration(days: i));
    var ent = i == 0 ? 0.0 : recebimentoRecorrentePorDia;
    var sai = 0.0;
    for (final c in contas) {
      if (c.pagaEm != null) continue;
      final v = DateTime(c.vencimento.year, c.vencimento.month, c.vencimento.day);
      final noDia = v == dia || (i == 0 && v.isBefore(d0) && c.tipo == TipoConta.pagar);
      if (!noDia) continue;
      if (c.tipo == TipoConta.receber) {
        ent += c.valor;
      } else {
        sai += c.valor;
      }
    }
    saldo += ent - sai;
    r.add((dia: dia, entradas: ent, saidas: sai, saldo: saldo));
  }
  return r;
}

/// Parcela de plano em atraso (família e quanto deve).
@immutable
class ParcelaAtrasada {
  const ParcelaAtrasada({required this.contrato, required this.titular, required this.plano, required this.valor, required this.vencimento, required this.parcelas, this.telefone});
  final String contrato;
  final String titular;
  final String plano;
  final double valor;
  final DateTime vencimento;
  final int parcelas;
  final String? telefone;

  int dias(DateTime hoje) => DateTime(hoje.year, hoje.month, hoje.day).difference(vencimento).inDays;
  double get total => valor * parcelas;
}
