import 'dart:convert';

import 'package:cadastros/cadastros.dart';
import 'package:estoque/src/dados/consulta_produto.dart';
import 'package:estoque/src/dados/providers.dart';
import 'package:estoque/src/dominio/leitura.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nucleo/nucleo.dart';

const cad = Cadastros(
  categorias: CatalogoDemo.categorias,
  unidades: CatalogoDemo.unidades,
  itens: CatalogoDemo.itens,
  fornecedores: CatalogoDemo.fornecedores,
  locais: CatalogoDemo.locais,
  setores: CatalogoDemo.setores,
);

void main() {
  test('QR do item, QR da prateleira, EAN novo e código estranho', () {
    expect(Leitura.interpretar(Leitura.qrItem('2'), cad), isA<ItemEncontrado>());
    final e = Leitura.interpretar(Leitura.qrEndereco('ALM', 'A-1'), cad) as EnderecoEncontrado;
    expect((e.local, e.endereco), ('ALM', 'A-1'));
    expect(Leitura.interpretar('7891000100103', cad), isA<ProdutoNovo>());
    expect(Leitura.interpretar('7891000100104', cad), isA<CodigoDesconhecido>()); // dígito errado
    expect(Leitura.interpretar('qualquer coisa', cad), isA<CodigoDesconhecido>());
  });

  test('digitado à mão: o código da placa e o número do item', () {
    final p = Leitura.interpretar('est-0002', cad) as PlacaLida;
    expect(p.codigo, 'EST-0002');
    expect((Leitura.interpretar('29', cad) as ItemEncontrado).item.codigo, '29');
    expect(Leitura.interpretar('99999', cad), isA<CodigoDesconhecido>());
  });

  test('dígito verificador do EAN', () {
    expect(Leitura.gtinValido('7891000100103'), isTrue);
    expect(Leitura.gtinValido('96385074'), isTrue);
    expect(Leitura.gtinValido('1234'), isFalse);
  });

  test('sugere categoria e unidade pelo texto do produto', () {
    expect(Leitura.sugerirCategoria('Bolacha maisena', CatalogoDemo.categorias), 'ALI');
    expect(Leitura.sugerirCategoria('Pneu aro 15', CatalogoDemo.categorias), 'FRO');
    expect(Leitura.sugerirUnidade('200 g', CatalogoDemo.unidades), 'pct');
    expect(Leitura.sugerirUnidade('1 L', CatalogoDemo.unidades), 'un');
    const p = ProdutoLido(descricao: 'Bolacha maisena', marca: 'Marca X', conteudo: '200 g', fonte: 'teste');
    expect(p.descricaoCompleta, 'Bolacha maisena Marca X 200g');
  });

  test('código de barras novo é buscado na base de produtos', () async {
    final cliente = MockClient((req) async {
      expect(req.url.host, 'world.openfoodfacts.org');
      return http.Response(
        jsonEncode({
          'status': 1,
          'product': {
            'product_name_pt': 'Biscoito maisena',
            'brands': 'Marca Y, Outra',
            'quantity': '200 g',
            'categories_tags': ['en:biscuits'],
          },
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    });
    final p = await ConsultaProduto(cliente: cliente).porCodigoDeBarras('7891000100103', cad);
    expect(p!.descricaoCompleta, 'Biscoito maisena Marca Y 200g');
    expect(p.categoria, 'ALI');
    expect(p.unidade, 'pct');
    final nada = await ConsultaProduto(cliente: MockClient((_) async => http.Response('{"status":0}', 200))).porCodigoDeBarras('7891000100103', cad);
    expect(nada, isNull);
  });

  test('saída que passa do mínimo avisa o time de compras', () {
    final c = ProviderContainer(overrides: [hojeProvider.overrideWithValue(DateTime(2026, 11, 27, 15))]);
    addTearDown(c.dispose);
    final i = c.read(cadastrosProvider).item('29')!; // máscara PFF2
    final motor = c.read(motorProvider);
    final total = motor.saldoItem('29');
    final noPreparo = motor.saldoItem('29', local: 'PRE');
    final tirar = total - i.minimo + 1;
    expect(total, greaterThanOrEqualTo(i.minimo), reason: 'o item precisa começar acima do mínimo');
    expect(tirar, lessThanOrEqualTo(noPreparo));
    c.read(acoesEstoqueProvider).saida(item: '29', local: 'PRE', quantidade: tirar, setor: 'PRP');
    final avisos = c.read(notificacoesProvider);
    expect(avisos.where((n) => n.paraModulo == 'compras'), isNotEmpty);
  });
}
