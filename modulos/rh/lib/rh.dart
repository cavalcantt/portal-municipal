/// Módulo Pessoas e RH: colaboradores, escala de plantão 24h, férias e
/// documentos, e a prévia da folha.
library;

import 'package:flutter/material.dart';
import 'package:nucleo/nucleo.dart';

import 'src/telas/colaboradores_tela.dart';
import 'src/telas/escalas_tela.dart';
import 'src/telas/folha_tela.dart';
import 'src/telas/painel_rh_tela.dart';
import 'src/telas/vencimentos_tela.dart';

export 'src/dados/providers.dart' show colaboradoresProvider, holeritesProvider, escalaProvider;
export 'src/dominio/folha.dart' show Holerite;
export 'src/dominio/pessoas.dart' show Colaborador;

const _rh = {Cargo.diretoria, Cargo.gerente, Cargo.analistaRh, Cargo.administrador, Cargo.prefeito, Cargo.secretario};
const _escala = {..._rh, Cargo.operacional};
const _folha = {Cargo.diretoria, Cargo.analistaRh, Cargo.analistaFinanceiro, Cargo.administrador};

final moduloRh = DefinicaoModulo(
  id: ModuloId.rh,
  inicio: TelaModulo(caminho: '/rh', titulo: 'Painel de pessoas', icone: Icons.space_dashboard_outlined, cargos: _rh, construir: (_) => const PainelRhTela()),
  grupos: [
    GrupoTelas('Pessoas', [
      TelaModulo(caminho: '/rh/colaboradores', titulo: 'Colaboradores', descricao: 'Ficha, jornada e banco de horas', icone: Icons.badge_outlined, cargos: _rh, construir: (_) => const ColaboradoresTela()),
      TelaModulo(caminho: '/rh/escalas', titulo: 'Escala de plantão', descricao: '12x36, buracos e cobertura', icone: Icons.calendar_view_week_outlined, cargos: _escala, construir: (_) => const EscalasTela()),
      TelaModulo(caminho: '/rh/vencimentos', titulo: 'Férias e documentos', descricao: 'Férias, ASO, CNH e vacinas', icone: Icons.event_available_outlined, cargos: _rh, construir: (_) => const VencimentosTela()),
    ]),
    GrupoTelas('Folha', [
      TelaModulo(caminho: '/rh/folha', titulo: 'Prévia da folha', descricao: 'Custo por pessoa e por setor', icone: Icons.payments_outlined, cargos: _folha, construir: (_) => const FolhaTela()),
    ]),
  ],
);
