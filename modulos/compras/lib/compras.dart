/// Módulo Compras: cadastro de itens com código e descrição, fornecedores,
/// requisições, cotações com mapa comparativo e pedidos de compra.
library;

import 'package:flutter/material.dart';
import 'package:nucleo/nucleo.dart';

import 'src/telas/cotacoes_tela.dart';
import 'src/telas/fornecedores_tela.dart';
import 'src/telas/itens_cadastro_tela.dart';
import 'src/telas/painel_compras_tela.dart';
import 'src/telas/pedidos_tela.dart';
import 'src/telas/requisicoes_tela.dart';

export 'src/dados/providers.dart' show pedidosProvider, requisicoesProvider, cotacoesProvider;
export 'src/dominio/compras.dart';

const _compras = {Cargo.diretoria, Cargo.gerente, Cargo.comprador, Cargo.analistaFinanceiro, Cargo.administrador, Cargo.prefeito, Cargo.secretario};
const _cadastro = {..._compras, Cargo.almoxarife};

/// Menu de hoje: cotações e fornecedores. Painel, cadastro de itens,
/// requisições e pedidos ficam escondidos ([telasComprasOcultas]) até a
/// empresa contratar o processo de compras completo.
final moduloCompras = DefinicaoModulo(
  id: ModuloId.compras,
  inicio: TelaModulo(caminho: '/compras', titulo: 'Cotações', icone: Icons.request_quote_outlined, cargos: _cadastro, construir: (_) => const CotacoesTela()),
  grupos: [
    GrupoTelas('Cadastros', [
      TelaModulo(
        caminho: '/compras/fornecedores',
        titulo: 'Fornecedores',
        descricao: 'Contato, WhatsApp e prazo',
        icone: Icons.storefront_outlined,
        cargos: _cadastro,
        construir: (_) => const FornecedoresTela(),
      ),
    ]),
  ],
);

/// Telas prontas que não aparecem no menu por enquanto.
final telasComprasOcultas = <TelaModulo>[
  TelaModulo(caminho: '/compras/painel', titulo: 'Painel de compras', icone: Icons.space_dashboard_outlined, cargos: _compras, construir: (_) => const PainelComprasTela()),
  TelaModulo(caminho: '/compras/itens', titulo: 'Cadastro de itens', icone: Icons.qr_code_2_rounded, cargos: _cadastro, construir: (_) => const ItensCadastroTela()),
  TelaModulo(caminho: '/compras/requisicoes', titulo: 'Requisições', icone: Icons.playlist_add_rounded, cargos: _cadastro, construir: (_) => const RequisicoesTela()),
  TelaModulo(caminho: '/compras/pedidos', titulo: 'Pedidos de compra', icone: Icons.local_shipping_outlined, cargos: _compras, construir: (_) => const PedidosTela()),
];
