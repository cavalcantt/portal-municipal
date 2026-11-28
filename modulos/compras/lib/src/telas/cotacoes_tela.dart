import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/compras.dart';
import '../widgets/cotacao_acoes.dart';

/// Cotações: pede preço aos fornecedores pelo WhatsApp, lança as respostas e
/// compara no mapa. O menor preço de cada item fica marcado.
class CotacoesTela extends ConsumerStatefulWidget {
  const CotacoesTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Cotações', texto: 'Peça preço aos fornecedores, lance o que cada um respondeu e veja quem tem o menor preço de cada item.'),
    PassoAjuda(
      alvo: 'nova',
      titulo: 'Nova cotação',
      texto: 'Os itens que o estoque marcou como abaixo do mínimo já vêm escolhidos, com a quantidade sugerida. Os fornecedores que vendem essas categorias também.',
    ),
    PassoAjuda(
      alvo: 'lista',
      titulo: 'WhatsApp',
      texto: '"WhatsApp" abre a conversa com o fornecedor e a mensagem pronta com a lista dos itens. Você confere e envia. Quando ele responder, use "Lançar resposta".',
    ),
    PassoAjuda(alvo: 'lista', titulo: 'Fechar', texto: 'O mapa marca o menor preço de cada item. "Fechar" escolhe os vencedores e deixa mandar o pedido para cada um pelo WhatsApp.'),
  ];

  @override
  ConsumerState<CotacoesTela> createState() => _CotacoesTelaState();
}

class _CotacoesTelaState extends ConsumerState<CotacoesTela> {
  int _filtro = 0;
  bool _abriuPeloLink = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // "Cotar" no estoque manda os itens pelo endereço: /compras?itens=19,21
    if (_abriuPeloLink) return;
    _abriuPeloLink = true;
    final itens = GoRouterState.of(context).uri.queryParameters['itens'];
    if (itens != null && itens.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) abrirNovaCotacao(context, ref, itensIniciais: itens.split(','));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cotacoes = ref.watch(cotacoesProvider);
    final cad = ref.watch(cadastrosProvider);
    final abertas = cotacoes.where((c) => !c.fechada).toList();
    final lista = [
      for (final c in cotacoes)
        if (_filtro == 0 ? !c.fechada : c.fechada) c,
    ];
    final aguardando = abertas.fold(0, (s, c) => s + c.propostas.where((p) => !p.respondida).length);
    final economia = cotacoes.fold(0.0, (s, c) => s + c.economia());

    return TelaPadrao(
      titulo: 'Cotações',
      subtitulo: 'Preço com os fornecedores pelo WhatsApp e mapa comparativo',
      passos: CotacoesTela.passos,
      filhos: [
        Grade(
          maxColunas: 3,
          larguraMinima: 220,
          filhos: [
            CartaoIndicador(rotulo: 'Abertas', valor: Formato.inteiro(abertas.length), icone: Icons.request_quote_outlined),
            CartaoIndicador(
              rotulo: 'Esperando resposta',
              valor: Formato.inteiro(aguardando),
              icone: Icons.hourglass_top_rounded,
              cor: aguardando > 0 ? Cores.alerta : Cores.sucesso,
              detalhe: 'Fornecedores que ainda não mandaram preço',
            ),
            CartaoIndicador(rotulo: 'Economia nas cotações', valor: Formato.moeda(economia, casas: 0), icone: Icons.savings_outlined, cor: Cores.sucesso, detalhe: 'Menor preço contra a média'),
          ],
        ),
        AlvoAjuda(
          id: 'nova',
          child: BarraAcoesLista(
            acoes: [FilledButton.icon(onPressed: () => abrirNovaCotacao(context, ref), icon: const Icon(Icons.add_rounded, size: 18), label: const Text('Nova cotação'))],
          ),
        ),
        BarraFiltros(
          dica: 'Buscar cotação',
          aoBuscar: (_) {},
          rapidos: [
            FiltroRapido('Abertas', contagem: abertas.length),
            FiltroRapido('Fechadas', contagem: cotacoes.length - abertas.length),
          ],
          rapidoAtual: _filtro,
          aoMudarRapido: (v) => setState(() => _filtro = v),
        ),
        AlvoAjuda(
          id: 'lista',
          child: lista.isEmpty
              ? const EstadoVazio(titulo: 'Nenhuma cotação aqui', texto: 'Crie uma em "Nova cotação".', icone: Icons.request_quote_outlined)
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final c in lista) ...[_CotacaoCartao(cotacao: c, cad: cad), const SizedBox(height: Espaco.m + 2)],
                  ],
                ),
        ),
      ],
    );
  }
}

class _CotacaoCartao extends ConsumerWidget {
  const _CotacaoCartao({required this.cotacao, required this.cad});
  final Cotacao cotacao;
  final Cadastros cad;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = cotacao;
    final t = Theme.of(context).textTheme;
    final venc = c.vencedores();
    final vencedores = {for (final v in venc.values) v};
    final celular = MediaQuery.sizeOf(context).width < Quebra.celular;
    return Secao(
      titulo: '${c.codigo} · ${Formato.plural(c.itens.length, 'item', 'itens')}',
      subtitulo: '${Formato.data(c.data)}${c.prazoResposta == null ? '' : ' · responder até ${Formato.data(c.prazoResposta!)}'} · ${c.respondidas} de ${c.propostas.length} responderam',
      acao: c.fechada
          ? const Etiqueta('Fechada', cor: Cores.sucesso)
          : FilledButton.tonal(
              onPressed: c.respondidas == 0
                  ? null
                  : () {
                      ref.read(cotacoesProvider.notifier).fechar(c.codigo);
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cotação fechada. Mande o pedido para cada vencedor pelo WhatsApp.')));
                    },
              child: const Text('Fechar'),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text([for (final i in c.itens) '${Formato.quantidade(i.quantidade)} ${cad.item(i.item)?.unidade ?? ''} ${cad.item(i.item)?.descricao ?? i.item}'].join(' · '), style: t.bodySmall),
          const SizedBox(height: Espaco.m),
          for (final p in c.propostas) ...[
            const Divider(height: 1),
            if (celular) _PropostaCelular(cotacao: c, proposta: p, cad: cad, vencedor: vencedores.contains(p.fornecedor)) else Padding(
              padding: const EdgeInsets.symmetric(vertical: Espaco.p),
              child: Wrap(
                spacing: Espaco.m,
                runSpacing: Espaco.p,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(cad.fornecedor(p.fornecedor)?.nomeFantasia ?? p.fornecedor, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                      Text(
                        p.respondida
                            ? 'Respondeu: ${Formato.moeda(p.total(c.itens.where((i) => p.precos.containsKey(i.item)).toList()))} · ${p.prazoDias} dias${p.frete > 0 ? ' · frete ${Formato.moeda(p.frete)}' : ''}'
                            : p.enviadaEm == null
                            ? 'Ainda não enviada'
                            : 'Enviada ${Formato.dataHora(p.enviadaEm!)} · esperando resposta',
                        style: t.bodySmall,
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: Espaco.p,
                    runSpacing: Espaco.p,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (c.fechada && vencedores.contains(p.fornecedor))
                        FilledButton.icon(
                          onPressed: () => abrirWhatsApp(context, ref, cotacao: c, fornecedor: p.fornecedor, pedido: true),
                          icon: const Icon(Icons.send_rounded, size: 18),
                          label: const Text('Mandar pedido'),
                        )
                      else if (!c.fechada) ...[
                        Etiqueta(
                          p.respondida ? 'Respondeu' : (p.enviadaEm == null ? 'Não enviada' : 'Enviada'),
                          cor: p.respondida ? Cores.sucesso : (p.enviadaEm == null ? Cores.textoSuave : Cores.info),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => abrirWhatsApp(context, ref, cotacao: c, fornecedor: p.fornecedor),
                          icon: const Icon(Icons.chat_outlined, size: 18),
                          label: Text(p.enviadaEm == null ? 'WhatsApp' : 'Reenviar'),
                        ),
                        TextButton(
                          onPressed: () => abrirResposta(context, ref, cotacao: c, fornecedor: p.fornecedor),
                          child: Text(p.respondida ? 'Editar resposta' : 'Lançar resposta'),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
          if (c.respondidas > 0) ...[const SizedBox(height: Espaco.m), _Mapa(cotacao: c, cad: cad)],
        ],
      ),
    );
  }
}

/// Fornecedor da cotação no celular: o nome com a situação no canto, o que
/// respondeu embaixo e as ações numa linha alinhada à direita.
class _PropostaCelular extends ConsumerWidget {
  const _PropostaCelular({required this.cotacao, required this.proposta, required this.cad, required this.vencedor});
  final Cotacao cotacao;
  final Proposta proposta;
  final Cadastros cad;
  final bool vencedor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = cotacao, p = proposta;
    final t = Theme.of(context).textTheme;
    final situacao = p.respondida ? ('Respondeu', Cores.sucesso) : (p.enviadaEm == null ? ('Não enviada', Cores.textoSuave) : ('Enviada', Cores.info));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Espaco.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(cad.fornecedor(p.fornecedor)?.nomeFantasia ?? p.fornecedor, style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w700))),
              const SizedBox(width: Espaco.p),
              if (c.fechada && vencedor) const Etiqueta('Vencedor', cor: Cores.sucesso) else if (!c.fechada) Etiqueta(situacao.$1, cor: situacao.$2),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            p.respondida
                ? '${Formato.moeda(p.total(c.itens.where((i) => p.precos.containsKey(i.item)).toList()))} · ${p.prazoDias} dias${p.frete > 0 ? ' · frete ${Formato.moeda(p.frete)}' : ''}'
                : p.enviadaEm == null
                ? 'Ainda não enviada'
                : 'Enviada ${Formato.dataHora(p.enviadaEm!)} · esperando resposta',
            style: t.bodySmall,
          ),
          if (!c.fechada || vencedor) ...[
            const SizedBox(height: Espaco.p),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: Espaco.p,
              runSpacing: Espaco.p,
              children: [
                if (c.fechada)
                  FilledButton.icon(
                    onPressed: () => abrirWhatsApp(context, ref, cotacao: c, fornecedor: p.fornecedor, pedido: true),
                    icon: const Icon(Icons.send_rounded, size: 18),
                    label: const Text('Mandar pedido'),
                  )
                else ...[
                  TextButton(
                    onPressed: () => abrirResposta(context, ref, cotacao: c, fornecedor: p.fornecedor),
                    child: Text(p.respondida ? 'Editar resposta' : 'Lançar resposta'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => abrirWhatsApp(context, ref, cotacao: c, fornecedor: p.fornecedor),
                    icon: const Icon(Icons.chat_outlined, size: 18),
                    label: Text(p.enviadaEm == null ? 'WhatsApp' : 'Reenviar'),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Mapa comparativo: cada coluna um fornecedor, o menor preço marcado.
class _Mapa extends StatelessWidget {
  const _Mapa({required this.cotacao, required this.cad});
  final Cotacao cotacao;
  final Cadastros cad;

  @override
  Widget build(BuildContext context) {
    final c = cotacao;
    final t = Theme.of(context).textTheme;
    final venc = c.vencedores();
    final props = c.propostas.where((p) => p.respondida).toList();
    final poucas = !c.temTresPropostas && c.totalVencedor() > RegrasCompra.exigeTresCotacoes;
    return Container(
      padding: const EdgeInsets.all(Espaco.m),
      decoration: BoxDecoration(color: Cores.fundo, borderRadius: BorderRadius.circular(Raio.m)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Mapa comparativo', style: t.titleSmall),
          if (poucas && !c.fechada) Text('Menos de 3 respostas: acima de R\$ 1.500 o ideal são 3 cotações.', style: t.bodySmall?.copyWith(color: Cores.alerta)),
          const SizedBox(height: Espaco.p),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: 300.0 + props.length * 160,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      SizedBox(
                        width: 300,
                        child: Text('Item', style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
                      ),
                      for (final p in props)
                        SizedBox(
                          width: 160,
                          child: Text(
                            cad.fornecedor(p.fornecedor)?.nomeFantasia ?? p.fornecedor,
                            textAlign: TextAlign.right,
                            style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                    ],
                  ),
                  const Divider(),
                  for (final i in c.itens)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          SizedBox(width: 300, child: Text('${Formato.quantidade(i.quantidade)} ${cad.item(i.item)?.unidade ?? ''} · ${cad.item(i.item)?.rotulo ?? i.item}', style: t.bodyMedium)),
                          for (final p in props)
                            SizedBox(
                              width: 160,
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: p.precos[i.item] == null
                                    ? Text('não tem', style: t.bodySmall?.copyWith(color: Cores.textoFraco))
                                    : venc[i.item] == p.fornecedor
                                    ? Etiqueta(Formato.moeda(p.precos[i.item]!), cor: Cores.sucesso, icone: Icons.check_rounded)
                                    : Text(Formato.moeda(p.precos[i.item]!), style: t.bodyMedium),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Espaco.p),
          Text('Pelo menor preço: ${Formato.moeda(c.totalVencedor())} · economia de ${Formato.moeda(c.economia())}', style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
