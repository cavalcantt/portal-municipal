import 'package:flutter/foundation.dart';

/// Vínculo funcional e perfil de lotação do servidor na rede.
enum VinculoFuncional {
  efetivo('Efetivo'),
  temporario('Temporário'),
  eventual('Eventual (Reserva)'),
  suporte('Suporte Pedagógico');

  const VinculoFuncional(this.rotulo);
  final String rotulo;
}

/// Servidor (docente ou apoio/administrativo) com carga horária, pontuação e acúmulo.
@immutable
class ProfessorServidor {
  const ProfessorServidor({
    required this.id,
    required this.codigo,
    required this.nome,
    required this.cargo,
    required this.disciplina,
    required this.vinculo,
    required this.docente,
    required this.escolaId,
    required this.escolaNome,
    required this.cargaContratada,
    required this.cargaAlocada,
    required this.acumuloCargo,
    required this.statusAcumulo,
    required this.pontuacao,
    required this.tempoServicoAnos,
    required this.titulos,
    required this.turmasAtribuidas,
  });

  final String id;
  final String codigo;
  final String nome;
  final String cargo;
  final String disciplina;
  final VinculoFuncional vinculo;
  final bool docente;
  final String escolaId;
  final String escolaNome;
  final int cargaContratada;
  final int cargaAlocada;
  final String? acumuloCargo;
  final String statusAcumulo; // Ex.: 'Regular', 'Análise pendente', 'Não possui'
  final double pontuacao;
  final int tempoServicoAnos;
  final int titulos;
  final List<String> turmasAtribuidas;

  int get horasDisponiveis => (cargaContratada - cargaAlocada).clamp(0, cargaContratada);
  double get taxaAlocacao => cargaContratada == 0 ? 1.0 : (cargaAlocada / cargaContratada).clamp(0.0, 1.0);
  bool get possuiAlerta => statusAcumulo == 'Análise pendente' || horasDisponiveis >= 10;

  ProfessorServidor copyWith({
    int? cargaAlocada,
    List<String>? turmasAtribuidas,
    String? statusAcumulo,
  }) =>
      ProfessorServidor(
        id: id,
        codigo: codigo,
        nome: nome,
        cargo: cargo,
        disciplina: disciplina,
        vinculo: vinculo,
        docente: docente,
        escolaId: escolaId,
        escolaNome: escolaNome,
        cargaContratada: cargaContratada,
        cargaAlocada: cargaAlocada ?? this.cargaAlocada,
        acumuloCargo: acumuloCargo,
        statusAcumulo: statusAcumulo ?? this.statusAcumulo,
        pontuacao: pontuacao,
        tempoServicoAnos: tempoServicoAnos,
        titulos: titulos,
        turmasAtribuidas: turmasAtribuidas ?? this.turmasAtribuidas,
      );
}

/// Turma ou bloco de aulas disponível para atribuição ou substituição pedagógica.
@immutable
class TurmaVagaAtribuicao {
  const TurmaVagaAtribuicao({
    required this.id,
    required this.codigo,
    required this.escolaNome,
    required this.turma,
    required this.disciplina,
    required this.aulasSemanais,
    required this.turno,
    this.atribuidaPara,
    this.motivoSubstituicao,
  });

  final String id;
  final String codigo;
  final String escolaNome;
  final String turma;
  final String disciplina;
  final int aulasSemanais;
  final String turno;
  final String? atribuidaPara;
  final String? motivoSubstituicao;

  bool get aberta => atribuidaPara == null;
  bool get substituicao => motivoSubstituicao != null;

  TurmaVagaAtribuicao copyWith({String? atribuidaPara}) => TurmaVagaAtribuicao(
        id: id,
        codigo: codigo,
        escolaNome: escolaNome,
        turma: turma,
        disciplina: disciplina,
        aulasSemanais: aulasSemanais,
        turno: turno,
        atribuidaPara: atribuidaPara ?? this.atribuidaPara,
        motivoSubstituicao: motivoSubstituicao,
      );
}

/// Resultado de sugestão automática de encaixe de lotação pela carga horária livre.
@immutable
class SugestaoLotacao {
  const SugestaoLotacao({required this.servidorId, required this.turmaId, required this.motivo});
  final String servidorId;
  final String turmaId;
  final String motivo;
}

/// Ordena docentes por pontuação decrescente e maior tempo de serviço (desempate).
List<ProfessorServidor> classificarPorPontuacao(List<ProfessorServidor> lista) {
  final copia = [...lista];
  copia.sort((a, b) {
    final p = b.pontuacao.compareTo(a.pontuacao);
    if (p != 0) return p;
    return b.tempoServicoAnos.compareTo(a.tempoServicoAnos);
  });
  return copia;
}

/// Procura automaticamente encaixes entre turmas abertas e professores com horas livres compatíveis.
List<SugestaoLotacao> sugerirLotacaoAutomatica(
  List<ProfessorServidor> servidores,
  List<TurmaVagaAtribuicao> vagas,
) {
  final sugestoes = <SugestaoLotacao>[];
  final classificados = classificarPorPontuacao(servidores);
  for (final v in vagas) {
    if (!v.aberta) continue;
    for (final s in classificados) {
      final compativel = s.docente &&
          s.horasDisponiveis >= v.aulasSemanais &&
          (s.disciplina == v.disciplina || s.disciplina == 'Polivalente');
      if (compativel) {
        sugestoes.add(SugestaoLotacao(
          servidorId: s.id,
          turmaId: v.id,
          motivo: '${s.nome} possui ${s.horasDisponiveis}h livres em ${s.disciplina} (${s.pontuacao.toStringAsFixed(1)} pts)',
        ));
        break;
      }
    }
  }
  return sugestoes;
}
