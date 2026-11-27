import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

/// Situação do fluxo de aprovação do plano de aula semanal.
enum StatusPlanoAula {
  rascunho('Rascunho', Cores.textoSuave, 0),
  aguardandoAprovacao('Aguardando aprovação', Cores.alerta, 1),
  devolvido('Ajuste solicitado', Cores.perigo, 1),
  aprovado('Aprovado', Cores.sucesso, 2);

  const StatusPlanoAula(this.rotulo, this.cor, this.etapa);
  final String rotulo;
  final Color cor;
  final int etapa;
}

/// Planejamento pedagógico semanal com habilidades BNCC e adaptações para alunos com PEI.
@immutable
class PlanoAula {
  const PlanoAula({
    required this.id,
    required this.escolaNome,
    required this.turmaNome,
    required this.componente,
    required this.semana,
    required this.professorNome,
    required this.objetivos,
    required this.bncc,
    required this.conteudo,
    required this.metodologia,
    required this.avaliacao,
    required this.adaptacaoPei,
    required this.status,
    this.comentarioCoordenacao = '',
  });

  final String id;
  final String escolaNome;
  final String turmaNome;
  final String componente;
  final String semana;
  final String professorNome;
  final String objetivos;
  final List<String> bncc;
  final String conteudo;
  final String metodologia;
  final String avaliacao;
  final String adaptacaoPei;
  final StatusPlanoAula status;
  final String comentarioCoordenacao;

  PlanoAula copyWith({StatusPlanoAula? status, String? comentarioCoordenacao}) => PlanoAula(
        id: id,
        escolaNome: escolaNome,
        turmaNome: turmaNome,
        componente: componente,
        semana: semana,
        professorNome: professorNome,
        objetivos: objetivos,
        bncc: bncc,
        conteudo: conteudo,
        metodologia: metodologia,
        avaliacao: avaliacao,
        adaptacaoPei: adaptacaoPei,
        status: status ?? this.status,
        comentarioCoordenacao: comentarioCoordenacao ?? this.comentarioCoordenacao,
      );
}

/// Catálogo rápido de habilidades BNCC por componente para busca no planejamento.
const catalogoBnccPlanejamento = <(String codigo, String componente, String descricao)>[
  ('EF03LP01', 'Língua Portuguesa', 'Ler e escrever palavras com correspondências regulares contextuais.'),
  ('EF03LP08', 'Língua Portuguesa', 'Identificar e diferenciar substantivos e verbos em textos curtos.'),
  ('EF03MA05', 'Matemática', 'Utilizar diferentes procedimentos de cálculo mental e escrito na adição/subtração.'),
  ('EF03MA07', 'Matemática', 'Resolver e elaborar problemas de multiplicação com significados de adição de parcelas.'),
  ('EF03CI04', 'Ciências', 'Identificar características sobre o modo de vida dos animais em diferentes ambientes.'),
  ('EI03EF01', 'Educação Infantil', 'Expressar ideias, desejos e sentimentos sobre suas vivências em rodas de conversa.'),
];
