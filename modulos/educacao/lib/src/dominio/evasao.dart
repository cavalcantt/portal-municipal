import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import 'modelos.dart';
import 'rede.dart';

/// Nível de risco de abandono/evasão escolar.
enum NivelRisco {
  critico('Crítico', 'Risco iminente de abandono — busca ativa imediata', Cores.perigo),
  alto('Alto', 'Frequência ou rendimento em queda — intervenção da escola', Cores.alerta),
  moderado('Moderado', 'Sinais de alerta — acompanhamento preventivo', Cores.info),
  baixo('Baixo', 'Situação regular', Cores.sucesso);

  const NivelRisco(this.rotulo, this.descricao, this.cor);
  final String rotulo;
  final String descricao;
  final Color cor;
}

/// Etapa ou encaminhamento do processo de busca ativa.
enum StatusBuscaAtiva {
  pendente('Pendente', 'Busca ativa ainda não iniciada', Cores.alerta),
  contatoFamilia('Contato com família', 'Contato telefônico/mensagem realizada', Cores.info),
  visitaAgendada('Visita agendada', 'Visita domiciliar agendada pela equipe escolar', Cores.primaria),
  visitaRealizada('Visita realizada', 'Visita domiciliar concluída com relatório', Cores.primaria),
  conselhoTutelar('Conselho Tutelar', 'Encaminhado ao Conselho Tutelar / CRAS', Cores.perigo),
  resolvido('Frequência regularizada', 'Aluno retornou às aulas com frequência regular', Cores.sucesso);

  const StatusBuscaAtiva(this.rotulo, this.descricao, this.cor);
  final String rotulo;
  final String descricao;
  final Color cor;
}

/// Registro de histórico de uma ação de busca ativa.
@immutable
class RegistroBuscaAtiva {
  const RegistroBuscaAtiva({
    required this.id,
    required this.data,
    required this.status,
    required this.detalhe,
    required this.responsavel,
  });

  final String id;
  final DateTime data;
  final StatusBuscaAtiva status;
  final String detalhe;
  final String responsavel;
}

/// Avaliação de risco de evasão e acompanhamento de busca ativa de um aluno.
@immutable
class RiscoAluno {
  const RiscoAluno({
    required this.aluno,
    required this.escola,
    required this.turma,
    required this.pontuacao,
    required this.nivel,
    required this.motivos,
    required this.faltasConsecutivas,
    required this.statusBuscaAtiva,
    this.notificadoEm,
    this.historico = const [],
  });

  final Aluno aluno;
  final Escola escola;
  final Turma turma;

  /// Pontuação de risco de 0 a 100.
  final int pontuacao;
  final NivelRisco nivel;
  final List<String> motivos;
  final int faltasConsecutivas;
  final StatusBuscaAtiva statusBuscaAtiva;
  final DateTime? notificadoEm;
  final List<RegistroBuscaAtiva> historico;

  RiscoAluno copyWith({
    StatusBuscaAtiva? statusBuscaAtiva,
    DateTime? notificadoEm,
    List<RegistroBuscaAtiva>? historico,
  }) => RiscoAluno(
    aluno: aluno,
    escola: escola,
    turma: turma,
    pontuacao: pontuacao,
    nivel: nivel,
    motivos: motivos,
    faltasConsecutivas: faltasConsecutivas,
    statusBuscaAtiva: statusBuscaAtiva ?? this.statusBuscaAtiva,
    notificadoEm: notificadoEm ?? this.notificadoEm,
    historico: historico ?? this.historico,
  );
}

/// Calcula o risco de evasão de um aluno com base em frequência, faltas seguidas,
/// rendimento e vulnerabilidade social (Bolsa Família e transporte).
RiscoAluno calcularRiscoAluno(
  Aluno aluno,
  RedeEducacao rede, {
  int? faltasConsecutivas,
  StatusBuscaAtiva? status,
}) {
  final escola = rede.escola(aluno.escolaId);
  final turma = rede.turma(aluno.turmaId);
  final motivos = <String>[];
  var score = 0;

  // 1. Frequência escolar
  if (aluno.frequencia < .60) {
    score += 40;
    motivos.add('Frequência crítica (${Formato.porcento(aluno.frequencia)})');
  } else if (aluno.frequencia < .70) {
    score += 30;
    motivos.add('Frequência muito baixa (${Formato.porcento(aluno.frequencia)})');
  } else if (aluno.frequencia < .75) {
    score += 20;
    motivos.add('Frequência abaixo do mínimo legal (${Formato.porcento(aluno.frequencia)})');
  } else if (aluno.frequencia < .80) {
    score += 10;
    motivos.add('Frequência em atenção (${Formato.porcento(aluno.frequencia)})');
  }

  // 2. Faltas consecutivas (simulação determinística consistente)
  final faltas = faltasConsecutivas ??
      (aluno.infrequente(rede.hoje)
          ? 3 + (aluno.id.hashCode.abs() % 6)
          : (aluno.frequencia < .85 ? (aluno.id.hashCode.abs() % 3) : 0));

  if (faltas >= 5) {
    score += 30;
    motivos.add('$faltas faltas seguidas na última quinzena');
  } else if (faltas >= 3) {
    score += 15;
    motivos.add('$faltas faltas seguidas recentes');
  }

  // 3. Rendimento e notas
  if (aluno.media != null) {
    if (aluno.media! < 5.0) {
      score += 20;
      motivos.add('Média de notas insuficiente (${Formato.decimal(aluno.media!)})');
    } else if (aluno.media! < 6.0) {
      score += 10;
      motivos.add('Média de notas abaixo de 6,0 (${Formato.decimal(aluno.media!)})');
    }
  }

  // 4. Vulnerabilidade social (Bolsa Família)
  if (aluno.bolsaFamilia && aluno.infrequente(rede.hoje)) {
    score += 20;
    motivos.add('Bolsa Família sob risco imediato de suspensão');
  } else if (aluno.bolsaFamilia && aluno.frequencia < .80) {
    score += 10;
    motivos.add('Beneficiário Bolsa Família próximo do limite mínimo');
  }

  // 5. Transporte escolar (risco de deslocamento rural)
  if (aluno.transporte && aluno.infrequente(rede.hoje)) {
    score += 10;
    motivos.add('Reside na zona rural e depende de transporte escolar');
  }

  final pontuacao = score.clamp(0, 100);
  final nivel = switch (pontuacao) {
    >= 70 => NivelRisco.critico,
    >= 45 => NivelRisco.alto,
    >= 25 => NivelRisco.moderado,
    _ => NivelRisco.baixo,
  };

  final statusPadrao = status ?? (
    nivel == NivelRisco.critico
        ? (aluno.id.hashCode % 2 == 0 ? StatusBuscaAtiva.pendente : StatusBuscaAtiva.contatoFamilia)
        : (nivel == NivelRisco.alto ? StatusBuscaAtiva.pendente : StatusBuscaAtiva.resolvido)
  );

  return RiscoAluno(
    aluno: aluno,
    escola: escola,
    turma: turma,
    pontuacao: pontuacao,
    nivel: nivel,
    motivos: motivos,
    faltasConsecutivas: faltas,
    statusBuscaAtiva: statusPadrao,
  );
}
