import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/compras.dart';

/// Quanto se pagou por cada item, de quem e quando. Mostra o item que subiu
/// de preço e o fornecedor que já vendeu mais barato.
class HistoricoPrecosTela extends ConsumerStatefulWidget {
  const HistoricoPrecosTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Histórico de preços', texto: 'Cada item com o último preço pago, o menor e o maior, montado dos pedidos de compra.'),
    PassoAjuda(alvo: 'lista', titulo: 'Subiu de preço', texto: 'A etiqueta "Subiu" aparece quando a última compra saiu mais cara que a anterior. Toque no item para ver todas as compras e o melhor preço de cada fornecedor.'),
  ];

  @override
  ConsumerState<HistoricoPrecosTela> createState() => _HistoricoPrecosTelaState();
}

class _HistoricoPrecosTelaState extends ConsumerState<HistoricoPrecosTela> {
  int _rapido = 0;
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final cad = ref.watch(cadastrosProvider);
    final todos = HistoricoPreco.dosPedidos(ref.watch(pedidosProvider));
    final q = _busca.trim().toLowerCase();
    final lista = [
      for (final h in todos)
        if ((_rapido == 0 || (h.variacao ?? 0) > 0) && (q.isEmpty || (cad.item(h.item)?.rotulo ?? h.item).toLowerCase().contains(q))) h,
    ]..sort((a, b) => (b.variacao ?? 0).compareTo(a.variacao ?? 0));

    return TelaPadrao(
      titulo: 'Histórico de preços',
      subtitulo: 'Quanto se pagou por item e por fornecedor',
      passos: HistoricoPrecosTela.passos,
      filhos: [
        BarraFiltros(
          dica: 'Buscar item',
          aoBuscar: (v) => setState(() => _busca = v),
          rapidos: [
            FiltroRapido('Todos', contagem: todos.length),
            FiltroRapido('Subiu de preço', contagem: todos.where((h) => (h.variacao ?? 0) > 0).length),
          ],
          rapidoAtual: _rapido,
          aoMudarRapido: (v) => setState(() => _rapido = v),
        ),
        AlvoAjuda(
          id: 'lista',
          child: ListaCartoes<HistoricoPreco>(
            itens: lista,
            vazio: const EstadoVazio(titulo: 'Sem compras ainda', texto: 'O histórico nasce dos pedidos de compra.'),
            cartao: (h) {
              final item = cad.item(h.item);
              final subiu = (h.variacao ?? 0) > 0;
              return CartaoItem(
                inicio: Icon(item?.categoria.icone ?? Icons.sell_outlined, color: Theme.of(context).colorScheme.primary),
                titulo: item?.rotulo ?? h.item,
                subtitulo:
                    'Último ${Formato.moeda(h.ultimo)} · menor ${Formato.moeda(h.menor)} · maior ${Formato.moeda(h.maior)} · ${Formato.plural(h.compras.length, 'compra')}',
                alerta: subiu ? (texto: 'Subiu ${Formato.porcento(h.variacao!)}', cor: Cores.alerta) : null,
                explicacaoAlerta: subiu ? 'A última compra saiu mais cara que a anterior.' : null,
                etiquetas: [Etiqueta('Último: ${cad.fornecedor(h.compras.first.fornecedor)?.nomeFantasia ?? h.compras.first.fornecedor}', cor: Cores.textoSuave)],
                onTap: () => _detalhe(context, h),
              );
            },
          ),
        ),
      ],
    );
  }

  void _detalhe(BuildContext context, HistoricoPreco h) {
    final cad = ref.read(cadastrosProvider);
    final melhores = h.melhorPorFornecedor.entries.toList()..sort((a, b) => a.value.compareTo(b.value));
    mostrarModal<void>(
      context,
      titulo: cad.item(h.item)?.rotulo ?? h.item,
      subtitulo: 'Todas as compras do item',
      conteudo: (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Secao(
            titulo: 'Melhor preço por fornecedor',
            child: Wrap(
              spacing: Espaco.p,
              runSpacing: Espaco.p,
              children: [
                for (final (i, e) in melhores.indexed)
                  Etiqueta('${cad.fornecedor(e.key)?.nomeFantasia ?? e.key}: ${Formato.moeda(e.value)}', cor: i == 0 ? Cores.sucesso : Cores.textoSuave),
              ],
            ),
          ),
          const SizedBox(height: Espaco.g),
          for (final c in h.compras)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Espaco.xs),
              child: Row(
                children: [
                  SizedBox(width: 90, child: Text(Formato.data(c.data))),
                  Expanded(child: Text('${cad.fornecedor(c.fornecedor)?.nomeFantasia ?? c.fornecedor} · ${c.pedido}')),
                  Text('${Formato.quantidade(c.quantidade)} × ${Formato.moeda(c.preco)}', style: const TextStyle(fontWeight: FontWeight.w600)),
                ],
              ),
            ),
        ],
      ),
      acoes: (ctx) => [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Fechar'))],
    );
  }
}
