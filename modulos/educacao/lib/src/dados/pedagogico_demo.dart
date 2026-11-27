import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';

import '../dominio/pedagogico.dart';

final supervisaoProvider = NotifierProvider<SupervisaoNotifier, List<VisitaSupervisao>>(SupervisaoNotifier.new);

class SupervisaoNotifier extends Notifier<List<VisitaSupervisao>> {
  @override
  List<VisitaSupervisao> build() {
    final hoje = ref.watch(hojeProvider);
    return [
      VisitaSupervisao(
        id: 'sup1',
        protocolo: 'SUP-2026-019',
        escolaNome: 'EMEF Prof.ª Clara Carvalho Ferreira',
        supervisor: 'Sup. Márcia Helena Campos',
        data: hoje.subtract(const Duration(days: 2)),
        objetivo: 'Acompanhamento de alfabetização (2º ano) e vistoria de diários',
        itensChecklist: const [
          ItemRoteiroSupervisao(descricao: 'Diários de classe em dia e vistos em 100% das turmas', concluido: true),
          ItemRoteiroSupervisao(descricao: 'PEIs da educação inclusiva elaborados e assinados', concluido: false),
          ItemRoteiroSupervisao(descricao: 'Planejamento semanal alinhado às habilidades da BNCC', concluido: true),
        ],
        pendencias: 1,
        termoEmitido: false,
      ),
      VisitaSupervisao(
        id: 'sup2',
        protocolo: 'SUP-2026-014',
        escolaNome: 'EMEIF Marli Benetoli',
        supervisor: 'Sup. Carlos Roberto Lima',
        data: hoje.subtract(const Duration(days: 8)),
        objetivo: 'Revisão do plano de recomposição de matemática (6º–9º ano)',
        itensChecklist: const [
          ItemRoteiroSupervisao(descricao: 'Plano de aula e recuperação contínua registrados', concluido: true),
          ItemRoteiroSupervisao(descricao: 'Devolutiva do simulado analisada no HTPC', concluido: true),
        ],
        pendencias: 0,
        termoEmitido: true,
      ),
    ];
  }

  void alternarItemChecklist(String visitaId, int idx) {
    state = [
      for (final v in state)
        if (v.id == visitaId)
          v.copyWith(
            itensChecklist: [
              for (final (i, it) in v.itensChecklist.indexed) i == idx ? it.copyWith(concluido: !it.concluido) : it,
            ],
          )
        else
          v,
    ];
  }

  void marcarTermoEmitido(String visitaId) {
    state = [
      for (final v in state) v.id == visitaId ? v.copyWith(termoEmitido: true) : v,
    ];
  }
}

final simuladosProvider = NotifierProvider<SimuladosNotifier, List<SimuladoRede>>(SimuladosNotifier.new);

class SimuladosNotifier extends Notifier<List<SimuladoRede>> {
  @override
  List<SimuladoRede> build() {
    final hoje = ref.watch(hojeProvider);
    return [
      SimuladoRede(
        id: 'sim1',
        codigo: 'SIM-2026-03',
        titulo: 'Simulado Diagnóstico SAEB / SARESP · 3º Bimestre',
        etapa: '5º e 9º anos · Ensino Fundamental',
        data: hoje.subtract(const Duration(days: 5)),
        participantes: 412,
        mediaGeral: 7.4,
        gabaritosCorrigidosFoto: 398,
        habilidades: const [
          HabilidadeSimulado(codigo: 'EF05LP04', descricao: 'Inferir informações implícitas e efeitos de humor', acerto: 0.82),
          HabilidadeSimulado(codigo: 'EF05MA07', descricao: 'Resolver problemas de multiplicação e divisão', acerto: 0.68),
          HabilidadeSimulado(codigo: 'EF09MA13', descricao: 'Aplicar razões e proporcionalidade em situações-problema', acerto: 0.59),
          HabilidadeSimulado(codigo: 'EF09LP08', descricao: 'Identificar tese e argumentos em artigos de opinião', acerto: 0.77),
        ],
      ),
      SimuladoRede(
        id: 'sim2',
        codigo: 'AV-ALF-02',
        titulo: 'Avaliação de Fluência Leitora e Escrita',
        etapa: '1º e 2º anos · Alfabetização',
        data: hoje.subtract(const Duration(days: 14)),
        participantes: 248,
        mediaGeral: 8.1,
        gabaritosCorrigidosFoto: 248,
        habilidades: const [
          HabilidadeSimulado(codigo: 'EF02LP01', descricao: 'Leitura autônoma de pequenos textos informativos', acerto: 0.86),
          HabilidadeSimulado(codigo: 'EF02MA05', descricao: 'Adição e subtração com reagrupamento simples', acerto: 0.79),
        ],
      ),
    ];
  }

  void registrarCorrecaoFoto(String id, int quantidade) {
    state = [
      for (final s in state)
        if (s.id == id)
          s.copyWith(
            gabaritosCorrigidosFoto: s.gabaritosCorrigidosFoto + quantidade,
            participantes: s.participantes + quantidade,
          )
        else
          s,
    ];
  }
}

final conselhosProvider = NotifierProvider<ConselhosNotifier, List<AtaConselho>>(ConselhosNotifier.new);

class ConselhosNotifier extends Notifier<List<AtaConselho>> {
  @override
  List<AtaConselho> build() {
    final hoje = ref.watch(hojeProvider);
    return [
      AtaConselho(
        id: 'ata1',
        protocolo: 'ATA-CAE-2026/09',
        conselhoSigla: 'CAE',
        conselhoNome: 'Conselho de Alimentação Escolar (CAE)',
        titulo: 'Aprovação do cardápio PNAE 4º bimestre e vistoria na Creche São Francisco',
        data: hoje.subtract(const Duration(days: 3)),
        pauta: 'Conferência das notas fiscais da agricultura familiar e validação de substitutos para alunos celíacos.',
        deliberacao: 'Aprovado por unanimidade pelos 7 membros presentes.',
        assinadaDigitalmente: false,
        assinante: 'Aguardando assinatura gov.br',
      ),
      AtaConselho(
        id: 'ata2',
        protocolo: 'ATA-FUNDEB-2026/04',
        conselhoSigla: 'CACS-FUNDEB',
        conselhoNome: 'Conselho de Acompanhamento e Controle Social (FUNDEB)',
        titulo: 'Parecer bimestral de aplicação dos 70% em remuneração do magistério',
        data: hoje.subtract(const Duration(days: 11)),
        pauta: 'Análise dos balancetes mensais, folha de pagamento docente e saldo vinculado.',
        deliberacao: 'Contas aprovadas sem ressalvas.',
        assinadaDigitalmente: true,
        assinante: 'Ana Paula Ribeiro · gov.br',
      ),
      AtaConselho(
        id: 'ata3',
        protocolo: 'ATA-CME-2026/12',
        conselhoSigla: 'CME',
        conselhoNome: 'Conselho Municipal de Educação (CME)',
        titulo: 'Homologação do Calendário Letivo de 204 dias e Diretrizes do AEE',
        data: hoje.subtract(const Duration(days: 19)),
        pauta: 'Aprovação da ampliação de salas multifuncionais e metas PEI.',
        deliberacao: 'Resolução CME nº 08/2026 publicada.',
        assinadaDigitalmente: true,
        assinante: 'Prof. Rafael Augusto Neves · gov.br',
      ),
      AtaConselho(
        id: 'ata4',
        protocolo: 'ATA-ESC-2026/15',
        conselhoSigla: 'Conselho de Escola',
        conselhoNome: 'Conselho de Escola · EMEF Prof.ª Clara Carvalho Ferreira',
        titulo: 'Prestação de contas PDDE e definição de prioridades de manutenção',
        data: hoje.subtract(const Duration(days: 6)),
        pauta: 'Priorização de compra de livros literários e pintura da área infantil.',
        deliberacao: 'Plano de aplicação aprovado pelos pais, professores e servidores.',
        assinadaDigitalmente: false,
        assinante: 'Aguardando assinatura da presidência',
      ),
    ];
  }

  void assinarAta(String id, String assinante) {
    state = [
      for (final a in state)
        if (a.id == id) a.copyWith(assinadaDigitalmente: true, assinante: '$assinante · gov.br') else a,
    ];
  }
}
