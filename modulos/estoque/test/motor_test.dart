import 'package:cadastros/cadastros.dart';
import 'package:estoque/src/dados/demo_estoque.dart';
import 'package:estoque/src/dados/kits_demo.dart';
import 'package:estoque/src/dominio/motor.dart';
import 'package:estoque/src/dominio/movimento.dart';
import 'package:estoque/src/dominio/operacoes.dart';
import 'package:estoque/src/dominio/servicos.dart';
import 'package:flutter_test/flutter_test.dart';

const cad = Cadastros(
  categorias: CatalogoDemo.categorias,
  unidades: CatalogoDemo.unidades,
  itens: CatalogoDemo.itens,
  fornecedores: CatalogoDemo.fornecedores,
  locais: CatalogoDemo.locais,
  setores: CatalogoDemo.setores,
);

void main() {
  final hoje = DateTime(2026, 11, 27, 15);
  var n = 0;
  OperacoesEstoque op(MotorEstoque m) => OperacoesEstoque(m, quem: 'Teste', agora: hoje, novoId: () => 'T${n++}');

  test('saída sai do lote que vence primeiro e nunca deixa o saldo negativo', () {
    final m = MotorEstoque(const [], cad);
    m.registrarTodos(op(m).entrada(item: '7', local: 'ALM', quantidade: 5, custoUnitario: 100, lote: 'NOVO', validade: hoje.add(const Duration(days: 300))));
    m.registrarTodos(op(m).entrada(item: '7', local: 'ALM', quantidade: 3, custoUnitario: 90, lote: 'VELHO', validade: hoje.add(const Duration(days: 20))));
    final saidas = op(m).saida(item: '7', local: 'ALM', quantidade: 4);
    expect(saidas.map((s) => (s.lote, s.quantidade)), [('VELHO', 3.0), ('NOVO', 1.0)]);
    m.registrarTodos(saidas);
    expect(m.saldoItem('7'), 4);
    expect(() => op(m).saida(item: '7', local: 'ALM', quantidade: 5), throwsA(isA<SaldoInsuficiente>()));
  });

  test('custo médio ponderado e lote vencido não sai', () {
    final m = MotorEstoque(const [], cad);
    m.registrarTodos(op(m).entrada(item: '8', local: 'ALM', quantidade: 10, custoUnitario: 50, lote: 'A', validade: hoje.subtract(const Duration(days: 1))));
    m.registrarTodos(op(m).entrada(item: '8', local: 'ALM', quantidade: 10, custoUnitario: 70, lote: 'B', validade: hoje.add(const Duration(days: 90))));
    expect(m.custoMedio('8'), closeTo(60, 1e-9));
    expect(() => op(m).saida(item: '8', local: 'ALM', quantidade: 11), throwsA(isA<SaldoInsuficiente>()));
    expect(m.alertas(hoje: hoje).any((a) => a.tipo == TipoAlerta.vencido && a.lote == 'A'), isTrue);
  });

  test('item com lote e validade não entra sem eles; urna entra uma por número de série', () {
    final m = MotorEstoque(const [], cad);
    expect(() => op(m).entrada(item: '7', local: 'ALM', quantidade: 1, custoUnitario: 1), throwsArgumentError);
    final urnas = op(m).entrada(item: '2', local: 'ALM', quantidade: 3, custoUnitario: 690, lote: 'S1');
    expect(urnas.map((u) => u.lote), ['S1-01', 'S1-02', 'S1-03']);
  });

  test('baixa do kit é tudo ou nada e mostra o item que limita', () {
    final m = MotorEstoque(const [], cad);
    final kit = kitsDemo.firstWhere((k) => k.codigo == 'KIT-INF');
    for (final l in kit.linhas) {
      final i = cad.item(l.item)!;
      m.registrarTodos(
        op(m).entrada(
          item: l.item,
          local: 'ALM',
          quantidade: l.item == '4' ? 1 : 5,
          custoUnitario: i.custoReferencia,
          lote: 'L1',
          validade: i.controle == ControleItem.loteValidade ? hoje.add(const Duration(days: 30)) : null,
        ),
      );
    }
    expect(kit.possiveis(m, local: 'ALM', hoje: hoje), (quantidade: 1, gargalo: '4'));
    final at = Atendimento(codigo: 'AT-1', familia: 'Família Teste', kit: 'KIT-INF', abertura: _data, sala: 'VE1', etapa: EtapaAtendimento.aberto);
    m.registrarTodos(baixarKit(op: op(m), kit: kit, atendimento: at, local: 'ALM'));
    expect(m.saldoItem('4'), 0);
    final antes = m.movimentos.length;
    expect(() => baixarKit(op: op(m), kit: kit, atendimento: at, local: 'ALM'), throwsA(isA<SaldoInsuficiente>()));
    expect(m.movimentos.length, antes);
  });

  test('lote vencido conta na prateleira, não no que pode sair', () {
    final m = MotorEstoque(const [], cad);
    // 10 vencidos ontem e 2 bons: na prateleira há 12, para usar há 2
    m.registrarTodos(op(m).entrada(item: '7', local: 'ALM', quantidade: 10, custoUnitario: 100, lote: 'VENCIDO', validade: hoje.subtract(const Duration(days: 1))));
    m.registrarTodos(op(m).entrada(item: '7', local: 'ALM', quantidade: 2, custoUnitario: 100, lote: 'BOM', validade: hoje.add(const Duration(days: 90))));
    expect(m.saldoItem('7'), 12);
    expect(m.disponivelItem('7', hoje: hoje), 2);
    expect(m.vencidoItem('7', hoje: hoje), 10);
    expect(m.valorVencido(hoje: hoje), closeTo(1000, 1e-6));

    // o alerta de falta e a sugestão de compra olham o que pode sair
    final i = cad.item('7')!;
    expect(i.minimo, greaterThan(2), reason: 'o teste depende de o mínimo ser maior que o saldo bom');
    final alerta = m.alertas(hoje: hoje).firstWhere((a) => a.item == '7' && (a.tipo == TipoAlerta.abaixoMinimo || a.tipo == TipoAlerta.semSaldo));
    expect(alerta.explicacao, contains('venceram'));
    expect(m.sugestaoCompra('7', hoje: hoje), greaterThan(0));
  });

  test('com tudo vencido o item está zerado para quem usa', () {
    final m = MotorEstoque(const [], cad);
    m.registrarTodos(op(m).entrada(item: '7', local: 'ALM', quantidade: 8, custoUnitario: 100, lote: 'VENCIDO', validade: hoje.subtract(const Duration(days: 5))));
    expect(m.saldoItem('7'), 8);
    expect(m.disponivelItem('7', hoje: hoje), 0);
    final alertas = m.alertas(hoje: hoje).where((a) => a.item == '7');
    expect(alertas.any((a) => a.tipo == TipoAlerta.semSaldo), isTrue);
    expect(alertas.firstWhere((a) => a.tipo == TipoAlerta.semSaldo).explicacao, contains('Só resta lote vencido'));
    expect(() => op(m).saida(item: '7', local: 'ALM', quantidade: 1), throwsA(isA<SaldoInsuficiente>()));
  });

  test('ajuste exige justificativa', () {
    final m = MotorEstoque(const [], cad);
    expect(() => op(m).ajuste(item: '19', local: 'ALM', diferenca: 2, justificativa: ''), throwsArgumentError);
  });

  test('a simulação de 60 dias fecha sem saldo negativo e com alertas para a demonstração', () {
    final demo = gerarDemoEstoque(hoje: hoje, cadastros: cad);
    final m = MotorEstoque(demo.movimentos, cad);
    expect(m.saldos.every((s) => s.quantidade >= 0), isTrue);
    expect(demo.atendimentos.length, greaterThan(100));
    expect(demo.atendimentos.where((a) => !a.kitBaixado), isNotEmpty);
    final alertas = m.alertas(hoje: hoje);
    expect(alertas.any((a) => a.tipo == TipoAlerta.abaixoMinimo), isTrue);
    expect(alertas.any((a) => a.tipo == TipoAlerta.vencendo), isTrue);
    expect(m.valorTotal, greaterThan(10000));
    expect(demo.movimentos.any((x) => x.tipo == TipoMovimento.transferencia), isTrue);
    // ignore: avoid_print
    print('movimentos ${demo.movimentos.length}, atendimentos ${demo.atendimentos.length}, valor ${m.valorTotal.round()}, alertas ${alertas.map((a) => '${a.tipo.name}:${a.item}').join(' ')}');
  });

  test('códigos e descrições do cadastro', () {
    expect(RegrasCadastro.proximoCodigo(CatalogoDemo.itens), '43');
    expect(RegrasCadastro.padronizarDescricao('  fluido   arterial 1 l '), 'Fluido arterial 1L');
    expect(RegrasCadastro.parecidos('urna popular de pinus 1,80m', CatalogoDemo.itens).first.item.codigo, '2');
    expect(CatalogoDemo.fornecedores.every((f) => RegrasCadastro.cnpjValido(f.cnpj)), isTrue);
    expect(RegrasCadastro.cnpjValido('11.111.111/1111-11'), isFalse);
  });
}

final _data = DateTime(2026, 11, 27);
