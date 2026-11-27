import 'package:flutter_test/flutter_test.dart';
import 'package:rh/src/dados/demo_rh.dart';
import 'package:rh/src/dominio/folha.dart';
import 'package:rh/src/dominio/pessoas.dart';

void main() {
  final hoje = DateTime(2026, 11, 27);

  test('INSS progressivo pela tabela', () {
    expect(inssEmpregado(1518), closeTo(113.85, .01));
    expect(inssEmpregado(3000), closeTo(113.85 + (2793.88 - 1518) * .09 + (3000 - 2793.88) * .12, .02));
    expect(inssEmpregado(20000), closeTo(inssEmpregado(8157.41), .01));
  });

  test('IR zera até R\$ 5.000 e cobra acima de R\$ 7.350', () {
    expect(irrf(bruto: 4900, inss: inssEmpregado(4900)), 0);
    expect(irrf(bruto: 9000, inss: inssEmpregado(9000)), greaterThan(0));
  });

  test('holerite soma insalubridade, noturno e extras', () {
    final p = Colaborador(matricula: 'x', nome: 'Teste', funcao: 'Agente', setor: 'OPE', admissao: DateTime(2020), salario: 2200, jornada: Jornada.plantao12x36, insalubridade: true, horasNoturnasMes: 100, horasExtrasMes: 10);
    final h = calcularHolerite(p);
    expect(h.bruto, closeTo(2200 + 1518 * .4 + 2200 / 220 * 1.5 * 10 + 2200 / 220 * .2 * 100, .01));
    expect(h.liquido, lessThan(h.bruto));
    expect(h.custoEmpresa, greaterThan(h.bruto));
  });

  test('a escala de demonstração tem buraco de motorista nas noites da equipe D', () {
    final equipe = equipeDemo(hoje);
    final buracos = buracosNaEscala(escalaDemo(hoje), equipe);
    expect(buracos, isNotEmpty);
    expect(buracos.every((b) => b.turno == Turno.noite && b.falta == FuncaoPlantao.motorista), isTrue);
  });

  test('vencimentos mostram ASO vencido, CNH e vacina', () {
    final v = vencimentos(equipeDemo(hoje), hoje);
    expect(v.first.dias, lessThan(0));
    expect(v.any((x) => x.tipo == TipoVencimento.cnh), isTrue);
    expect(v.any((x) => x.tipo == TipoVencimento.vacina), isTrue);
  });
}
