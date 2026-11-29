import 'package:cadastros/cadastros.dart';
import 'package:estoque/src/dominio/assistente.dart';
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
  test('entende o assunto da pergunta escrita do jeito da pessoa', () {
    expect(interpretarPergunta('o que está faltando?', cad).assunto, AssuntoPergunta.falta);
    expect(interpretarPergunta('preciso repor alguma coisa', cad).assunto, AssuntoPergunta.falta);
    expect(interpretarPergunta('quanto tenho em estoque hoje?', cad).assunto, AssuntoPergunta.valor);
    expect(interpretarPergunta('o que vence esse mês', cad).assunto, AssuntoPergunta.validade);
    expect(interpretarPergunta('tem algo parado?', cad).assunto, AssuntoPergunta.parado);
  });

  test('acha o material citado pelo nome, com ou sem acento', () {
    final item = cad.itens.firstWhere((i) => i.descricao.split(' ').any((p) => p.length > 5));
    final palavra = item.descricao.split(' ').firstWhere((p) => p.length > 5);
    final lida = interpretarPergunta('quanto tem de $palavra?', cad);
    expect(lida.assunto, AssuntoPergunta.item);
    expect(lida.item, isNotNull);
  });

  test('pergunta que não dá para entender cai no resumo, sem inventar', () {
    final lida = interpretarPergunta('qual a cor do cavalo branco de napoleão', cad);
    expect(lida.assunto, AssuntoPergunta.resumo);
    expect(lida.entendeu, isFalse);
  });

  test('pergunta vazia não quebra', () {
    expect(interpretarPergunta('   ', cad).assunto, AssuntoPergunta.resumo);
  });
}
