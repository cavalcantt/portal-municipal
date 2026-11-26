/// Módulo Educação (EducaIn): gestão da rede municipal de ensino.
///
/// O app só precisa de [moduloEducacao]: ele traz o painel, as telas e o menu.
library;

import 'package:flutter/material.dart';
import 'package:nucleo/nucleo.dart';

import 'src/telas/alunos_tela.dart';
import 'src/telas/calendario_tela.dart';
import 'src/telas/diario_tela.dart';
import 'src/telas/documentos_tela.dart';
import 'src/telas/escolas_tela.dart';
import 'src/telas/frequencia_tela.dart';
import 'src/telas/inclusao_tela.dart';
import 'src/telas/mapa_tela.dart';
import 'src/telas/painel_tela.dart';
import 'src/telas/rendimento_tela.dart';
import 'src/telas/risco_evasao_tela.dart';
import 'src/telas/transporte_tela.dart';
import 'src/telas/vagas_tela.dart';

export 'src/dados/providers.dart' show filaVagasProvider, redeProvider, riscoEvasaoProvider;
export 'src/dominio/calendario.dart';
export 'src/dominio/diario.dart';
export 'src/dominio/documento.dart';
export 'src/dominio/evasao.dart';
export 'src/dominio/frequencia.dart';
export 'src/dominio/modelos.dart';
export 'src/dominio/rede.dart';
export 'src/dominio/rendimento.dart';
export 'src/telas/calendario_tela.dart' show CalendarioTela;
export 'src/telas/diario_tela.dart' show DiarioTela;
export 'src/telas/documentos_tela.dart' show DocumentosTela;
export 'src/telas/frequencia_tela.dart' show FrequenciaTela;
export 'src/telas/mapa_tela.dart' show MapaRedeTela;
export 'src/telas/rendimento_tela.dart' show RendimentoTela;
export 'src/telas/risco_evasao_tela.dart' show RiscoEvasaoTela;
export 'src/telas/transporte_tela.dart' show TransporteEscolarTela;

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
        caminho: '/educacao/mapa',
        titulo: 'Mapa da rede',
        descricao: 'Georreferenciamento de escolas, bairros e evasão',
        icone: Icons.map_outlined,
        construir: (_) => const MapaRedeTela(),
      ),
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
        descricao: 'Ficha, prontuário e cadastro com OCR',
        icone: Icons.groups_2_outlined,
        construir: (_) => const AlunosTela(),
      ),
    ]),
    GrupoTelas('Vida escolar', [
      TelaModulo(
        caminho: '/educacao/frequencia',
        titulo: 'Frequência escolar',
        descricao: 'Chamada diária e controle de presenças',
        icone: Icons.fact_check_outlined,
        construir: (_) => const FrequenciaTela(),
      ),
      TelaModulo(
        caminho: '/educacao/diario',
        titulo: 'Diário de classe',
        descricao: 'Conteúdos, tarefas e supervisão',
        icone: Icons.menu_book_outlined,
        construir: (_) => const DiarioTela(),
      ),
      TelaModulo(
        caminho: '/educacao/rendimento',
        titulo: 'Rendimento e notas',
        descricao: 'Médias bimestrais e histórico oficial',
        icone: Icons.auto_graph_rounded,
        construir: (_) => const RendimentoTela(),
      ),
      TelaModulo(
        caminho: '/educacao/documentos',
        titulo: 'Documentos escolares',
        descricao: 'Declarações e transferências com QR Code',
        icone: Icons.description_outlined,
        construir: (_) => const DocumentosTela(),
      ),
      TelaModulo(
        caminho: '/educacao/calendario',
        titulo: 'Calendário letivo',
        descricao: 'Contagem dos 200 dias e feriados',
        icone: Icons.calendar_month_outlined,
        construir: (_) => const CalendarioTela(),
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
    GrupoTelas('Apoio ao aluno', [
      TelaModulo(
        caminho: '/educacao/transporte',
        titulo: 'Transporte escolar',
        descricao: 'Rotas no mapa, frota e presença por QR Code',
        icone: Icons.directions_bus_outlined,
        construir: (_) => const TransporteEscolarTela(),
      ),
    ]),
  ],
);
