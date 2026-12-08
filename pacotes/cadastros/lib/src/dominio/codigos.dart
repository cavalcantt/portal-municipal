import 'modelos.dart';

/// Regras de código e descrição do cadastro. Ficam aqui para valerem em
/// todos os módulos do mesmo jeito.
abstract final class RegrasCadastro {
  /// Próximo código do item: número sequencial (1, 2, 3...), único na
  /// organização e nunca reaproveitado. No banco é uma coluna inteira.
  static String proximoCodigo(Iterable<ItemCadastro> existentes) {
    var maior = 0;
    for (final i in existentes) {
      final n = int.tryParse(i.codigo) ?? 0;
      if (n > maior) maior = n;
    }
    return '${maior + 1}';
  }

  /// A busca do item: número = código exato (ou código de barras ou de
  /// referência); texto = descrição, categoria ou marca.
  static bool corresponde(ItemCadastro i, String busca) {
    final q = busca.trim();
    if (q.isEmpty) return true;
    if (RegExp(r'^\d+$').hasMatch(q)) {
      return i.codigo == q || (i.codigoBarras?.contains(q) ?? false) || i.referencia == q;
    }
    final n = normalizar(q);
    return normalizar('${i.descricao} ${i.categoria.nome} ${i.referencia ?? ''}').contains(n);
  }

  /// Descrição padronizada: sem espaços sobrando, primeira letra maiúscula,
  /// medidas sem espaço antes da unidade ("1 L" vira "1L", "500 ml" vira "500ml").
  static String padronizarDescricao(String texto) {
    var s = texto.trim().replaceAll(RegExp(r'\s+'), ' ');
    s = s.replaceAllMapped(RegExp(r'(\d)\s+(ml|l|g|kg|m|cm|mm)\b', caseSensitive: false), (m) => '${m[1]}${m[2]!.toLowerCase() == 'l' ? 'L' : m[2]!.toLowerCase()}');
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }

  /// Texto sem acento e em minúsculas, para comparar.
  static String normalizar(String s) {
    const de = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
    const para = 'aaaaaeeeeiiiiooooouuuucn';
    final b = StringBuffer();
    for (final ch in s.toLowerCase().split('')) {
      final i = de.indexOf(ch);
      b.write(i >= 0 ? para[i] : ch);
    }
    return b.toString();
  }

  static Set<String> _palavras(String s) => {
    for (final p in normalizar(s).split(RegExp(r'[^a-z0-9,]+')))
      if (p.length > 1) p,
  };

  /// Itens com descrição parecida (evita cadastrar o mesmo item duas vezes).
  /// Devolve do mais parecido para o menos, com a semelhança de 0 a 1.
  static List<({ItemCadastro item, double semelhanca})> parecidos(String descricao, Iterable<ItemCadastro> existentes, {double minimo = .5}) {
    final alvo = _palavras(descricao);
    if (alvo.isEmpty) return const [];
    final r = <({ItemCadastro item, double semelhanca})>[];
    for (final i in existentes) {
      final outras = _palavras(i.descricao);
      final comum = alvo.intersection(outras).length;
      final total = alvo.union(outras).length;
      final s = total == 0 ? 0.0 : comum / total;
      if (s >= minimo) r.add((item: i, semelhanca: s));
    }
    r.sort((a, b) => b.semelhanca.compareTo(a.semelhanca));
    return r;
  }

  /// Confere o CNPJ pelos dígitos verificadores.
  static bool cnpjValido(String cnpj) {
    final d = cnpj.replaceAll(RegExp(r'\D'), '');
    if (d.length != 14 || RegExp(r'^(\d)\1+$').hasMatch(d)) return false;
    int digito(String base, List<int> pesos) {
      var soma = 0;
      for (var i = 0; i < pesos.length; i++) {
        soma += int.parse(base[i]) * pesos[i];
      }
      final r = soma % 11;
      return r < 2 ? 0 : 11 - r;
    }

    const p1 = [5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];
    const p2 = [6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2];
    final d1 = digito(d, p1);
    final d2 = digito(d, p2);
    return d1 == int.parse(d[12]) && d2 == int.parse(d[13]);
  }
}
