import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';

import '../dominio/comunidade_dados.dart';

final comunicacaoProvider = NotifierProvider<ComunicacaoNotifier, ({List<ComunicadoRede> comunicados, List<EventoComunidade> eventos})>(ComunicacaoNotifier.new);

class ComunicacaoNotifier extends Notifier<({List<ComunicadoRede> comunicados, List<EventoComunidade> eventos})> {
  @override
  ({List<ComunicadoRede> comunicados, List<EventoComunidade> eventos}) build() {
    final hoje = ref.watch(hojeProvider);
    return (
      comunicados: [
        ComunicadoRede(id: 'cm1', codigo: 'COM-2026-41', titulo: 'Campanha de Vacinação nas Creches e EMEIs', mensagem: 'Levar carteirinha de vacinação para conferência integrada com a Saúde.', publicoAlvo: 'Todas as creches e EMEIs', data: hoje.subtract(const Duration(days: 1)), enviados: 420, lidos: 382, apm: false),
        ComunicadoRede(id: 'cm2', codigo: 'COM-2026-39', titulo: 'Plantão de Entrega de Boletins e Matrículas 2027', mensagem: 'Atendimento aos responsáveis com envio digital imediato pelo app.', publicoAlvo: 'Toda a rede municipal', data: hoje.subtract(const Duration(days: 3)), enviados: 1240, lidos: 1090, apm: false),
        ComunicadoRede(id: 'cm3', codigo: 'APM-2026-12', titulo: 'Convocação Assembleia APM · Prestação de Contas PDDE', mensagem: 'Aprovação do plano de aplicação dos recursos federais da unidade.', publicoAlvo: 'EMEB Dr. Antônio Pinto (APM)', data: hoje.subtract(const Duration(days: 5)), enviados: 310, lidos: 245, apm: true),
      ],
      eventos: [
        EventoComunidade(id: 'ev1', codigo: 'EVT-2026-08', titulo: 'Reunião Bimestral de Pais e Mestres (3º Bimestre)', escolaNome: 'EMEB Dr. Antônio Pinto de Oliveira', local: 'Auditório e Salas de Aula', data: hoje.add(const Duration(days: 4)), vagas: 300, inscritos: 218, reuniaoPais: true, confirmadoUsuario: false),
        EventoComunidade(id: 'ev2', codigo: 'EVT-2026-09', titulo: 'Mostra Cultural e Feira Literária das Escolas', escolaNome: 'Rede Municipal de Guararapes', local: 'Praça Central', data: hoje.add(const Duration(days: 11)), vagas: 800, inscritos: 540, reuniaoPais: false, confirmadoUsuario: true),
      ],
    );
  }

  void enviarComunicado(ComunicadoRede novo) {
    state = (comunicados: [novo, ...state.comunicados], eventos: state.eventos);
  }

  void confirmarInscricaoEvento(String id) {
    state = (
      comunicados: state.comunicados,
      eventos: [
        for (final e in state.eventos)
          if (e.id == id && !e.confirmadoUsuario) e.copyWith(inscritos: e.inscritos + 1, confirmadoUsuario: true) else e,
      ],
    );
  }
}

final vaarProvider = NotifierProvider<VaarNotifier, ({List<CondicionalidadeVaar> condicionalidades, List<PendenciaCenso> pendenciasCenso})>(VaarNotifier.new);

class VaarNotifier extends Notifier<({List<CondicionalidadeVaar> condicionalidades, List<PendenciaCenso> pendenciasCenso})> {
  @override
  ({List<CondicionalidadeVaar> condicionalidades, List<PendenciaCenso> pendenciasCenso}) build() => const (
        condicionalidades: [
          CondicionalidadeVaar(id: 'vr1', codigo: 'VAAR-I', titulo: 'Provimento de diretores por critérios técnicos de mérito', descricao: 'Lei Municipal regulamentada e seleção concluída na rede.', pesoPercentual: 25, atendida: true),
          CondicionalidadeVaar(id: 'vr2', codigo: 'VAAR-II', titulo: 'Participação mínima de 80% nas avaliações nacionais (SAEB)', descricao: 'Frequência aferida nos simulados e provas diagnósticas do 5º e 9º anos.', pesoPercentual: 25, atendida: true),
          CondicionalidadeVaar(id: 'vr3', codigo: 'VAAR-III', titulo: 'Redução de desigualdades e acompanhamento de inclusão', descricao: 'Vincular PEIs e busca ativa de 100% dos alunos em vulnerabilidade.', pesoPercentual: 25, atendida: false, pendencia: '2 alunos da inclusão ainda sem PEI fechado no sistema'),
          CondicionalidadeVaar(id: 'vr4', codigo: 'VAAR-IV', titulo: 'Regime de colaboração e envio tempestivo do Educacenso/SED', descricao: 'Transmitir fichas de matrícula e movimento sem inconsistências até o corte.', pesoPercentual: 25, atendida: true),
        ],
        pendenciasCenso: [
          PendenciaCenso(id: 'pc1', codigo: 'INEP-014', entidade: 'Aluno · RA-0412', escolaNome: 'EMEB Rural Córrego Azul', campoFaltante: 'Certidão de nascimento / NIS sem dígito verificador', corrigida: false),
          PendenciaCenso(id: 'pc2', codigo: 'INEP-029', entidade: 'Turma · 2º ano B', escolaNome: 'EMEB Adelmo Almeida', campoFaltante: 'Confirmar código de etapa multisseriada no Censo Escolar', corrigida: false),
          PendenciaCenso(id: 'pc3', codigo: 'SED-108', entidade: 'Docente · MAT-1219', escolaNome: 'EMEB Dr. Antônio Pinto', campoFaltante: 'Carga horária de HTPC sincronizada com SED-SP', corrigida: true),
        ],
      );

  void validarCondicionalidade(String id) {
    state = (
      condicionalidades: [for (final c in state.condicionalidades) c.id == id ? c.copyWith(atendida: true) : c],
      pendenciasCenso: state.pendenciasCenso,
    );
  }

  void corrigirPendencia(String id) {
    state = (
      condicionalidades: state.condicionalidades,
      pendenciasCenso: [for (final p in state.pendenciasCenso) p.id == id ? p.copyWith(corrigida: true) : p],
    );
  }
}

final relatoriosProvider = Provider<List<ModeloRelatorioRede>>((ref) => const [
      ModeloRelatorioRede(
        id: 'rel1',
        codigo: 'REL-GER-01',
        pasta: 'Gerenciais',
        titulo: 'Quadro Resumo da Rede Municipal por Unidade',
        subtitulo: 'Matrículas, vagas livres, frequência média e média de rendimento',
        leituraIA: 'A rede opera com 91,4% de frequência consolidada e 1.251 alunos ativos. Creche Dona Emília concentra a maior demanda por novas vagas.',
        colunas: ['Unidade Escolar', 'Alunos', 'Ocupação', 'Frequência', 'Média'],
        linhas: [
          ['EMEB Dr. Antônio Pinto', '412', '96%', '93,2%', '7,8'],
          ['EMEB Adelmo Almeida', '388', '92%', '90,4%', '7,2'],
          ['Creche Dona Emília', '196', '100%', '88,9%', 'Infantil'],
        ],
      ),
      ModeloRelatorioRede(
        id: 'rel2',
        codigo: 'REL-PED-04',
        pasta: 'Pedagógicos',
        titulo: 'Fechamento Bimestral de Notas e Frequência (Bolsa Família)',
        subtitulo: 'Acompanhamento de condicionalidade de 75% (Fund.) e 60% (Infantil)',
        leituraIA: '4 estudantes do Bolsa Família estão abaixo da frequência mínima exigida e já possuem ficha de busca ativa iniciada.',
        colunas: ['RA', 'Aluno', 'Escola', 'Frequência', 'Situação'],
        linhas: [
          ['RA-0199', 'Alice Almeida Barbosa', 'EMEB Dr. Antônio Pinto', '86,2%', 'Regular'],
          ['RA-0482', 'Lucas Mateus Pereira', 'EMEB Adelmo Almeida', '71,4%', 'Busca Ativa'],
        ],
      ),
      ModeloRelatorioRede(
        id: 'rel3',
        codigo: 'REL-RH-02',
        pasta: 'Pessoas & RH',
        titulo: 'Espelho Consolidado da Ficha 100 e Quadro Docente',
        subtitulo: 'Dias trabalhados, faltas abonadas/justificadas e carga alocada',
        leituraIA: 'Taxa de assiduidade dos servidores está em 98,1%, sem faltas injustificadas pendentes de justificativa.',
        colunas: ['Matrícula', 'Servidor', 'Cargo', 'Carga', 'Assiduidade'],
        linhas: [
          ['MAT-1042', 'Profª Adriana Aparecida Silva', 'PEB I', '30/30h', '98,5%'],
          ['MAT-1108', 'Prof. Marcos Vinícius Cardoso', 'PEB II', '26/40h', '96,4%'],
        ],
      ),
      ModeloRelatorioRede(
        id: 'rel4',
        codigo: 'REL-CEN-01',
        pasta: 'Apoio & Censo',
        titulo: 'Demonstrativo VAAR / Educacenso e Transporte Rural',
        subtitulo: 'Indicadores de condicionalidades federais e linhas de ônibus',
        leituraIA: 'Prontidão do VAAR em 75%; restam apenas 2 pendências cadastrais simples para atingir 100% antes da transmissão ao INEP.',
        colunas: ['Eixo', 'Indicador', 'Meta', 'Atual', 'Status'],
        linhas: [
          ['VAAR', 'Condicionalidades I–IV', '100%', '75%', 'Em fechamento'],
          ['Transporte', 'Pontualidade da frota', '95%', '98,2%', 'Acima da meta'],
        ],
      ),
    ]);

final acessosProvider = NotifierProvider<AcessosNotifier, ({List<PerfilAcessoSistema> perfis, List<RegistroAuditoria> logs})>(AcessosNotifier.new);

class AcessosNotifier extends Notifier<({List<PerfilAcessoSistema> perfis, List<RegistroAuditoria> logs})> {
  @override
  ({List<PerfilAcessoSistema> perfis, List<RegistroAuditoria> logs}) build() {
    final hoje = ref.watch(hojeProvider);
    return (
      perfis: const [
        PerfilAcessoSistema(id: 'pf1', cargo: 'Secretário(a) de Educação', escopo: 'Todas as unidades da rede', usuariosAtivos: 2, podeEditarNotas: true, podeEmitirDocumentos: true, podeVerDadosSensiveisLgpd: true, podeGerenciarUsuarios: true),
        PerfilAcessoSistema(id: 'pf2', cargo: 'Diretor(a) de Escola', escopo: 'Somente a própria escola vinculada', usuariosAtivos: 12, podeEditarNotas: true, podeEmitirDocumentos: true, podeVerDadosSensiveisLgpd: true, podeGerenciarUsuarios: false),
        PerfilAcessoSistema(id: 'pf3', cargo: 'Professor(a) Regente', escopo: 'Somente suas turmas atribuídas', usuariosAtivos: 148, podeEditarNotas: true, podeEmitirDocumentos: false, podeVerDadosSensiveisLgpd: false, podeGerenciarUsuarios: false),
        PerfilAcessoSistema(id: 'pf4', cargo: 'Nutricionista / Transporte', escopo: 'Merenda PNAE ou Frotas escolares', usuariosAtivos: 8, podeEditarNotas: false, podeEmitirDocumentos: true, podeVerDadosSensiveisLgpd: false, podeGerenciarUsuarios: false),
      ],
      logs: [
        RegistroAuditoria(id: 'lg1', usuario: 'Ana Paula Ribeiro (Secretária)', acao: 'Emitiu Histórico Escolar · Protocolo DOC-2026-091', unidade: 'Secretaria Municipal', dataHora: hoje),
        RegistroAuditoria(id: 'lg2', usuario: 'Márcia Regina Lopes (Diretora)', acao: 'Visualizou Prontuário Inclusivo PEI (LGPD Audit)', unidade: 'EMEB Dr. Antônio Pinto', dataHora: hoje.subtract(const Duration(hours: 2))),
        RegistroAuditoria(id: 'lg3', usuario: 'Profª Adriana Silva', acao: 'Lançou frequência diária da turma 3º ano A', unidade: 'EMEB Dr. Antônio Pinto', dataHora: hoje.subtract(const Duration(hours: 4))),
      ],
    );
  }

  void alternarPermissao(String id, {bool? notas, bool? docs, bool? lgpd}) {
    state = (
      perfis: [
        for (final p in state.perfis)
          if (p.id == id) p.copyWith(podeEditarNotas: notas, podeEmitirDocumentos: docs, podeVerDadosSensiveisLgpd: lgpd) else p,
      ],
      logs: state.logs,
    );
  }
}

final facialProvider = NotifierProvider<FacialNotifier, List<RegistroFacialAluno>>(FacialNotifier.new);

class FacialNotifier extends Notifier<List<RegistroFacialAluno>> {
  @override
  List<RegistroFacialAluno> build() {
    final hoje = ref.watch(hojeProvider);
    return [
      RegistroFacialAluno(id: 'fc1', ra: 'RA-0199', alunoNome: 'Alice Almeida Barbosa', escolaNome: 'EMEB Dr. Antônio Pinto', turmaNome: '5º ano A', responsavel: 'Carlos Martins Barbosa', consentimentoLgpd: true, ultimaEntrada: hoje.subtract(const Duration(minutes: 45)), metodoUltimoRegistro: 'Reconhecimento Facial · Portaria A'),
      RegistroFacialAluno(id: 'fc2', ra: 'RA-0482', alunoNome: 'Lucas Mateus Pereira', escolaNome: 'EMEB Adelmo Almeida', turmaNome: '7º ano B', responsavel: 'Patrícia Pereira', consentimentoLgpd: false, ultimaEntrada: hoje.subtract(const Duration(minutes: 32)), metodoUltimoRegistro: 'Carteirinha QR Code (sem biometria facial)'),
      const RegistroFacialAluno(id: 'fc3', ra: 'RA-0669', alunoNome: 'Helena Ribeiro Souza', escolaNome: 'EMEI Profª Maria Cecília', turmaNome: 'Pré I A', responsavel: 'Juliana Ribeiro', consentimentoLgpd: true, ultimaEntrada: null, metodoUltimoRegistro: null),
      RegistroFacialAluno(id: 'fc4', ra: 'RA-0712', alunoNome: 'Enzo Gabriel Santos', escolaNome: 'Creche Dona Emília', turmaNome: 'Maternal II', responsavel: 'Renata Santos', consentimentoLgpd: true, ultimaEntrada: hoje.subtract(const Duration(minutes: 55)), metodoUltimoRegistro: 'Reconhecimento Facial · Portaria Infantil'),
    ];
  }

  void alternarConsentimento(String id) {
    state = [
      for (final r in state) r.id == id ? r.copyWith(consentimentoLgpd: !r.consentimentoLgpd) : r,
    ];
  }

  void simularEntradaPortaria(String id, DateTime agora) {
    state = [
      for (final r in state)
        if (r.id == id)
          r.copyWith(
            ultimaEntrada: agora,
            metodoUltimoRegistro: r.consentimentoLgpd
                ? 'Reconhecimento Facial · Aviso enviado ao app da família'
                : 'Carteirinha QR Code · Consentimento facial não autorizado',
          )
        else
          r,
    ];
  }
}
