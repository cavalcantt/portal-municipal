import 'pessoas.dart';

/// Tabelas da prévia da folha. A folha oficial (eSocial, guias) sai da
/// contabilidade; esta é a conta gerencial para saber o custo antes.
/// Os valores mudam todo ano: confira a cada portaria nova.
abstract final class TabelasFolha {
  /// Salário mínimo nacional usado na insalubridade. Conferir o valor vigente.
  static const salarioMinimo = 1518.0;

  /// INSS do empregado (progressivo): limite da faixa e alíquota. Tabela 2025.
  static const inss = [(ate: 1518.00, aliquota: .075), (ate: 2793.88, aliquota: .09), (ate: 4190.83, aliquota: .12), (ate: 8157.41, aliquota: .14)];

  /// IRRF mensal: limite, alíquota e parcela a deduzir. Tabela de maio/2025.
  static const irrf = [
    (ate: 2428.80, aliquota: 0.0, deduzir: 0.0),
    (ate: 2826.65, aliquota: .075, deduzir: 182.16),
    (ate: 3751.05, aliquota: .15, deduzir: 394.16),
    (ate: 4664.68, aliquota: .225, deduzir: 675.49),
    (ate: double.infinity, aliquota: .275, deduzir: 908.73),
  ];
  static const deducaoDependente = 189.59;

  /// Redução do IR a partir de 2026 (Lei 15.270/2025): zera até R$ 5.000 e
  /// diminui aos poucos até R$ 7.350. Conferir com a contabilidade.
  static const isencaoAte = 5000.0;
  static const reducaoAte = 7350.0;

  static const fgts = .08;
  static const adicionalNoturno = .20;
  static const horaExtra = .50;

  /// Insalubridade em grau máximo (contato com agentes biológicos, NR-15).
  static const insalubridadeMaxima = .40;
  static const divisorHoras = 220.0;
}

typedef Verba = ({String nome, double valor});

class Holerite {
  Holerite({required this.pessoa, required this.proventos, required this.descontos});
  final Colaborador pessoa;
  final List<Verba> proventos;
  final List<Verba> descontos;

  double get bruto => proventos.fold(0, (s, v) => s + v.valor);
  double get totalDescontos => descontos.fold(0, (s, v) => s + v.valor);
  double get liquido => bruto - totalDescontos;
  double get fgts => bruto * TabelasFolha.fgts;

  /// Provisão mensal de 13º e férias com 1/3.
  double get provisoes => bruto / 12 + bruto / 12 * 4 / 3;

  /// Custo para a empresa sem o INSS patronal (que depende do regime tributário).
  double get custoEmpresa => bruto + fgts + provisoes;
}

double inssEmpregado(double base) {
  var resto = base;
  var anterior = 0.0;
  var total = 0.0;
  for (final f in TabelasFolha.inss) {
    if (resto <= 0) break;
    final faixa = (base < f.ate ? base : f.ate) - anterior;
    if (faixa > 0) total += faixa * f.aliquota;
    anterior = f.ate;
    resto = base - f.ate;
  }
  return double.parse(total.toStringAsFixed(2));
}

double irrf({required double bruto, required double inss, int dependentes = 0}) {
  final base = bruto - inss - dependentes * TabelasFolha.deducaoDependente;
  var imposto = 0.0;
  for (final f in TabelasFolha.irrf) {
    if (base <= f.ate) {
      imposto = base * f.aliquota - f.deduzir;
      break;
    }
  }
  if (imposto < 0) imposto = 0;
  if (bruto <= TabelasFolha.isencaoAte) return 0;
  if (bruto <= TabelasFolha.reducaoAte) {
    final reducao = 978.62 - 0.133145 * bruto;
    imposto = imposto - (reducao > 0 ? reducao : 0);
  }
  return imposto < 0 ? 0 : double.parse(imposto.toStringAsFixed(2));
}

/// Prévia do holerite do mês.
Holerite calcularHolerite(Colaborador p) {
  final hora = p.salario / TabelasFolha.divisorHoras;
  final proventos = <Verba>[
    (nome: 'Salário', valor: p.salario),
    if (p.insalubridade) (nome: 'Insalubridade (grau máximo)', valor: TabelasFolha.salarioMinimo * TabelasFolha.insalubridadeMaxima),
    if (p.horasExtrasMes > 0) (nome: 'Horas extras 50% (${p.horasExtrasMes.toStringAsFixed(0)}h)', valor: hora * (1 + TabelasFolha.horaExtra) * p.horasExtrasMes),
    if (p.horasNoturnasMes > 0) (nome: 'Adicional noturno (${p.horasNoturnasMes.toStringAsFixed(0)}h)', valor: hora * TabelasFolha.adicionalNoturno * p.horasNoturnasMes),
  ];
  final bruto = proventos.fold(0.0, (s, v) => s + v.valor);
  final faltas = p.faltasMes * p.salario / 30;
  final inss = inssEmpregado(bruto - faltas);
  final ir = irrf(bruto: bruto - faltas, inss: inss, dependentes: p.dependentes);
  return Holerite(
    pessoa: p,
    proventos: proventos,
    descontos: [
      if (faltas > 0) (nome: 'Faltas (${p.faltasMes} dia${p.faltasMes > 1 ? 's' : ''})', valor: faltas),
      (nome: 'INSS', valor: inss),
      if (ir > 0) (nome: 'IRRF', valor: ir),
    ],
  );
}
