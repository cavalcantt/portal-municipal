/// Módulo Educação (EducaIn): gestão completa da rede municipal de ensino.
library;

import 'package:flutter/material.dart';
import 'package:nucleo/nucleo.dart';

import 'src/telas/acessos_tela.dart';
import 'src/telas/alimentacao_tela.dart';
import 'src/telas/almoxarifado_tela.dart';
import 'src/telas/alunos_tela.dart';
import 'src/telas/atividades_tela.dart';
import 'src/telas/atribuicao_tela.dart';
import 'src/telas/avaliacoes_tela.dart';
import 'src/telas/biblioteca_tela.dart';
import 'src/telas/calendario_tela.dart';
import 'src/telas/comunicacao_tela.dart';
import 'src/telas/conselhos_tela.dart';
import 'src/telas/diario_tela.dart';
import 'src/telas/documentos_tela.dart';
import 'src/telas/escolas_tela.dart';
import 'src/telas/formacao_tela.dart';
import 'src/telas/frequencia_tela.dart';
import 'src/telas/inclusao_tela.dart';
import 'src/telas/manutencao_espacos_tela.dart';
import 'src/telas/mapa_tela.dart';
import 'src/telas/painel_tela.dart';
import 'src/telas/plano_aula_tela.dart';
import 'src/telas/ponto_servidores_tela.dart';
import 'src/telas/portfolio_tela.dart';
import 'src/telas/professores_tela.dart';
import 'src/telas/qualidade_tela.dart';
import 'src/telas/reconhecimento_facial_tela.dart';
import 'src/telas/relatorios_tela.dart';
import 'src/telas/rendimento_tela.dart';
import 'src/telas/risco_evasao_tela.dart';
import 'src/telas/selecao_remocao_tela.dart';
import 'src/telas/supervisao_tela.dart';
import 'src/telas/transporte_tela.dart';
import 'src/telas/uniformes_material_tela.dart';
import 'src/telas/vaar_educacenso_tela.dart';
import 'src/telas/vagas_tela.dart';

export 'src/dados/providers.dart' show filaVagasProvider, redeProvider, riscoEvasaoProvider;
export 'src/dominio/apoio_aluno.dart';
export 'src/dominio/calendario.dart';
export 'src/dominio/comunidade_dados.dart';
export 'src/dominio/diario.dart';
export 'src/dominio/documento.dart';
export 'src/dominio/evasao.dart';
export 'src/dominio/frequencia.dart';
export 'src/dominio/modelos.dart';
export 'src/dominio/pedagogico.dart';
export 'src/dominio/pei.dart';
export 'src/dominio/pessoas.dart';
export 'src/dominio/pessoas_rh.dart';
export 'src/dominio/portfolio.dart';
export 'src/dominio/rede.dart';
export 'src/dominio/rendimento.dart';
export 'src/dominio/unidades.dart';
export 'src/telas/acessos_tela.dart' show AcessosTela;
export 'src/telas/alimentacao_tela.dart' show AlimentacaoTela;
export 'src/telas/almoxarifado_tela.dart' show AlmoxarifadoTela;
export 'src/telas/atividades_tela.dart' show AtividadesBibliotecaTela;
export 'src/telas/atribuicao_tela.dart' show AtribuicaoTela;
export 'src/telas/avaliacoes_tela.dart' show AvaliacoesTela;
export 'src/telas/biblioteca_tela.dart' show BibliotecaTela;
export 'src/telas/calendario_tela.dart' show CalendarioTela;
export 'src/telas/comunicacao_tela.dart' show ComunicacaoTela;
export 'src/telas/conselhos_tela.dart' show ConselhosTela;
export 'src/telas/diario_tela.dart' show DiarioTela;
export 'src/telas/documentos_tela.dart' show DocumentosTela;
export 'src/telas/formacao_tela.dart' show FormacaoTela;
export 'src/telas/frequencia_tela.dart' show FrequenciaTela;
export 'src/telas/inclusao_tela.dart' show InclusaoTela;
export 'src/telas/manutencao_espacos_tela.dart' show ManutencaoEspacosTela;
export 'src/telas/mapa_tela.dart' show MapaRedeTela;
export 'src/telas/plano_aula_tela.dart' show PlanoAulaTela;
export 'src/telas/ponto_servidores_tela.dart' show PontoServidoresTela;
export 'src/telas/portfolio_tela.dart' show PortfolioTela;
export 'src/telas/professores_tela.dart' show ProfessoresTela;
export 'src/telas/qualidade_tela.dart' show QualidadeServicosTela;
export 'src/telas/reconhecimento_facial_tela.dart' show ReconhecimentoFacialTela;
export 'src/telas/relatorios_tela.dart' show RelatoriosTela;
export 'src/telas/rendimento_tela.dart' show RendimentoTela;
export 'src/telas/risco_evasao_tela.dart' show RiscoEvasaoTela;
export 'src/telas/selecao_remocao_tela.dart' show SelecaoRemocaoTela;
export 'src/telas/supervisao_tela.dart' show SupervisaoTela;
export 'src/telas/transporte_tela.dart' show TransporteEscolarTela;
export 'src/telas/uniformes_material_tela.dart' show UniformesMaterialTela;
export 'src/telas/vaar_educacenso_tela.dart' show VaarEducacensoTela;

const _gestao = {Cargo.prefeito, Cargo.secretario, Cargo.secretarioEscolar, Cargo.diretor};
const _docentesGestao = {Cargo.prefeito, Cargo.secretario, Cargo.secretarioEscolar, Cargo.diretor, Cargo.professor};
const _inclusao = {Cargo.prefeito, Cargo.secretario, Cargo.secretarioEscolar, Cargo.diretor, Cargo.professorAee, Cargo.profissionalApoio};
const _comum = {Cargo.prefeito, Cargo.secretario, Cargo.secretarioEscolar, Cargo.diretor, Cargo.professor, Cargo.professorAee, Cargo.profissionalApoio};
const _alimentacao = {Cargo.prefeito, Cargo.secretario, Cargo.secretarioEscolar, Cargo.diretor, Cargo.nutricionista};
const _redeAdmin = {Cargo.prefeito, Cargo.secretario, Cargo.secretarioEscolar};

final moduloEducacao = DefinicaoModulo(
  id: ModuloId.educacao,
  inicio: TelaModulo(
    caminho: '/educacao',
    titulo: 'Painel da rede',
    icone: Icons.space_dashboard_outlined,
    cargos: _gestao,
    construir: (_) => const PainelEducacaoTela(),
  ),
  grupos: [
    GrupoTelas('Painel', [
      TelaModulo(caminho: '/educacao/mapa', titulo: 'Mapa da rede', descricao: 'Georreferenciamento de escolas, bairros e evasão', icone: Icons.map_outlined, cargos: _gestao, construir: (_) => const MapaRedeTela()),
      TelaModulo(caminho: '/educacao/evasao', titulo: 'Risco de evasão', descricao: 'Prevenção de abandono e busca ativa', icone: Icons.crisis_alert_outlined, cargos: _gestao, construir: (_) => const RiscoEvasaoTela()),
    ]),
    GrupoTelas('Rede', [
      TelaModulo(caminho: '/educacao/escolas', titulo: 'Escolas', descricao: 'Unidades, turmas e vagas', icone: Icons.apartment_outlined, cargos: _gestao, construir: (_) => const EscolasTela()),
      TelaModulo(caminho: '/educacao/alunos', titulo: 'Alunos', descricao: 'Ficha, prontuário e cadastro com OCR', icone: Icons.groups_2_outlined, cargos: _docentesGestao, construir: (_) => const AlunosTela()),
    ]),
    GrupoTelas('Vida escolar', [
      TelaModulo(caminho: '/educacao/frequencia', titulo: 'Frequência escolar', descricao: 'Chamada diária e controle de presenças', icone: Icons.fact_check_outlined, cargos: _docentesGestao, construir: (_) => const FrequenciaTela()),
      TelaModulo(caminho: '/educacao/reconhecimento-facial', titulo: 'Reconhecimento facial', descricao: 'Entrada na portaria com consentimento LGPD', icone: Icons.face_retouching_natural_rounded, cargos: _gestao, construir: (_) => const ReconhecimentoFacialTela()),
      TelaModulo(caminho: '/educacao/diario', titulo: 'Diário de classe', descricao: 'Conteúdos, tarefas e supervisão', icone: Icons.menu_book_outlined, cargos: _docentesGestao, construir: (_) => const DiarioTela()),
      TelaModulo(caminho: '/educacao/planos-aula', titulo: 'Planos de aula', descricao: 'Planejamento semanal BNCC e adaptações ao PEI', icone: Icons.edit_calendar_outlined, cargos: _docentesGestao, construir: (_) => const PlanoAulaTela()),
      TelaModulo(caminho: '/educacao/rendimento', titulo: 'Rendimento e notas', descricao: 'Médias bimestrais e histórico oficial', icone: Icons.auto_graph_rounded, cargos: _docentesGestao, construir: (_) => const RendimentoTela()),
      TelaModulo(caminho: '/educacao/documentos', titulo: 'Documentos escolares', descricao: 'Declarações e transferências com QR Code', icone: Icons.description_outlined, cargos: _gestao, construir: (_) => const DocumentosTela()),
      TelaModulo(caminho: '/educacao/calendario', titulo: 'Calendário letivo', descricao: 'Contagem dos 200 dias e feriados', icone: Icons.calendar_month_outlined, cargos: _comum, construir: (_) => const CalendarioTela()),
    ]),
    GrupoTelas('Matrícula', [
      TelaModulo(caminho: '/educacao/vagas', titulo: 'Vagas e matrícula', descricao: 'Fila da creche e matrícula automática', icone: Icons.how_to_reg_outlined, cargos: _gestao, construir: (_) => const VagasTela()),
    ]),
    GrupoTelas('Educação infantil', [
      TelaModulo(caminho: '/educacao/portfolio', titulo: 'Portfólio infantil', descricao: 'Vivências ilustradas pelos 5 Campos da BNCC', icone: Icons.auto_awesome_mosaic_outlined, cargos: _docentesGestao, construir: (_) => const PortfolioTela()),
    ]),
    GrupoTelas('Inclusão', [
      TelaModulo(caminho: '/educacao/inclusao', titulo: 'Educação inclusiva', descricao: 'PEI da escola, currículo adaptado e PTI', icone: Icons.diversity_3_outlined, cargos: _inclusao, construir: (_) => const InclusaoTela()),
      TelaModulo(caminho: '/educacao/atividades', titulo: 'Atividades adaptadas', descricao: 'Biblioteca compartilhada escola-família-clínica', icone: Icons.extension_outlined, cargos: _inclusao, construir: (_) => const AtividadesBibliotecaTela()),
    ]),
    GrupoTelas('Pessoas', [
      TelaModulo(caminho: '/educacao/professores', titulo: 'Professores e lotação', descricao: 'Perfil docente, carga horária e acúmulo', icone: Icons.badge_outlined, cargos: _gestao, construir: (_) => const ProfessoresTela()),
      TelaModulo(caminho: '/educacao/atribuicao', titulo: 'Atribuição de aulas', descricao: 'Pontuação, classes e substituições', icone: Icons.assignment_ind_outlined, cargos: _redeAdmin, construir: (_) => const AtribuicaoTela()),
      TelaModulo(caminho: '/educacao/ponto-servidores', titulo: 'Frequência dos servidores', descricao: 'Atestados OCR e Ficha 100', icone: Icons.event_note_outlined, cargos: _gestao, construir: (_) => const PontoServidoresTela()),
      TelaModulo(caminho: '/educacao/selecao-remocao', titulo: 'Seleção e remoção', descricao: 'Processo seletivo, reserva e remoção', icone: Icons.transfer_within_a_station_rounded, cargos: _redeAdmin, construir: (_) => const SelecaoRemocaoTela()),
      TelaModulo(caminho: '/educacao/formacao', titulo: 'Formação continuada', descricao: 'Cursos HTPC e certificados QR Code', icone: Icons.workspace_premium_outlined, cargos: _comum, construir: (_) => const FormacaoTela()),
    ]),
    GrupoTelas('Apoio ao aluno', [
      TelaModulo(caminho: '/educacao/transporte', titulo: 'Transporte escolar', descricao: 'Rotas no mapa, frota e presença por QR Code', icone: Icons.directions_bus_outlined, cargos: _gestao, construir: (_) => const TransporteEscolarTela()),
      TelaModulo(caminho: '/educacao/alimentacao', titulo: 'Alimentação escolar', descricao: 'Cardápios PNAE, estoque e alergias', icone: Icons.restaurant_menu_rounded, cargos: _alimentacao, construir: (_) => const AlimentacaoTela()),
      TelaModulo(caminho: '/educacao/uniformes-material', titulo: 'Uniformes e material', descricao: 'Entrega por aluno via QR Code', icone: Icons.checkroom_outlined, cargos: _gestao, construir: (_) => const UniformesMaterialTela()),
      TelaModulo(caminho: '/educacao/biblioteca', titulo: 'Biblioteca', descricao: 'Acervo escolar, empréstimo QR e atrasos', icone: Icons.local_library_outlined, cargos: _docentesGestao, construir: (_) => const BibliotecaTela()),
    ]),
    GrupoTelas('Unidades', [
      TelaModulo(caminho: '/educacao/almoxarifado', titulo: 'Almoxarifado e patrimônio', descricao: 'Pedidos em trilha e etiquetas QR/NFC', icone: Icons.inventory_2_outlined, cargos: _gestao, construir: (_) => const AlmoxarifadoTela()),
      TelaModulo(caminho: '/educacao/manutencao-espacos', titulo: 'Manutenção e espaços', descricao: 'Chamados no mapa e reserva sem conflito', icone: Icons.build_outlined, cargos: _gestao, construir: (_) => const ManutencaoEspacosTela()),
      TelaModulo(caminho: '/educacao/qualidade', titulo: 'Qualidade dos serviços', descricao: 'Ranking e pesquisas rápidas da rede', icone: Icons.star_outline_rounded, cargos: _gestao, construir: (_) => const QualidadeServicosTela()),
    ]),
    GrupoTelas('Pedagógico', [
      TelaModulo(caminho: '/educacao/supervisao', titulo: 'Supervisão escolar', descricao: 'Roteiros, checklist e termos de visita', icone: Icons.fact_check_outlined, cargos: _gestao, construir: (_) => const SupervisaoTela()),
      TelaModulo(caminho: '/educacao/avaliacoes', titulo: 'Avaliações e simulados', descricao: 'Gabarito por foto e habilidades BNCC', icone: Icons.quiz_outlined, cargos: _docentesGestao, construir: (_) => const AvaliacoesTela()),
      TelaModulo(caminho: '/educacao/conselhos', titulo: 'Conselhos e comitês', descricao: 'Pastas de atas com assinatura gov.br', icone: Icons.gavel_outlined, cargos: _gestao, construir: (_) => const ConselhosTela()),
    ]),
    GrupoTelas('Comunidade', [
      TelaModulo(caminho: '/educacao/comunicacao', titulo: 'Comunicação e eventos', descricao: 'Avisos no app da família, APM e eventos QR', icone: Icons.campaign_outlined, cargos: _comum, construir: (_) => const ComunicacaoTela()),
    ]),
    GrupoTelas('Dados', [
      TelaModulo(caminho: '/educacao/vaar-educacenso', titulo: 'VAAR e Educacenso', descricao: 'Condicionalidades federais e SED-SP', icone: Icons.account_balance_outlined, cargos: _redeAdmin, construir: (_) => const VaarEducacensoTela()),
      TelaModulo(caminho: '/educacao/relatorios', titulo: 'Relatórios', descricao: 'Prévia em tela e leitura inteligente por IA', icone: Icons.summarize_outlined, cargos: _gestao, construir: (_) => const RelatoriosTela()),
    ]),
    GrupoTelas('Administração', [
      TelaModulo(caminho: '/educacao/acessos', titulo: 'Perfis e acessos', descricao: 'Permissões por cargo/escola e auditoria LGPD', icone: Icons.admin_panel_settings_outlined, cargos: _redeAdmin, construir: (_) => const AcessosTela()),
    ]),
  ],
);
