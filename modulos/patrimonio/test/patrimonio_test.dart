import 'package:cadastros/cadastros.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patrimonio/patrimonio.dart';

const _lugar = (empresa: 'E01', filial: 'Araçatuba (central)', sala: 'Sala de velório 1', responsavel: 'Marta Ribeiro');

void main() {
  group('RegrasPatrimonio', () {
    test('acha o número no link do QR, no texto e no número solto', () {
      expect(RegrasPatrimonio.numeroDoTexto('https://x.web.app/patrimonio/bem?n=PAT-000012'), 'PAT-000012');
      expect(RegrasPatrimonio.numeroDoTexto('pat 12'), 'PAT-000012');
      expect(RegrasPatrimonio.numeroDoTexto('12'), 'PAT-000012');
      expect(RegrasPatrimonio.numeroDoTexto('abc'), isNull);
      expect(RegrasPatrimonio.numeroDoTexto('0'), isNull);
    });

    test('depreciação em linha reta pela vida útil', () {
      final b = Bem(numero: 'PAT-000001', descricao: 'Notebook', categoria: CategoriaBem.informatica, lugar: _lugar, valor: 6000, aquisicao: DateTime(2025, 1, 10));
      expect(b.valorAtual(DateTime(2025, 1, 20)), 6000);
      expect(b.valorAtual(DateTime(2026, 7, 10)), closeTo(4200, .01)); // 18 de 60 meses: perde 30%
      expect(b.valorAtual(DateTime(2031, 1, 10)), 0);
    });
  });

  group('BensNotifier', () {
    late ProviderContainer c;
    setUp(() => c = ProviderContainer());
    tearDown(() => c.dispose());

    test('cadastra com o próximo número e sem plaqueta', () {
      final antes = c.read(bensProvider).length;
      final b = c.read(bensProvider.notifier).cadastrar(descricao: 'Mesa de reunião', categoria: CategoriaBem.mobiliario, lugar: _lugar, valor: 1200, aquisicao: DateTime(2026, 12, 1));
      expect(b.numero, RegrasPatrimonio.numero(antes + 1));
      expect(b.situacao, SituacaoBem.semPlaqueta);
      c.read(bensProvider.notifier).colarPlaqueta(b.numero);
      expect(c.read(bensProvider.notifier).bem(b.numero)!.situacao, SituacaoBem.emUso);
    });

    test('transferência exige destino diferente e fica no histórico', () {
      final n = c.read(bensProvider.notifier);
      final b = n.cadastrar(descricao: 'Mesa', categoria: CategoriaBem.mobiliario, lugar: _lugar, valor: 100, aquisicao: DateTime(2026));
      expect(() => n.transferir(b.numero, _lugar), throwsStateError);
      n.transferir(b.numero, (empresa: 'E06', filial: 'Filial 1', sala: 'Recepção', responsavel: 'Gerente'));
      final depois = n.bem(b.numero)!;
      expect(depois.lugar.filial, 'Filial 1');
      expect(depois.historico.last.tipo, TipoMovimentoBem.transferencia);
    });

    test('manutenção: ida, volta com custo; baixado não volta a ser transferido', () {
      final n = c.read(bensProvider.notifier);
      final b = n.cadastrar(descricao: 'Ar-condicionado', categoria: CategoriaBem.climatizacao, lugar: _lugar, valor: 2000, aquisicao: DateTime(2026));
      n.enviarManutencao(b.numero, motivo: 'Não gela');
      expect(() => n.transferir(b.numero, (empresa: 'E06', filial: 'Filial 1', sala: 'X', responsavel: 'Y')), throwsStateError);
      n.voltarManutencao(b.numero, servico: 'Troca do capacitor', custo: 180);
      expect(n.bem(b.numero)!.historico.last.custo, 180);
      n.baixar(b.numero, motivo: MotivoBaixa.quebra);
      expect(n.bem(b.numero)!.ativo, isFalse);
      expect(() => n.baixar(b.numero, motivo: MotivoBaixa.quebra), throwsStateError);
    });

    test('bem durável recebido pelo Compras vira uma pendência por unidade, uma vez só', () {
      c.read(integracaoProvider.notifier).publicar(
        RecebimentoCompra(
          quando: DateTime(2026, 12, 10),
          quem: 'Patrícia',
          pedido: 'PC-0500',
          fornecedor: 'F010',
          localDestino: 'ALM',
          notaFiscal: 'NF 123',
          vencimento: DateTime(2027),
          itens: const [ItemEvento(codigo: '42', quantidade: 2, custoUnitario: 690), ItemEvento(codigo: '40', quantidade: 4, custoUnitario: 420)],
        ),
      );
      final pend = c.read(bensACadastrarProvider);
      expect(pend.map((p) => p.chave), ['PC-0500#42#1', 'PC-0500#42#2']);
      final p = pend.first;
      c.read(bensProvider.notifier).cadastrar(descricao: p.descricao, categoria: CategoriaBem.mobiliario, lugar: _lugar, valor: p.valor, aquisicao: p.chegouEm, pedido: p.pedido, origemCompra: p.chave);
      expect(c.read(bensACadastrarProvider).length, 1);
      expect(
        () => c.read(bensProvider.notifier).cadastrar(descricao: p.descricao, categoria: CategoriaBem.mobiliario, lugar: _lugar, valor: p.valor, aquisicao: p.chegouEm, origemCompra: p.chave),
        throwsStateError,
      );
    });
  });
}
