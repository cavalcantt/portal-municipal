import 'package:flutter/material.dart';

import 'grade_funcional_motor.dart';

/// Modo de apresentação da listagem de registros.
enum ModoVisaoDados {
  cartoes('Cards', Icons.view_agenda_rounded),
  grade('Grid', Icons.table_chart_rounded);

  const ModoVisaoDados(this.rotulo, this.icone);
  final String rotulo;
  final IconData icone;
}

/// Densidade vertical das linhas da grade funcional.
enum DensidadeGrade {
  confortavel('Confortável', 46.0),
  compacta('Compacta', 34.0);

  const DensidadeGrade(this.rotulo, this.alturaLinha);
  final String rotulo;
  final double alturaLinha;
}

/// Direção de ordenação de uma coluna da grade.
enum DirecaoOrdenacaoGrade { nenhuma, crescente, decrescente }

/// Tipos de agregação disponíveis no rodapé e na barra de status.
enum TipoAgregacao {
  nenhuma('Sem total', Icons.block_rounded),
  soma('Soma', Icons.functions_rounded),
  media('Média', Icons.calculate_outlined),
  minimo('Mínimo', Icons.vertical_align_bottom_rounded),
  maximo('Máximo', Icons.vertical_align_top_rounded),
  mediana('Mediana', Icons.linear_scale_rounded),
  contagem('Contagem', Icons.tag_rounded);

  const TipoAgregacao(this.rotulo, this.icone);
  final String rotulo;
  final IconData icone;

  TipoAgregacao proximo({required bool permitirMatematicas}) {
    final ciclo = permitirMatematicas
        ? TipoAgregacao.values
        : const [TipoAgregacao.contagem, TipoAgregacao.nenhuma];
    final i = ciclo.indexOf(this);
    return ciclo[(i + 1) % ciclo.length];
  }
}

/// Operações básicas para criar colunas calculadas em tempo real.
enum OperacaoCalculo {
  adicao('+', 'Somar (A + B)'),
  subtracao('−', 'Subtrair (A − B)'),
  multiplicacao('×', 'Multiplicar (A × B)'),
  divisao('÷', 'Dividir (A ÷ B)'),
  percentual('%', 'Percentual (A ÷ B × 100)');

  const OperacaoCalculo(this.simbolo, this.descricao);
  final String simbolo;
  final String descricao;
}

/// Definição de uma coluna na [GradeFuncional].
@immutable
class ColunaGrade<T> {
  const ColunaGrade({
    required this.chave,
    required this.titulo,
    required this.texto,
    this.numero,
    this.formatarNumero,
    this.ordenavel,
    this.celula,
    this.agregacaoPadrao,
    this.largura = 150,
    this.numerica,
    this.visivelInicial = true,
    this.agrupavel = false,
  });

  final String chave;
  final String titulo;
  final String Function(T item) texto;
  final double? Function(T item)? numero;
  final String Function(double valor)? formatarNumero;
  final Comparable<Object>? Function(T item)? ordenavel;
  final Widget Function(BuildContext context, T item)? celula;
  final TipoAgregacao? agregacaoPadrao;
  final double largura;
  final bool? numerica;
  final bool visivelInicial;
  final bool agrupavel;

  bool get ehNumerica => numerica ?? (numero != null);

  TipoAgregacao get agregacaoEfetiva =>
      agregacaoPadrao ?? (ehNumerica ? TipoAgregacao.soma : TipoAgregacao.nenhuma);

  /// Formata o valor desta coluna para exibição em texto ou exportação.
  String textoExportacao(T item) {
    final t = texto(item);
    if (t.isNotEmpty) return t;
    final n = numero?.call(item);
    if (n != null) {
      return formatarNumero?.call(n) ?? MotorGradeFuncional.formatarNumeroPtBr(n);
    }
    return '';
  }

  /// Compara dois itens nesta coluna considerando valores numéricos ou texto normalizado.
  int comparar(T a, T b) {
    final oa = ordenavel?.call(a);
    final ob = ordenavel?.call(b);
    if (oa != null && ob != null) return Comparable.compare(oa, ob);
    final na = numero?.call(a);
    final nb = numero?.call(b);
    if (na != null && nb != null) return na.compareTo(nb);
    if (na != null) return -1;
    if (nb != null) return 1;
    return MotorGradeFuncional.normalizarTexto(texto(a))
        .compareTo(MotorGradeFuncional.normalizarTexto(texto(b)));
  }
}

/// Coluna dinâmica derivada por cálculo básico entre colunas numéricas ou constantes.
@immutable
class ColunaCalculada<T> {
  const ColunaCalculada({
    required this.chave,
    required this.titulo,
    required this.chaveA,
    required this.operacao,
    this.chaveB,
    this.constanteB,
    this.decimais = 2,
    this.agregacao = TipoAgregacao.soma,
  });

  final String chave;
  final String titulo;
  final String chaveA;
  final String? chaveB;
  final double? constanteB;
  final OperacaoCalculo operacao;
  final int decimais;
  final TipoAgregacao agregacao;

  /// Executa a operação matemática sobre [item] usando [mapaColunas].
  double? calcular(T item, Map<String, ColunaGrade<T>> mapaColunas) {
    final a = mapaColunas[chaveA]?.numero?.call(item);
    if (a == null || !a.isFinite) return null;
    final b = chaveB != null ? mapaColunas[chaveB!]?.numero?.call(item) : constanteB;
    if (b == null || !b.isFinite) return null;

    return switch (operacao) {
      OperacaoCalculo.adicao => a + b,
      OperacaoCalculo.subtracao => a - b,
      OperacaoCalculo.multiplicacao => a * b,
      OperacaoCalculo.divisao => b == 0 ? null : a / b,
      OperacaoCalculo.percentual => b == 0 ? null : (a / b) * 100.0,
    };
  }

  /// Formata o resultado calculado em padrão brasileiro.
  String formatar(double? v) {
    if (v == null || !v.isFinite) return '—';
    final d = operacao == OperacaoCalculo.percentual ? 1 : decimais;
    final texto = MotorGradeFuncional.formatarNumeroPtBr(v, decimais: d);
    return operacao == OperacaoCalculo.percentual ? '$texto%' : texto;
  }

  String resumoFormula(Map<String, ColunaGrade<T>> mapaColunas) {
    final nomeA = mapaColunas[chaveA]?.titulo ?? chaveA;
    final nomeB = chaveB != null
        ? (mapaColunas[chaveB!]?.titulo ?? chaveB!)
        : MotorGradeFuncional.formatarNumeroPtBr(constanteB ?? 0, decimais: 2);
    return '$nomeA ${operacao.simbolo} $nomeB';
  }
}

/// Métricas agregadas calculadas para uma coluna numérica.
@immutable
class ResultadoAgregacao {
  const ResultadoAgregacao({
    required this.soma,
    required this.media,
    required this.minimo,
    required this.maximo,
    required this.mediana,
    required this.contagem,
  });

  final double soma;
  final double media;
  final double minimo;
  final double maximo;
  final double mediana;
  final int contagem;

  double? valorPara(TipoAgregacao tipo) => switch (tipo) {
        TipoAgregacao.nenhuma => null,
        TipoAgregacao.soma => soma,
        TipoAgregacao.media => media,
        TipoAgregacao.minimo => minimo,
        TipoAgregacao.maximo => maximo,
        TipoAgregacao.mediana => mediana,
        TipoAgregacao.contagem => contagem.toDouble(),
      };
}

/// Resultado da análise de texto CSV/TSV colado ou importado.
@immutable
class ResultadoImportacaoGrade {
  const ResultadoImportacaoGrade({
    required this.colunas,
    required this.linhas,
    required this.separador,
  });

  final List<String> colunas;
  final List<List<String>> linhas;
  final String separador;
}
