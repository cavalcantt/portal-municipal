import 'package:flutter/material.dart';

import 'rede.dart';

/// Disciplina da grade curricular da rede municipal.
enum Disciplina {
  portugues('Língua Portuguesa'),
  matematica('Matemática'),
  ciencias('Ciências'),
  historia('História'),
  geografia('Geografia'),
  artes('Artes'),
  educacaoFisica('Educação Física'),
  ingles('Língua Inglesa');

  const Disciplina(this.nome);
  final String nome;
}

/// Lançamento do diário de classe com conteúdo pedagógico e pendência de supervisão.
@immutable
class DiarioAula {
  const DiarioAula({
    required this.id,
    required this.escolaId,
    required this.turmaId,
    required this.disciplina,
    required this.data,
    required this.conteudo,
    required this.professor,
    this.tarefaCasa,
    this.ocorrencias,
    this.pendenteSupervisao = false,
  });

  final String id;
  final String escolaId;
  final String turmaId;
  final Disciplina disciplina;
  final DateTime data;
  final String conteudo;
  final String professor;
  final String? tarefaCasa;
  final String? ocorrencias;
  final bool pendenteSupervisao;

  /// Código identificador do lançamento da aula.
  String get codigo => 'AULA-${id.toUpperCase().replaceAll('D-', '')}';
}

/// Registro de avaliação do aluno na disciplina.
@immutable
class LancamentoNota {
  const LancamentoNota({
    required this.alunoId,
    required this.nomeAluno,
    required this.disciplina,
    required this.bimestre,
    required this.nota,
    this.recuperacao,
  });

  final String alunoId;
  final String nomeAluno;
  final Disciplina disciplina;
  final int bimestre;
  final double nota;
  final double? recuperacao;

  double get notaFinal => recuperacao != null && recuperacao! > nota ? recuperacao! : nota;
  bool get abaixoDaMedia => notaFinal < 6.0;
}

/// Simula diários e notas para as turmas da rede.
List<DiarioAula> gerarDiariosRede(RedeEducacao rede) {
  final aulas = <DiarioAula>[];
  var n = 0;
  for (final t in rede.turmas) {
    n++;
    final escola = rede.escola(t.escolaId);
    aulas.add(DiarioAula(
      id: 'd-$n',
      escolaId: escola.id,
      turmaId: t.id,
      disciplina: Disciplina.portugues,
      data: rede.hoje.subtract(Duration(days: n % 5)),
      conteudo: 'Leitura, interpretação de texto e estrutura sintática aplicada à narrativa.',
      professor: t.professor,
      tarefaCasa: 'Páginas 34 a 38 do livro didático.',
      pendenteSupervisao: (n % 4 == 0),
    ));
    aulas.add(DiarioAula(
      id: 'd-${n * 10}',
      escolaId: escola.id,
      turmaId: t.id,
      disciplina: Disciplina.matematica,
      data: rede.hoje.subtract(Duration(days: (n + 1) % 4)),
      conteudo: 'Operações fundamentais, frações e resolução de problemas práticos.',
      professor: t.professor,
      pendenteSupervisao: (n % 5 == 0),
    ));
  }
  return aulas;
}
