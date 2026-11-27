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
  static String porcento(double fracao, {int casas = 1}) => '${(fracao * 100).toStringAsFixed(casas).replaceAll('.', ',')}%';

  /// 7.25 → "7,3"
  static String decimal(double n, {int casas = 1}) => n.toStringAsFixed(casas).replaceAll('.', ',');

  static const _meses = ['jan', 'fev', 'mar', 'abr', 'mai', 'jun', 'jul', 'ago', 'set', 'out', 'nov', 'dez'];

  /// 2026-11-26 → "26 nov"
  static String diaMes(DateTime d) => '${d.day} ${_meses[d.month - 1]}';

  /// 2026-11-26 → "26/11/2026"
  static String data(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  /// 1 -> "1 aluno", 2 -> "2 alunos"
  static String plural(int n, String singular, [String? plural]) => '$n ${n == 1 ? singular : (plural ?? '${singular}s')}';

  /// "Bom dia", "Boa tarde" ou "Boa noite" pela hora.
  static String saudacao(DateTime agora) {
    final h = agora.hour;
    if (h >= 5 && h < 12) return 'Bom dia';
    if (h >= 12 && h < 18) return 'Boa tarde';
    return 'Boa noite';
  }

  /// 1234.5 → "R\$ 1.234,50"
  static String moeda(double v, {int casas = 2}) {
    final sinal = v < 0 ? '-' : '';
    if (casas == 0) return '${sinal}R\$ ${inteiro(v.abs().round())}';
    final centavos = (v.abs() * 100).round();
    return '${sinal}R\$ ${inteiro(centavos ~/ 100)},${(centavos % 100).toString().padLeft(2, '0')}';
  }

  /// 65865 → "R\$ 65,9 mil"; 1250000 → "R\$ 1,25 mi"
  static String moedaCurta(double v) {
    final a = v.abs();
    final s = v < 0 ? '-' : '';
    if (a >= 1e6) return '${s}R\$ ${decimal(a / 1e6, casas: 2)} mi';
    if (a >= 1e4) return '${s}R\$ ${decimal(a / 1e3)} mil';
    return '$s${moeda(a, casas: 0)}';
  }

  /// 3.0 → "3"; 1.5 → "1,5"
  static String quantidade(double v) => v == v.roundToDouble() ? inteiro(v) : decimal(v, casas: v * 10 == (v * 10).roundToDouble() ? 1 : 2);

  /// 2026-11-27 14:05 → "27/11 14:05"
  static String dataHora(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')} ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}
