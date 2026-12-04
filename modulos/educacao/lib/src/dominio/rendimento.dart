import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import 'modelos.dart';
import 'rede.dart';

/// Situação acadêmica no encerramento do ano letivo.
enum SituacaoFinal {
  aprovado('Aprovado', 'Promovido para o ano seguinte por rendimento e presença', Cores.sucesso),
  conselhoClasse('Aprovado pelo Conselho', 'Promovido após deliberação do Conselho de Classe', Cores.info),
  retidoRendimento('Retido por Rendimento', 'Média anual insuficiente (< 6,0)', Cores.alerta),
  retidoFrequencia('Retido por Frequência', 'Frequência anual abaixo do limite legal (< 75%)', Cores.perigo),
  cursando('Em curso', 'Ano letivo em andamento', Cores.primaria);

  const SituacaoFinal(this.rotulo, this.descricao, this.cor);
  final String rotulo;
  final String descricao;
  final Color cor;
}

/// Registro de um ano letivo cursado no Histórico Escolar.
@immutable
class AnoHistorico {
  const AnoHistorico({
    required this.ano,
    required this.serie,
    required this.escola,
    required this.notas,
    required this.frequencia,
    required this.situacao,
  });

  final int ano;
  final String serie;
  final String escola;
  final Map<String, double> notas;
  final double frequencia;
  final SituacaoFinal situacao;
}

/// Ficha do histórico escolar consolidado de um aluno.
@immutable
class HistoricoEscolar {
  const HistoricoEscolar({
    required this.aluno,
    required this.escolaAtual,
    required this.anos,
    required this.codigoAutenticidade,
    required this.geradoEm,
  });

  final Aluno aluno;
  final Escola escolaAtual;
  final List<AnoHistorico> anos;
  final String codigoAutenticidade;
  final DateTime geradoEm;
}

/// Gera histórico simulado consistente para o aluno.
HistoricoEscolar gerarHistoricoDoAluno(Aluno aluno, RedeEducacao rede) {
  final escola = rede.escola(aluno.escolaId);
  final anoAtual = rede.hoje.year;
  final idade = aluno.idadeEm(rede.hoje);

  final anos = <AnoHistorico>[];
  if (idade >= 7) {
    anos.add(AnoHistorico(
      ano: anoAtual - 2,
      serie: '1º ano EF',
      escola: escola.nome,
      notas: const {'Língua Portuguesa': 8.5, 'Matemática': 8.0, 'Ciências': 9.0, 'História': 8.5, 'Geografia': 8.0},
      frequencia: .96,
      situacao: SituacaoFinal.aprovado,
    ));
  }
  if (idade >= 8) {
    anos.add(AnoHistorico(
      ano: anoAtual - 1,
      serie: '2º ano EF',
      escola: escola.nome,
      notas: const {'Língua Portuguesa': 7.5, 'Matemática': 7.0, 'Ciências': 8.0, 'História': 7.5, 'Geografia': 7.5},
      frequencia: .92,
      situacao: SituacaoFinal.aprovado,
    ));
  }

  // Ano atual em curso
  final media = aluno.media ?? 7.2;
  final situacaoAtual = aluno.frequencia < .75
      ? SituacaoFinal.retidoFrequencia
      : (media < 6.0 ? SituacaoFinal.retidoRendimento : SituacaoFinal.cursando);

  anos.add(AnoHistorico(
    ano: anoAtual,
    serie: rede.turma(aluno.turmaId).nome,
    escola: escola.nome,
    notas: {'Língua Portuguesa': media, 'Matemática': (media - .4).clamp(0, 10), 'Ciências': (media + .3).clamp(0, 10)},
    frequencia: aluno.frequencia,
    situacao: situacaoAtual,
  ));

  return HistoricoEscolar(
    aluno: aluno,
    escolaAtual: escola,
    anos: anos,
    codigoAutenticidade: 'MUNC-$anoAtual-${aluno.id.toUpperCase()}-${aluno.nascimento.millisecondsSinceEpoch.toString().substring(5)}',
    geradoEm: rede.hoje,
  );
}
