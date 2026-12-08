import 'package:flutter/foundation.dart';

/// Cardápio semanal segmentado por faixa etária (PNAE).
@immutable
class CardapioMerenda {
  const CardapioMerenda({
    required this.id,
    required this.diaSemana,
    required this.faixaEtaria,
    required this.pratoPrincipal,
    required this.acompanhamento,
    required this.kcal,
    required this.agriculturaFamiliar,
    required this.alergenos,
    required this.nutricionistaCrn,
  });

  final String id;
  final String diaSemana;
  final String faixaEtaria; // Creche, Pré-escola, Fundamental
  final String pratoPrincipal;
  final String acompanhamento;
  final int kcal;
  final bool agriculturaFamiliar;
  final List<String> alergenos;
  final String nutricionistaCrn;
}

/// Item da despensa/estoque de merenda por unidade escolar com controle de lote e validade.
@immutable
class ItemEstoqueMerenda {
  const ItemEstoqueMerenda({
    required this.id,
    required this.codigo,
    required this.nome,
    required this.escolaNome,
    required this.unidade,
    required this.saldo,
    required this.minimo,
    required this.maximo,
    required this.validadeDias,
    required this.lote,
  });

  final String id;
  final String codigo;
  final String nome;
  final String escolaNome;
  final String unidade;
  final double saldo;
  final double minimo;
  final double maximo;
  final int validadeDias;
  final String lote;

  bool get abaixoMinimo => saldo <= minimo;
  bool get pertoVencer => validadeDias <= 20;
  double get fracaoEstoque => maximo <= 0 ? 0.0 : (saldo / maximo).clamp(0.0, 1.0);

  ItemEstoqueMerenda copyWith({double? saldo}) => ItemEstoqueMerenda(
        id: id,
        codigo: codigo,
        nome: nome,
        escolaNome: escolaNome,
        unidade: unidade,
        saldo: saldo ?? this.saldo,
        minimo: minimo,
        maximo: maximo,
        validadeDias: validadeDias,
        lote: lote,
      );
}

/// Alerta alimentar ligado ao prontuário e PEI do aluno.
@immutable
class RestricaoAlimentarAluno {
  const RestricaoAlimentarAluno({
    required this.alunoNome,
    required this.escolaNome,
    required this.turma,
    required this.alergia,
    required this.gravidade,
    required this.cardapioAlternativo,
  });

  final String alunoNome;
  final String escolaNome;
  final String turma;
  final String alergia;
  final String gravidade;
  final String cardapioAlternativo;
}

/// Resumo de kits de uniforme escolar e kits de material didático.
@immutable
class ItemKitUniforme {
  const ItemKitUniforme({
    required this.id,
    required this.codigo,
    required this.materialEscolar,
    required this.nome,
    required this.etapa,
    required this.estoqueDisponivel,
    required this.entregues,
    required this.metaAlunos,
  });

  final String id;
  final String codigo;
  final bool materialEscolar;
  final String nome;
  final String etapa;
  final int estoqueDisponivel;
  final int entregues;
  final int metaAlunos;

  double get cobertura => metaAlunos == 0 ? 1.0 : (entregues / metaAlunos).clamp(0.0, 1.0);
}

/// Entrega nominal por aluno validada com QR Code.
@immutable
class EntregaKitAluno {
  const EntregaKitAluno({
    required this.id,
    required this.protocolo,
    required this.alunoNome,
    required this.escolaNome,
    required this.materialEscolar,
    required this.itens,
    required this.tamanho,
    required this.entregue,
    this.dataEntrega,
  });

  final String id;
  final String protocolo;
  final String alunoNome;
  final String escolaNome;
  final bool materialEscolar;
  final String itens;
  final String tamanho;
  final bool entregue;
  final DateTime? dataEntrega;

  EntregaKitAluno copyWith({bool? entregue, DateTime? dataEntrega}) => EntregaKitAluno(
        id: id,
        protocolo: protocolo,
        alunoNome: alunoNome,
        escolaNome: escolaNome,
        materialEscolar: materialEscolar,
        itens: itens,
        tamanho: tamanho,
        entregue: entregue ?? this.entregue,
        dataEntrega: dataEntrega ?? this.dataEntrega,
      );
}

/// Livro do acervo das salas de leitura/bibliotecas escolares.
@immutable
class LivroAcervo {
  const LivroAcervo({
    required this.id,
    required this.codigo,
    required this.titulo,
    required this.autor,
    required this.categoria,
    required this.escolaNome,
    required this.disponiveis,
    required this.totalExemplares,
    required this.emprestimosMes,
  });

  final String id;
  final String codigo;
  final String titulo;
  final String autor;
  final String categoria;
  final String escolaNome;
  final int disponiveis;
  final int totalExemplares;
  final int emprestimosMes;
}

/// Empréstimo por QR Code com rastreamento de atraso e aviso à família.
@immutable
class EmprestimoBiblioteca {
  const EmprestimoBiblioteca({
    required this.id,
    required this.protocolo,
    required this.livroTitulo,
    required this.alunoNome,
    required this.escolaNome,
    required this.dataEmprestimo,
    required this.dataPrevista,
    required this.diasAtraso,
    required this.avisoEnviado,
    required this.devolvido,
  });

  final String id;
  final String protocolo;
  final String livroTitulo;
  final String alunoNome;
  final String escolaNome;
  final DateTime dataEmprestimo;
  final DateTime dataPrevista;
  final int diasAtraso;
  final bool avisoEnviado;
  final bool devolvido;

  bool get atrasado => !devolvido && diasAtraso > 0;

  EmprestimoBiblioteca copyWith({bool? avisoEnviado, bool? devolvido}) => EmprestimoBiblioteca(
        id: id,
        protocolo: protocolo,
        livroTitulo: livroTitulo,
        alunoNome: alunoNome,
        escolaNome: escolaNome,
        dataEmprestimo: dataEmprestimo,
        dataPrevista: dataPrevista,
        diasAtraso: devolvido == true ? 0 : diasAtraso,
        avisoEnviado: avisoEnviado ?? this.avisoEnviado,
        devolvido: devolvido ?? this.devolvido,
      );
}
