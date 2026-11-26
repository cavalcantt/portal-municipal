/// Módulo Educação (EducaIn): gestão da rede municipal de ensino.
///
/// O app só precisa de [moduloEducacao]: ele traz o painel, as telas e o menu.
library;

import 'package:flutter/material.dart';
import 'package:nucleo/nucleo.dart';

import 'src/telas/alunos_tela.dart';
import 'src/telas/escolas_tela.dart';
import 'src/telas/inclusao_tela.dart';
import 'src/telas/painel_tela.dart';
import 'src/telas/risco_evasao_tela.dart';
import 'src/telas/vagas_tela.dart';

export 'src/dados/providers.dart' show filaVagasProvider, redeProvider, riscoEvasaoProvider;
export 'src/dominio/evasao.dart';
export 'src/dominio/modelos.dart';
export 'src/dominio/rede.dart';
export 'src/telas/risco_evasao_tela.dart' show RiscoEvasaoTela;

final moduloEducacao = DefinicaoModulo(
  id: ModuloId.educacao,
  inicio: TelaModulo(
    caminho: '/educacao',
    titulo: 'Painel da rede',
    icone: Icons.space_dashboard_outlined,
    construir: (_) => const PainelEducacaoTela(),
  ),
  grupos: [
    GrupoTelas('Painel', [
      TelaModulo(
        caminho: '/educacao/evasao',
        titulo: 'Risco de evasão',
        descricao: 'Prevenção de abandono e busca ativa',
        icone: Icons.crisis_alert_outlined,
        construir: (_) => const RiscoEvasaoTela(),
      ),
    ]),
    GrupoTelas('Rede', [
      TelaModulo(
        caminho: '/educacao/escolas',
        titulo: 'Escolas',
        descricao: 'Unidades, turmas e vagas',
        icone: Icons.apartment_outlined,
        construir: (_) => const EscolasTela(),
      ),
      TelaModulo(
        caminho: '/educacao/alunos',
        titulo: 'Alunos',
        descricao: 'Ficha, frequência e busca ativa',
        icone: Icons.groups_2_outlined,
        construir: (_) => const AlunosTela(),
      ),
    ]),
    GrupoTelas('Matrícula', [
      TelaModulo(
        caminho: '/educacao/vagas',
        titulo: 'Vagas e matrícula',
        descricao: 'Fila da creche e matrícula automática',
        icone: Icons.how_to_reg_outlined,
        construir: (_) => const VagasTela(),
      ),
    ]),
    GrupoTelas('Inclusão', [
      TelaModulo(
        caminho: '/educacao/inclusao',
        titulo: 'Educação inclusiva',
        descricao: 'PEI da escola e PTI da saúde',
        icone: Icons.diversity_3_outlined,
        construir: (_) => const InclusaoTela(),
      ),
    ]),
  ],
);
