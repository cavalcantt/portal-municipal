import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';

import '../dominio/pessoas.dart';
import '../dominio/pessoas_rh.dart';

final professoresProvider = NotifierProvider<ProfessoresNotifier, List<ProfessorServidor>>(ProfessoresNotifier.new);

class ProfessoresNotifier extends Notifier<List<ProfessorServidor>> {
  @override
  List<ProfessorServidor> build() => const [
        ProfessorServidor(
          id: 'p1',
          codigo: 'MAT-1042',
          nome: 'Profª Adriana Aparecida Silva',
          cargo: 'PEB I · Polivalente',
          disciplina: 'Polivalente',
          vinculo: VinculoFuncional.efetivo,
          docente: true,
          escolaId: 'e1',
          escolaNome: 'EMEF Prof.ª Clara Carvalho Ferreira',
          cargaContratada: 30,
          cargaAlocada: 30,
          acumuloCargo: null,
          statusAcumulo: 'Não possui',
          pontuacao: 94.5,
          tempoServicoAnos: 14,
          titulos: 3,
          turmasAtribuidas: ['3º ano A'],
        ),
        ProfessorServidor(
          id: 'p2',
          codigo: 'MAT-1108',
          nome: 'Prof. Marcos Vinícius Cardoso',
          cargo: 'PEB II · Matemática',
          disciplina: 'Matemática',
          vinculo: VinculoFuncional.efetivo,
          docente: true,
          escolaId: 'e2',
          escolaNome: 'EMEIF Marli Benetoli',
          cargaContratada: 40,
          cargaAlocada: 26,
          acumuloCargo: 'Rede Estadual (12h · Compatível)',
          statusAcumulo: 'Regular',
          pontuacao: 89.2,
          tempoServicoAnos: 11,
          titulos: 2,
          turmasAtribuidas: ['6º ano B', '7º ano A'],
        ),
        ProfessorServidor(
          id: 'p3',
          codigo: 'MAT-1219',
          nome: 'Profª Fernanda Gomes Duarte',
          cargo: 'PEB II · Língua Portuguesa',
          disciplina: 'Língua Portuguesa',
          vinculo: VinculoFuncional.efetivo,
          docente: true,
          escolaId: 'e1',
          escolaNome: 'EMEF Prof.ª Clara Carvalho Ferreira',
          cargaContratada: 40,
          cargaAlocada: 28,
          acumuloCargo: 'Rede Privada (Manhã · Conferir grade)',
          statusAcumulo: 'Análise pendente',
          pontuacao: 86.0,
          tempoServicoAnos: 9,
          titulos: 2,
          turmasAtribuidas: ['5º ano A', '5º ano B'],
        ),
        ProfessorServidor(
          id: 'p4',
          codigo: 'MAT-1380',
          nome: 'Profª Beatriz Helena Ramos',
          cargo: 'PEB I · Educação Infantil',
          disciplina: 'Educação Infantil',
          vinculo: VinculoFuncional.temporario,
          docente: true,
          escolaId: 'e3',
          escolaNome: 'Creche São Francisco',
          cargaContratada: 30,
          cargaAlocada: 30,
          acumuloCargo: null,
          statusAcumulo: 'Não possui',
          pontuacao: 74.8,
          tempoServicoAnos: 4,
          titulos: 1,
          turmasAtribuidas: ['Berçário II A'],
        ),
        ProfessorServidor(
          id: 'p5',
          codigo: 'MAT-0891',
          nome: 'Silvia Mara de Oliveira',
          cargo: 'Agente de Organização Escolar',
          disciplina: 'Secretaria / Apoio',
          vinculo: VinculoFuncional.efetivo,
          docente: false,
          escolaId: 'e2',
          escolaNome: 'EMEIF Marli Benetoli',
          cargaContratada: 40,
          cargaAlocada: 40,
          acumuloCargo: null,
          statusAcumulo: 'Não possui',
          pontuacao: 91.0,
          tempoServicoAnos: 16,
          titulos: 1,
          turmasAtribuidas: ['Secretaria Escolar'],
        ),
        ProfessorServidor(
          id: 'p6',
          codigo: 'MAT-1402',
          nome: 'Prof. Rafael Augusto Neves',
          cargo: 'Coordenador Pedagógico',
          disciplina: 'Gestão / HTPC',
          vinculo: VinculoFuncional.suporte,
          docente: false,
          escolaId: 'e1',
          escolaNome: 'EMEF Prof.ª Clara Carvalho Ferreira',
          cargaContratada: 40,
          cargaAlocada: 40,
          acumuloCargo: null,
          statusAcumulo: 'Não possui',
          pontuacao: 96.4,
          tempoServicoAnos: 15,
          titulos: 4,
          turmasAtribuidas: ['Suporte Pedagógico'],
        ),
      ];

  void regularizarAcumulo(String id) {
    state = [
      for (final s in state) s.id == id ? s.copyWith(statusAcumulo: 'Regular') : s,
    ];
  }

  void aplicarAlocacao(String servidorId, String nomeTurma, int horas) {
    state = [
      for (final s in state)
        s.id == servidorId
            ? s.copyWith(
                cargaAlocada: (s.cargaAlocada + horas).clamp(0, s.cargaContratada),
                turmasAtribuidas: [...s.turmasAtribuidas, nomeTurma],
              )
            : s,
    ];
  }

  void adicionar(ProfessorServidor novo) {
    state = [novo, ...state];
  }
}

final atribuicaoProvider = NotifierProvider<AtribuicaoNotifier, List<TurmaVagaAtribuicao>>(AtribuicaoNotifier.new);

class AtribuicaoNotifier extends Notifier<List<TurmaVagaAtribuicao>> {
  @override
  List<TurmaVagaAtribuicao> build() => const [
        TurmaVagaAtribuicao(
          id: 'v1',
          codigo: 'ATR-2026-01',
          escolaNome: 'EMEIF Marli Benetoli',
          turma: '8º ano B',
          disciplina: 'Matemática',
          aulasSemanais: 10,
          turno: 'Tarde',
        ),
        TurmaVagaAtribuicao(
          id: 'v2',
          codigo: 'ATR-2026-02',
          escolaNome: 'EMEF Prof.ª Clara Carvalho Ferreira',
          turma: '4º ano C',
          disciplina: 'Língua Portuguesa',
          aulasSemanais: 8,
          turno: 'Manhã',
        ),
        TurmaVagaAtribuicao(
          id: 'v3',
          codigo: 'SUB-2026-09',
          escolaNome: 'EMEIF Marli Benetoli',
          turma: 'Coordenação / HTPC',
          disciplina: 'Gestão / HTPC',
          aulasSemanais: 15,
          turno: 'Manhã',
          motivoSubstituicao: 'Licença-prêmio do titular (15 dias)',
        ),
        TurmaVagaAtribuicao(
          id: 'v4',
          codigo: 'ATR-2026-03',
          escolaNome: 'EMEIF Marli Benetoli (Rural)',
          turma: 'Multisseriada 1º–3º',
          disciplina: 'Polivalente',
          aulasSemanais: 20,
          turno: 'Manhã',
          atribuidaPara: 'Profª Adriana Aparecida Silva',
        ),
      ];

  void atribuir(String vagaId, String servidorNome) {
    state = [
      for (final v in state) v.id == vagaId ? v.copyWith(atribuidaPara: servidorNome) : v,
    ];
  }
}

final pontoServidoresProvider = NotifierProvider<PontoServidoresNotifier, ({List<RegistroFrequenciaServidor> registros, List<AtestadoProtocolo> atestados})>(PontoServidoresNotifier.new);

class PontoServidoresNotifier extends Notifier<({List<RegistroFrequenciaServidor> registros, List<AtestadoProtocolo> atestados})> {
  @override
  ({List<RegistroFrequenciaServidor> registros, List<AtestadoProtocolo> atestados}) build() {
    final hoje = ref.watch(hojeProvider);
    return (
      registros: const [
        RegistroFrequenciaServidor(id: 'f1', codigo: 'MAT-1042', servidorNome: 'Profª Adriana Aparecida Silva', cargo: 'PEB I', escolaNome: 'EMEF Clara Carvalho', diasTrabalhados: 194, faltasAbonadas: 2, faltasJustificadas: 1, faltasInjustificadas: 0, licencas: 0, atestadoPendente: false),
        RegistroFrequenciaServidor(id: 'f2', codigo: 'MAT-1108', servidorNome: 'Prof. Marcos Vinícius Cardoso', cargo: 'PEB II', escolaNome: 'EMEIF Marli Benetoli', diasTrabalhados: 188, faltasAbonadas: 3, faltasJustificadas: 4, faltasInjustificadas: 0, licencas: 2, atestadoPendente: true),
        RegistroFrequenciaServidor(id: 'f3', codigo: 'MAT-1219', servidorNome: 'Profª Fernanda Gomes Duarte', cargo: 'PEB II', escolaNome: 'EMEF Clara Carvalho', diasTrabalhados: 191, faltasAbonadas: 1, faltasJustificadas: 2, faltasInjustificadas: 1, licencas: 0, atestadoPendente: false),
        RegistroFrequenciaServidor(id: 'f4', codigo: 'MAT-0891', servidorNome: 'Silvia Mara de Oliveira', cargo: 'Agente Escolar', escolaNome: 'EMEIF Marli Benetoli', diasTrabalhados: 197, faltasAbonadas: 1, faltasJustificadas: 0, faltasInjustificadas: 0, licencas: 0, atestadoPendente: false),
      ],
      atestados: [
        AtestadoProtocolo(id: 'at1', protocolo: 'AT-2026/088', servidorNome: 'Prof. Marcos Vinícius Cardoso', cid: 'J06.9 (Infecção vias aéreas)', crm: 'CRM-SP 148.920', dias: 2, dataInicio: hoje.subtract(const Duration(days: 1)), validadoOcr: true, status: 'Aguardando deferimento'),
        AtestadoProtocolo(id: 'at2', protocolo: 'AT-2026/081', servidorNome: 'Profª Fernanda Gomes Duarte', cid: 'M54.5 (Lombalgia)', crm: 'CRM-SP 112.405', dias: 1, dataInicio: hoje.subtract(const Duration(days: 12)), validadoOcr: true, status: 'Deferido'),
      ],
    );
  }

  void adicionarAtestado(AtestadoProtocolo at) {
    state = (registros: state.registros, atestados: [at, ...state.atestados]);
  }

  void deferirAtestado(String id) {
    state = (
      registros: state.registros,
      atestados: [
        for (final a in state.atestados) a.id == id ? a.copyWith(status: 'Deferido') : a,
      ],
    );
  }
}

final selecaoRemocaoProvider = NotifierProvider<SelecaoRemocaoNotifier, List<CandidatoCertame>>(SelecaoRemocaoNotifier.new);

class SelecaoRemocaoNotifier extends Notifier<List<CandidatoCertame>> {
  @override
  List<CandidatoCertame> build() => const [
        CandidatoCertame(id: 'c1', inscricao: 'SEL-0014', nome: 'Mariana Costa Belchior', modalidade: ModalidadeCertame.seletivo, cargo: 'PEB I · Educação Infantil', notaProva: 78.0, notaTitulos: 12.5, status: SituacaoCandidato.classificado, escolaDestino: 'Creche São Francisco'),
        CandidatoCertame(id: 'c2', inscricao: 'SEL-0029', nome: 'Lucas Pereira Andrade', modalidade: ModalidadeCertame.seletivo, cargo: 'PEB II · Ciências', notaProva: 74.5, notaTitulos: 10.0, status: SituacaoCandidato.convocado, escolaDestino: 'EMEIF Marli Benetoli'),
        CandidatoCertame(id: 'c3', inscricao: 'RES-0102', nome: 'Tatiane Moura Vieira', modalidade: ModalidadeCertame.reserva, cargo: 'Professor Eventual · PEB I', notaProva: 68.0, notaTitulos: 14.0, status: SituacaoCandidato.classificado, escolaDestino: 'Rede Municipal (Plantão)'),
        CandidatoCertame(id: 'c4', inscricao: 'RES-0118', nome: 'Gabriel Henrique Tavares', modalidade: ModalidadeCertame.reserva, cargo: 'Professor Eventual · Ed. Física', notaProva: 71.0, notaTitulos: 8.5, status: SituacaoCandidato.convocado, escolaDestino: 'EMEF Clara Carvalho'),
        CandidatoCertame(id: 'c5', inscricao: 'REM-0005', nome: 'Profª Renata Campos Nogueira', modalidade: ModalidadeCertame.remocao, cargo: 'PEB I · Ensino Fundamental', notaProva: 85.0, notaTitulos: 15.0, status: SituacaoCandidato.classificado, escolaDestino: 'EMEF Clara Carvalho (Centro)'),
      ];

  void convocar(String id) {
    state = [
      for (final c in state) c.id == id ? c.copyWith(status: SituacaoCandidato.convocado) : c,
    ];
  }
}

final formacaoProvider = NotifierProvider<FormacaoNotifier, List<CursoFormacao>>(FormacaoNotifier.new);

class FormacaoNotifier extends Notifier<List<CursoFormacao>> {
  @override
  List<CursoFormacao> build() {
    final hoje = ref.watch(hojeProvider);
    return [
      CursoFormacao(id: 'cur1', codigo: 'FOR-2026-01', titulo: 'Alfabetização e Letramento com apoio da BNCC', trilha: 'Anos Iniciais', cargaHoraria: 40, ministrante: 'Dra. Helena Borges', dataInicio: hoje.subtract(const Duration(days: 40)), inscritos: 86, concluintes: 78, modalidade: 'Híbrido (HTPC + EAD)'),
      CursoFormacao(id: 'cur2', codigo: 'FOR-2026-02', titulo: 'Práticas de AEE, PEI e Comunicação Alternativa (TEA)', trilha: 'Educação Inclusiva', cargaHoraria: 30, ministrante: 'Profª Luciana Ferreira', dataInicio: hoje.subtract(const Duration(days: 22)), inscritos: 64, concluintes: 59, modalidade: 'Presencial · Auriflama'),
      CursoFormacao(id: 'cur3', codigo: 'FOR-2026-03', titulo: 'Cultura Digital, Diário Online e Uso Pedagógico de IA', trilha: 'Inovação & Gestão', cargaHoraria: 20, ministrante: 'Equipe EducaIn SP', dataInicio: hoje.subtract(const Duration(days: 10)), inscritos: 112, concluintes: 92, modalidade: 'Online ao vivo'),
    ];
  }

  void adicionar(CursoFormacao curso) => state = [curso, ...state];
}
