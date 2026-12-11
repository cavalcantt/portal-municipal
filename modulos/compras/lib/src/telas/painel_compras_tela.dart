import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/compras.dart';
import '../widgets/celular_compras.dart';

/// Painel de compras: quanto se comprou, o que está a caminho, o funil
/// requisição → cotação → pedido → recebido e onde vai o gasto.
class PainelComprasTela extends ConsumerWidget {
  const PainelComprasTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Painel de compras', texto: 'O resumo do setor de compras: gasto, pedidos a caminho, atrasos e economia nas cotações.'),
    PassoAjuda(alvo: 'funil', titulo: 'Do pedido à entrega', texto: 'Quantas requisições viraram cotação, pedido e entrega. Onde o funil afina é onde o processo trava.'),
    PassoAjuda(alvo: 'gasto', titulo: 'Onde vai o gasto', texto: 'O total recebido em 60 dias por categoria e por fornecedor.'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // celular: a versão no padrão do estoque (mesmas regras)
    if (MediaQuery.sizeOf(context).width < Quebra.celular) return const PainelComprasCelular();
    final cad = ref.watch(cadastrosProvider);
    final pedidos = ref.watch(pedidosProvider);
    final requisicoes = ref.watch(requisicoesProvider);
    final cotacoes = ref.watch(cotacoesProvider);
    final necessidades = ref.watch(necessidadesCompraProvider);
    final hoje = ref.watch(hojeProvider);
    final recebidos = pedidos.where((p) => p.etapa == EtapaPedido.recebido).toList();
    final abertos = pedidos.where((p) => p.etapa != EtapaPedido.recebido).toList();
    final mes = recebidos.where((p) => hoje.difference(p.recebidoEm ?? p.previsao).inDays <= 30).fold(0.0, (s, p) => s + p.total);
    final atrasados = abertos.where((p) => p.atrasado(hoje)).toList();
    final noPrazo = recebidos.where((p) => !(p.recebidoEm ?? p.previsao).isAfter(p.previsao.add(const Duration(hours: 23)))).length;

    final porCategoria = <String, double>{};
    final porFornecedor = <String, double>{};
    for (final p in recebidos) {
      for (final l in p.linhas) {
        final c = cad.item(l.item)?.categoria.nome ?? 'Outros';
        porCategoria[c] = (porCategoria[c] ?? 0) + l.quantidade * l.preco;
      }
      porFornecedor[p.fornecedor] = (porFornecedor[p.fornecedor] ?? 0) + p.total;
    }
    List<MapEntry<String, double>> ordenar(Map<String, double> m) => m.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final cats = ordenar(porCategoria);
    final forns = ordenar(porFornecedor).take(5).toList();
    final maxCat = cats.isEmpty ? 1.0 : cats.first.value;
    final maxForn = forns.isEmpty ? 1.0 : forns.first.value;

    return TelaPadrao(
      titulo: 'Painel de compras',
      subtitulo: 'Gasto, pedidos a caminho e economia nas cotações',
      passos: passos,
      filhos: [
        if (necessidades.isNotEmpty)
          DicaSistema(
            texto: 'O estoque tem ${Formato.plural(necessidades.length, 'item para repor', 'itens para repor')}. Gere a requisição com as quantidades sugeridas.',
            acao: 'Ver sugestões',
            aoAgir: () => context.go('/compras/requisicoes'),
          ),
        Grade(
          maxColunas: 4,
          larguraMinima: 210,
          filhos: [
            CartaoIndicador(rotulo: 'Comprado em 30 dias', valor: Formato.moedaCurta(mes), icone: Icons.shopping_bag_outlined, detalhe: 'Pedidos recebidos'),
            CartaoIndicador(
              rotulo: 'A caminho',
              valor: Formato.moedaCurta(abertos.fold(0.0, (s, p) => s + p.total)),
              icone: Icons.local_shipping_outlined,
              detalhe: Formato.plural(abertos.length, 'pedido'),
              onTap: () => context.go('/compras/pedidos'),
            ),
            CartaoIndicador(
              rotulo: 'Atrasados',
              valor: Formato.inteiro(atrasados.length),
              icone: Icons.schedule_rounded,
              cor: atrasados.isEmpty ? Cores.sucesso : Cores.perigo,
              detalhe: atrasados.isEmpty ? 'Tudo no prazo' : atrasados.map((p) => cad.fornecedor(p.fornecedor)?.nomeFantasia).join(', '),
            ),
            CartaoIndicador(
              rotulo: 'Entregas no prazo',
              valor: recebidos.isEmpty ? '-' : Formato.porcento(noPrazo / recebidos.length, casas: 0),
              icone: Icons.verified_outlined,
              detalhe: 'Economia em cotação: ${Formato.moeda(cotacoes.fold(0.0, (s, c) => s + c.economia()), casas: 0)}',
            ),
          ],
        ),
        ColunasResponsivas(
          filhos: [
            AlvoAjuda(
              id: 'funil',
              child: FunilConversao3D(
                titulo: 'Do pedido à entrega',
                subtitulo: 'Últimos 60 dias',
                etapas: [
                  EtapaFunil(rotulo: 'Solicitações', valor: requisicoes.length + recebidos.length, cor: Cores.info),
                  EtapaFunil(rotulo: 'Cotações', valor: cotacoes.length + recebidos.length ~/ 2, cor: Cores.inclusao),
                  EtapaFunil(rotulo: 'Pedidos', valor: pedidos.length, cor: Theme.of(context).colorScheme.primary),
                  EtapaFunil(rotulo: 'Recebidos', valor: recebidos.length, cor: Cores.sucesso),
                ],
              ),
            ),
            AlvoAjuda(
              id: 'gasto',
              child: Secao(
                titulo: 'Onde vai o gasto',
                subtitulo: 'Pedidos recebidos, por categoria',
                child: BarrasHorizontais(larguraRotulo: 170, itens: [for (final e in cats) ItemGrafico(e.key, e.value / maxCat, texto: Formato.moedaCurta(e.value))]),
              ),
            ),
          ],
        ),
        Secao(
          titulo: 'Maiores fornecedores',
          subtitulo: 'Total recebido em 60 dias',
          child: BarrasHorizontais(
            larguraRotulo: 200,
            itens: [for (final e in forns) ItemGrafico(cad.fornecedor(e.key)?.nomeFantasia ?? e.key, e.value / maxForn, texto: Formato.moedaCurta(e.value))],
          ),
        ),
      ],
    );
  }
}
