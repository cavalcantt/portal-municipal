/// Formatação em português do Brasil, sem depender de pacote.
abstract final class Formato {
  /// 1234567 → "1.234.567"
  static String inteiro(num n) {
    final s = n.round().abs().toString();
    final b = StringBuffer(n < 0 ? '-' : '');
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write('.');
      b.write(s[i]);
    }
    return b.toString();
  }

  /// 0.934 → "93,4%"
  static String porcento(double fracao, {int casas = 1}) =>
      '${(fracao * 100).toStringAsFixed(casas).replaceAll('.', ',')}%';

  /// 7.25 → "7,3"
  static String decimal(double n, {int casas = 1}) => n.toStringAsFixed(casas).replaceAll('.', ',');

  static const _meses = ['jan', 'fev', 'mar', 'abr', 'mai', 'jun', 'jul', 'ago', 'set', 'out', 'nov', 'dez'];

  /// 2026-11-26 → "26 nov"
  static String diaMes(DateTime d) => '${d.day} ${_meses[d.month - 1]}';

  /// 2026-11-26 → "26/11/2026"
  static String data(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  /// 1 -> "1 aluno", 2 -> "2 alunos"
  static String plural(int n, String singular, [String? plural]) =>
      '$n ${n == 1 ? singular : (plural ?? '${singular}s')}';

  /// "Bom dia", "Boa tarde" ou "Boa noite" pela hora.
  static String saudacao(DateTime agora) {
    final h = agora.hour;
    if (h >= 5 && h < 12) return 'Bom dia';
    if (h >= 12 && h < 18) return 'Boa tarde';
    return 'Boa noite';
  }
}
