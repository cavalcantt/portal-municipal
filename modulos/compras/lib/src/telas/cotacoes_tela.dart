import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/compras.dart';
import '../widgets/celular_compras.dart';
import '../widgets/cotacao_acoes.dart';
import '../widgets/cotacao_auto.dart';
import '../widgets/cotacao_detalhe.dart';

/// Cotações: pede preço aos fornecedores pelo WhatsApp, lança as respostas e
/// compara no mapa. O menor preço de cada item fica marcado.
class CotacoesTela extends ConsumerStatefulWidget {
  const CotacoesTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Cotações', texto: 'Peça preço aos fornecedores, lance o que cada um respondeu e veja quem tem o menor preço de cada item.'),
    PassoAjuda(
      alvo: 'nova',
      titulo: 'Pedir cotação',
      texto: '"Cotar o que o estoque pede" monta sozinho a cotação com tudo que está abaixo do mínimo e já chama os fornecedores daquelas categorias. "Nova cotação" é quando você quer escolher na mão.',
    ),
    PassoAjuda(alvo: 'lista', titulo: 'Acompanhar', texto: 'Cada cotação mostra quantos já responderam e o melhor preço até agora. Toque para ver os fornecedores, mandar WhatsApp e lançar as respostas.'),
    PassoAjuda(alvo: 'fornecedores', titulo: 'Fornecedores', texto: 'Quem está cadastrado, o que vende e em quantos dias entrega. "Pedir preço" começa uma cotação já com ele.'),
  ];

  @override
  ConsumerState<CotacoesTela> createState() => _CotacoesTelaState();
}

class _CotacoesTelaState extends ConsumerState<CotacoesTela> {
  int _filtro = 0;
  String _busca = '';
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
    // celular: a versão no padrão do estoque (mesmas regras)
    if (MediaQuery.sizeOf(context).width < Quebra.celular) return const CotacoesCelular();
    final cotacoes = ref.watch(cotacoesProvider);
    final cad = ref.watch(cadastrosProvider);
    final pedindo = ref.watch(necessidadesCompraProvider);
    final abertas = cotacoes.where((c) => !c.fechada).toList();
    final aguardando = abertas.fold(0, (s, c) => s + c.propostas.where((p) => !p.respondida).length);
    final economia = cotacoes.fold(0.0, (s, c) => s + c.economia());
    final emJogo = abertas.fold(0.0, (s, c) => s + c.totalVencedor());

    final busca = _busca.trim().toLowerCase();
    final lista = [
      for (final c in cotacoes)
        if ((_filtro == 0 ? !c.fechada : c.fechada) &&
            (busca.isEmpty || '${c.codigo} ${[for (final i in c.itens) cad.item(i.item)?.rotulo ?? i.item].join(' ')}'.toLowerCase().contains(busca)))
          c,
    ];

    return TelaPadrao(
      titulo: 'Cotações',
      subtitulo: 'Preço com os fornecedores pelo WhatsApp e mapa comparativo',
      passos: CotacoesTela.passos,
      filhos: [
        CartaoDestaque3D(
          titulo: 'Economia nas cotações',
          subtitulo: 'Diferença entre o menor preço e a média das respostas',
          emblema: const Caixa3D(forma: FormaCaixa3D.esteira, tamanho: 56),
          metrica: Formato.moeda(economia, casas: 0),
          variacao: '${cotacoes.length} no total',
          seloVivo: aguardando > 0 ? '$aguardando esperando' : null,
        ),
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
            CartaoIndicador(rotulo: 'Em negociação', valor: Formato.moeda(emJogo, casas: 0), icone: Icons.sell_outlined, cor: Cores.info, detalhe: 'Pelo menor preço das cotações abertas'),
          ],
        ),
        AlvoAjuda(
          id: 'nova',
          child: BarraAcoesLista(
            dica: pedindo.isEmpty ? 'Nada abaixo do mínimo agora' : 'O estoque está pedindo ${Formato.plural(pedindo.length, 'item', 'itens')}',
            acoes: [
              if (pedindo.isNotEmpty)
                FilledButton.icon(
                  onPressed: () async {
                    final c = await cotarOqueOEstoquePede(context, ref);
                    if (c != null && context.mounted) await abrirDetalheCotacao(context, ref, c.codigo);
                  },
                  icon: const Icon(Icons.bolt_rounded, size: 18),
                  label: Text('Cotar o que o estoque pede · ${pedindo.length}'),
                ),
              OutlinedButton.icon(
                onPressed: () => abrirNovaCotacao(context, ref),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Nova cotação'),
              ),
            ],
          ),
        ),
        BarraFiltros(
          dica: 'Buscar cotação ou item',
          aoBuscar: (v) => setState(() => _busca = v),
          rapidos: [
            FiltroRapido('Abertas', contagem: abertas.length),
            FiltroRapido('Fechadas', contagem: cotacoes.length - abertas.length),
          ],
          rapidoAtual: _filtro,
          aoMudarRapido: (v) => setState(() => _filtro = v),
        ),
        AlvoAjuda(
          id: 'lista',
          child: ListaCartoes<Cotacao>(
            itens: lista,
            vazio: const EstadoVazio(titulo: 'Nenhuma cotação aqui', texto: 'Comece por "Cotar o que o estoque pede".', icone: Icons.request_quote_outlined),
            cartao: (c) => _CartaoCotacao(cotacao: c),
          ),
        ),
        AlvoAjuda(id: 'fornecedores', child: _Fornecedores(fornecedores: cad.fornecedores)),
      ],
    );
  }
}

/// Uma cotação na lista: em que pé está e quanto dá pelo menor preço.
class _CartaoCotacao extends ConsumerWidget {
  const _CartaoCotacao({required this.cotacao});
  final Cotacao cotacao;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final c = cotacao;
    final faltam = c.propostas.length - c.respondidas;
    return CartaoItem(
      inicio: Caixa3D(forma: FormaCaixa3D.caixa, tamanho: 42, cor: c.fechada ? Cores.sucesso : Cores.info),
      titulo: '${c.codigo} · ${Formato.plural(c.itens.length, 'item', 'itens')}',
      subtitulo: '${Formato.data(c.data)}${c.prazoResposta == null ? '' : ' · responder até ${Formato.data(c.prazoResposta!)}'} · ${c.respondidas} de ${c.propostas.length} responderam',
      alerta: !c.fechada && faltam > 0 && c.respondidas > 0 ? (texto: 'Faltam $faltam', cor: Cores.alerta) : null,
      explicacaoAlerta: 'Ainda não responderam. Cobre pelo WhatsApp no detalhe.',
      etiquetas: [if (c.fechada) const Etiqueta('Fechada', cor: Cores.sucesso)],
      direita: c.respondidas == 0
          ? Text('sem resposta', style: t.bodySmall)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(Formato.moeda(c.totalVencedor(), casas: 0), style: t.titleMedium),
                Text('economia ${Formato.moeda(c.economia(), casas: 0)}', style: t.bodySmall?.copyWith(color: Cores.sucesso, fontWeight: FontWeight.w700)),
              ],
            ),
      onTap: () => abrirDetalheCotacao(context, ref, c.codigo),
    );
  }
}

/// Os fornecedores cadastrados: o que vendem, em quanto tempo entregam e o
/// atalho para pedir preço a um deles.
class _Fornecedores extends ConsumerWidget {
  const _Fornecedores({required this.fornecedores});
  final List<Fornecedor> fornecedores;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final cad = ref.watch(cadastrosProvider);
    return Secao(
      titulo: 'Fornecedores cadastrados',
      subtitulo: Formato.plural(fornecedores.length, 'fornecedor', 'fornecedores'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final f in fornecedores)
            Padding(
              padding: const EdgeInsets.only(bottom: Espaco.p),
              child: CartaoItem(
                inicio: const Icon(Icons.storefront_outlined, size: 28),
                titulo: f.nomeFantasia,
                subtitulo:
                    '${f.cidade} · entrega em ${Formato.plural(f.prazoEntregaDias, 'dia')} · ${Formato.porcento(f.pontualidade, casas: 0)} no prazo\n'
                    'Vende: ${[for (final p in f.categorias) cad.categorias.where((c) => c.prefixo == p).firstOrNull?.nome ?? p].join(', ')}',
                direita: OutlinedButton(
                  onPressed: () => abrirNovaCotacao(context, ref),
                  child: Text('Pedir preço', style: t.labelLarge),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
