import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import 'modelos.dart';
import 'rede.dart';

/// Tipo de registro de presença de um aluno em um dia letivo.
enum TipoPresenca {
  presente('Presente', 'Aluno presente em sala', Cores.sucesso),
  falta('Falta', 'Ausência não justificada', Cores.perigo),
  faltaJustificada('Justificada', 'Ausência justificada por atestado ou motivo legal', Cores.info);

  const TipoPresenca(this.rotulo, this.descricao, this.cor);
  final String rotulo;
  final String descricao;
  final Color cor;
}

/// Registro individual de presença de um aluno em uma chamada.
@immutable
class PresencaAluno {
  const PresencaAluno({
    required this.alunoId,
    required this.nomeAluno,
    required this.tipo,
    this.justificativa,
  });

  final String alunoId;
  final String nomeAluno;
  final TipoPresenca tipo;
  final String? justificativa;

  PresencaAluno copyWith({
    TipoPresenca? tipo,
    String? justificativa,
  }) => PresencaAluno(
    alunoId: alunoId,
    nomeAluno: nomeAluno,
    tipo: tipo ?? this.tipo,
    justificativa: justificativa ?? this.justificativa,
  );
}

/// Chamada diária de uma turma realizada pelo professor ou gestor.
@immutable
class ChamadaDiaria {
  const ChamadaDiaria({
    required this.id,
    required this.escolaId,
    required this.turmaId,
    required this.data,
    required this.lancadoPor,
    required this.presencas,
    this.fechada = true,
  });

  final String id;
  final String escolaId;
  final String turmaId;
  final DateTime data;
  final String lancadoPor;
  final List<PresencaAluno> presencas;
  final bool fechada;

  int get totalPresentes => presencas.where((p) => p.tipo == TipoPresenca.presente).length;
  int get totalAusentes => presencas.where((p) => p.tipo == TipoPresenca.falta).length;
  int get totalJustificadas => presencas.where((p) => p.tipo == TipoPresenca.faltaJustificada).length;
  double get taxaPresenca => presencas.isEmpty ? 0 : totalPresentes / presencas.length;
}

/// Resumo da frequência do dia por turma para monitoramento da gestão.
@immutable
class ResumoFrequenciaTurma {
  const ResumoFrequenciaTurma({
    required this.escola,
    required this.turma,
    required this.totalMatriculados,
    required this.totalPresentes,
    required this.totalFaltas,
    required this.lancamentoPendente,
    this.ultimaChamada,
  });

  final Escola escola;
  final Turma turma;
  final int totalMatriculados;
  final int totalPresentes;
  final int totalFaltas;
  final bool lancamentoPendente;
  final ChamadaDiaria? ultimaChamada;

  double get taxaPresenca => totalMatriculados == 0 ? 0 : totalPresentes / totalMatriculados;
}

/// Gera resumo de frequência das turmas com base nos alunos da rede.
List<ResumoFrequenciaTurma> gerarResumoFrequencia(RedeEducacao rede, DateTime data) {
  final resumos = <ResumoFrequenciaTurma>[];

  for (final turma in rede.turmas) {
    final escola = rede.escola(turma.escolaId);
    final alunos = rede.alunosDaTurma(turma.id);
    if (alunos.isEmpty) continue;

    // Turmas pendentes de lançamento simuladas determinísticas (1 a cada 6)
    final pendente = (turma.id.hashCode.abs() % 7) == 0;
    final presencas = <PresencaAluno>[];
    var presentes = 0;
    var faltas = 0;

    for (final a in alunos) {
      // Usa a probabilidade da frequência média do próprio aluno
      final ausenteHoje = (a.id.hashCode.abs() + data.day) % 100 > (a.frequencia * 100);
      final tipo = ausenteHoje
          ? ((a.id.hashCode % 5 == 0) ? TipoPresenca.faltaJustificada : TipoPresenca.falta)
          : TipoPresenca.presente;

      if (tipo == TipoPresenca.presente) {
        presentes++;
      } else {
        faltas++;
      }

      presencas.add(PresencaAluno(
        alunoId: a.id,
        nomeAluno: a.nome,
        tipo: tipo,
        justificativa: tipo == TipoPresenca.faltaJustificada ? 'Atestado médico entregue' : null,
      ));
    }

    final chamada = pendente
        ? null
        : ChamadaDiaria(
            id: 'ch-${turma.id}-${data.day}',
            escolaId: escola.id,
            turmaId: turma.id,
            data: data,
            lancadoPor: turma.professor,
            presencas: presencas,
          );

    resumos.add(ResumoFrequenciaTurma(
      escola: escola,
      turma: turma,
      totalMatriculados: alunos.length,
      totalPresentes: pendente ? 0 : presentes,
      totalFaltas: pendente ? 0 : faltas,
      lancamentoPendente: pendente,
      ultimaChamada: chamada,
    ));
  }

  return resumos;
}
