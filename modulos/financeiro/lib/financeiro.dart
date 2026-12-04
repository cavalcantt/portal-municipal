/// Módulo Financeiro: contas a pagar e a receber, mensalidades dos planos,
/// fluxo de caixa projetado e resultado por plano.
library;

import 'package:flutter/material.dart';
import 'package:nucleo/nucleo.dart';

import 'src/dominio/financas.dart';
import 'src/telas/contas_tela.dart';
import 'src/telas/fluxo_tela.dart';
import 'src/telas/mensalidades_tela.dart';
import 'src/telas/painel_financeiro_tela.dart';
import 'src/telas/resultado_tela.dart';

export 'src/dados/providers.dart' show contasProvider, saldoProvider, fluxoProvider, baixasProvider;
export 'src/dominio/financas.dart';

const _fin = {Cargo.diretoria, Cargo.gerente, Cargo.analistaFinanceiro, Cargo.administrador, Cargo.prefeito, Cargo.secretario};
const _resultado = {Cargo.diretoria, Cargo.analistaFinanceiro, Cargo.administrador};

final moduloFinanceiro = DefinicaoModulo(
  id: ModuloId.financeiro,
  inicio: TelaModulo(caminho: '/financeiro', titulo: 'Painel financeiro', icone: Icons.space_dashboard_outlined, cargos: _fin, construir: (_) => const PainelFinanceiroTela()),
  grupos: [
    GrupoTelas('Contas', [
      TelaModulo(caminho: '/financeiro/pagar', titulo: 'Contas a pagar', descricao: 'Fornecedores, folha e despesas', icone: Icons.outbox_outlined, cargos: _fin, construir: (_) => const ContasTela(tipo: TipoConta.pagar)),
      TelaModulo(caminho: '/financeiro/receber', titulo: 'Contas a receber', descricao: 'Serviços e cremações', icone: Icons.move_to_inbox_outlined, cargos: _fin, construir: (_) => const ContasTela(tipo: TipoConta.receber)),
      TelaModulo(caminho: '/financeiro/mensalidades', titulo: 'Mensalidades dos planos', descricao: 'Carteira e inadimplência', icone: Icons.family_restroom_rounded, cargos: _fin, construir: (_) => const MensalidadesTela()),
    ]),
    GrupoTelas('Análise', [
      TelaModulo(caminho: '/financeiro/fluxo', titulo: 'Fluxo de caixa', descricao: 'Projeção de 60 dias', icone: Icons.waterfall_chart_rounded, cargos: _fin, construir: (_) => const FluxoCaixaTela()),
      TelaModulo(caminho: '/financeiro/resultado', titulo: 'Resultado do mês', descricao: 'DRE gerencial e margem por plano', icone: Icons.insights_rounded, cargos: _resultado, construir: (_) => const ResultadoTela()),
    ]),
  ],
);
