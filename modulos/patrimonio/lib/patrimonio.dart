/// Módulo Patrimônio: bens com número e plaqueta QR, transferência entre
/// empresas e filiais, manutenção, baixa e inventário. Recebe do Compras os
/// bens duráveis que chegaram (categoria marcada como patrimonial).
library;

import 'package:flutter/material.dart';
import 'package:nucleo/nucleo.dart';

import 'src/telas/bens_tela.dart';
import 'src/telas/ficha_bem_tela.dart';
import 'src/telas/inventario_bens_tela.dart';
import 'src/telas/painel_patrimonio_tela.dart';
import 'src/telas/plaquetas_tela.dart';

export 'src/dados/providers.dart' show bensProvider, BensNotifier, bensACadastrarProvider;
export 'src/dominio/bem.dart';

const _gestao = {Cargo.diretoria, Cargo.gerente, Cargo.almoxarife, Cargo.comprador, Cargo.analistaFinanceiro, Cargo.administrador};
const _operacao = {..._gestao, Cargo.operacional};

final moduloPatrimonio = DefinicaoModulo(
  id: ModuloId.patrimonio,
  inicio: TelaModulo(caminho: '/patrimonio', titulo: 'Painel do patrimônio', icone: Icons.space_dashboard_outlined, cargos: _gestao, construir: (_) => const PainelPatrimonioTela()),
  grupos: [
    GrupoTelas('Bens', [
      TelaModulo(caminho: '/patrimonio/bens', titulo: 'Bens', descricao: 'Número, lugar e responsável', icone: Icons.chair_outlined, cargos: _gestao, construir: (_) => const BensTela()),
      TelaModulo(
        caminho: '/patrimonio/plaquetas',
        titulo: 'Plaquetas',
        descricao: 'Bens novos e plaquetas para imprimir',
        icone: Icons.qr_code_2_rounded,
        cargos: _gestao,
        construir: (_) => const PlaquetasTela(),
      ),
      TelaModulo(
        caminho: '/patrimonio/inventario',
        titulo: 'Inventário de bens',
        descricao: 'Conferir filial por filial',
        icone: Icons.fact_check_outlined,
        cargos: _operacao,
        construir: (_) => const InventarioBensTela(),
      ),
      // aberta pelo QR da plaqueta
      TelaModulo(caminho: '/patrimonio/bem', titulo: 'Ficha do bem', icone: Icons.chair_outlined, cargos: _operacao, mostrarNoMenu: false, construir: (_) => const FichaBemTela()),
    ]),
  ],
);
