import 'grade_funcional_modelos.dart';

/// Motor puro para filtragem por palavras/operadores, agregações, cálculos e CSV.
abstract final class MotorGradeFuncional {
  static const _comAcento = 'áàâãäéèêëíìîïóòôõöúùûüçñýÿ';
  static const _semAcento = 'aaaaaeeeeiiiiooooouuuucnyy';

  /// Remove acentuação e padroniza em minúsculas para busca por palavras.
  static String normalizarTexto(String entrada) {
    final lower = entrada.trim().toLowerCase();
    if (lower.isEmpty) return '';
    final sb = StringBuffer();
    for (var i = 0; i < lower.length; i++) {
      final ch = lower[i];
      final idx = _comAcento.indexOf(ch);
      sb.write(idx >= 0 ? _semAcento[idx] : ch);
    }
    return sb.toString();
  }

  /// Converte strings numéricas pt-BR (`R$ 1.250,50`, `91,4%`, `42`) em `double`.
  static double? parseNumero(String? entrada) {
    if (entrada == null) return null;
    var s = entrada.trim();
    if (s.isEmpty) return null;
    s = s.replaceAll(RegExp(r'[Rr]\$|\s|%'), '');
    if (s.isEmpty) return null;
    if (s.contains(',') && s.contains('.')) {
      s = s.replaceAll('.', '').replaceAll(',', '.');
    } else if (s.contains(',')) {
      s = s.replaceAll(',', '.');
    }
    final v = double.tryParse(s);
    return (v != null && v.isFinite) ? v : null;
  }

  /// Verifica se a célula atende a todas as palavras ou operadores numéricos.
  static bool correspondeFiltroPalavra(
    String valorCelula,
    double? valorNumerico,
    String consulta,
  ) {
    final q = consulta.trim();
    if (q.isEmpty) return true;
    final textoNorm = normalizarTexto(valorCelula);
    final numeroEfetivo = valorNumerico ?? parseNumero(valorCelula);

    for (final token in q.split(RegExp(r'\s+'))) {
      if (token.isEmpty) continue;
      final faixa = RegExp(r'^(-?\d+(?:[.,]\d+)?)\.\.(-?\d+(?:[.,]\d+)?)$').firstMatch(token);
      if (faixa != null) {
        if (numeroEfetivo == null) return false;
        final min = parseNumero(faixa.group(1));
        final max = parseNumero(faixa.group(2));
        if (min == null || max == null || numeroEfetivo < min || numeroEfetivo > max) {
          return false;
        }
        continue;
      }

      final op = RegExp(r'^(>=|<=|!=|>|<|=)(.+)$').firstMatch(token);
      if (op != null) {
        final alvo = parseNumero(op.group(2));
        if (alvo != null) {
          if (numeroEfetivo == null) return false;
          final ok = switch (op.group(1)!) {
            '>=' => numeroEfetivo >= alvo,
            '<=' => numeroEfetivo <= alvo,
            '>' => numeroEfetivo > alvo,
            '<' => numeroEfetivo < alvo,
            '=' => (numeroEfetivo - alvo).abs() < 0.0001,
            '!=' => (numeroEfetivo - alvo).abs() >= 0.0001,
            _ => false,
          };
          if (!ok) return false;
          continue;
        }
      }

      if (!textoNorm.contains(normalizarTexto(token))) return false;
    }
    return true;
  }

  /// Calcula soma, média, mínimo, máximo, mediana e contagem para [valores].
  static ResultadoAgregacao? calcularAgregacao(Iterable<double?> valores) {
    final validos = <double>[
      for (final v in valores)
        if (v != null && v.isFinite) v,
    ];
    if (validos.isEmpty) return null;
    validos.sort();
    final soma = validos.fold<double>(0.0, (a, b) => a + b);
    final media = soma / validos.length;
    final meio = validos.length ~/ 2;
    final mediana = validos.length.isOdd
        ? validos[meio]
        : (validos[meio - 1] + validos[meio]) / 2.0;

    return ResultadoAgregacao(
      soma: soma,
      media: media,
      minimo: validos.first,
      maximo: validos.last,
      mediana: mediana,
      contagem: validos.length,
    );
  }

  /// Formata número decimal no padrão brasileiro com separador de milhar.
  static String formatarNumeroPtBr(double valor, {int decimais = 2}) {
    if (!valor.isFinite) return '—';
    final inteiro = (valor - valor.roundToDouble()).abs() < 0.0005;
    final casas = inteiro ? 0 : decimais;
    final partes = valor.toStringAsFixed(casas).split('.');
    final sinal = partes[0].startsWith('-') ? '-' : '';
    final digitos = sinal.isEmpty ? partes[0] : partes[0].substring(1);

    final sb = StringBuffer();
    for (var i = 0; i < digitos.length; i++) {
      final posReversa = digitos.length - i;
      sb.write(digitos[i]);
      if (posReversa > 1 && posReversa % 3 == 1) sb.write('.');
    }
    return (partes.length == 2 && casas > 0) ? '$sinal$sb,${partes[1]}' : '$sinal$sb';
  }

  /// Formata uma métrica agregada respeitando contagem e formatador customizado.
  static String formatarAgregacao(
    TipoAgregacao tipo,
    ResultadoAgregacao? res, {
    int totalRegistros = 0,
    String Function(double valor)? formatador,
  }) {
    if (tipo == TipoAgregacao.nenhuma) return '—';
    if (tipo == TipoAgregacao.contagem) {
      return '${res?.contagem ?? totalRegistros} reg.';
    }
    if (res == null) return '—';
    final valor = res.valorPara(tipo);
    if (valor == null) return '—';
    return formatador?.call(valor) ?? formatarNumeroPtBr(valor);
  }

  /// Analisa CSV (`;` ou `,`) ou TSV colado do Excel/Planilhas com suporte a aspas.
  static ResultadoImportacaoGrade analisarCsvOuTexto(String entrada) {
    final texto = entrada.trim();
    if (texto.isEmpty) {
      return const ResultadoImportacaoGrade(colunas: [], linhas: [], separador: ';');
    }

    final linhasBrutas = texto
        .split(RegExp(r'\r?\n'))
        .map((l) => l.trimRight())
        .where((l) => l.trim().isNotEmpty)
        .toList();
    if (linhasBrutas.isEmpty) {
      return const ResultadoImportacaoGrade(colunas: [], linhas: [], separador: ';');
    }

    final sep = _detectarSeparador(linhasBrutas.first);
    final tabela = [for (final l in linhasBrutas) _dividirLinha(l, sep)];
    final colunas = [
      for (var i = 0; i < tabela.first.length; i++)
        tabela.first[i].trim().isEmpty ? 'Coluna ${i + 1}' : tabela.first[i].trim(),
    ];

    final dados = <List<String>>[];
    for (var r = 1; r < tabela.length; r++) {
      final bruto = tabela[r];
      if (bruto.every((c) => c.trim().isEmpty)) continue;
      dados.add([for (var c = 0; c < colunas.length; c++) c < bruto.length ? bruto[c].trim() : '']);
    }

    return ResultadoImportacaoGrade(colunas: colunas, linhas: dados, separador: sep);
  }

  static String _detectarSeparador(String cabecalho) {
    var tabs = 0;
    var pontoVirgula = 0;
    var virgulas = 0;
    var emAspas = false;
    for (var i = 0; i < cabecalho.length; i++) {
      final ch = cabecalho[i];
      if (ch == '"') {
        emAspas = !emAspas;
      } else if (!emAspas) {
        if (ch == '\t') tabs++;
        if (ch == ';') pontoVirgula++;
        if (ch == ',') virgulas++;
      }
    }
    if (tabs >= pontoVirgula && tabs >= virgulas && tabs > 0) return '\t';
    if (pontoVirgula >= virgulas && pontoVirgula > 0) return ';';
    if (virgulas > 0) return ',';
    return ';';
  }

  static List<String> _dividirLinha(String linha, String sep) {
    final resultado = <String>[];
    final atual = StringBuffer();
    var emAspas = false;

    for (var i = 0; i < linha.length; i++) {
      final ch = linha[i];
      if (ch == '"') {
        if (emAspas && i + 1 < linha.length && linha[i + 1] == '"') {
          atual.write('"');
          i++;
        } else {
          emAspas = !emAspas;
        }
      } else if (!emAspas && ch == sep) {
        resultado.add(atual.toString());
        atual.clear();
      } else {
        atual.write(ch);
      }
    }
    resultado.add(atual.toString());
    return resultado;
  }
}
