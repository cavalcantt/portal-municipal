import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/movimento.dart';
import '../widgets/apoio.dart';
import '../widgets/formularios.dart';
import '../widgets/painel_lancamentos.dart';

/// Movimentações: tudo o que entrou, saiu, mudou de lugar ou foi ajustado,
/// com quem, quando e por quê. Daqui também se lança um movimento novo.
class MovimentacoesTela extends ConsumerStatefulWidget {
  const MovimentacoesTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Movimentações', texto: 'O histórico completo do estoque. Nada se apaga: para corrigir, lança-se um ajuste com o motivo.'),
    PassoAjuda(alvo: 'lancar', titulo: 'Lançar', texto: 'Entrada (com leitura da NF-e), saída para um setor, transferência entre locais ou ajuste. A saída escolhe sozinha o lote que vence primeiro.'),
    PassoAjuda(alvo: 'filtros', titulo: 'Filtrar', texto: 'Escolha o período, o tipo e, no botão Filtros, o local e o setor.'),
    PassoAjuda(alvo: 'lista', titulo: 'Linha do tempo', texto: 'O mais novo em cima. Cada linha diz o que foi, de onde para onde, o documento e quem lançou. Troque para a grade para exportar.'),
  ];

  @override
  ConsumerState<MovimentacoesTela> createState() => _MovimentacoesTelaState();
}

class _MovimentacoesTelaState extends ConsumerState<MovimentacoesTela> {
  String _busca = '';
  TipoMovimento? _tipo;
  Periodo? _periodo;
  Map<String, Set<String>> _sel = const {};
  int _limite = 10;

  @override
  Widget build(BuildContext context) {
    // celular: as operações em cartões grandes e o pedido para compras;
    // os filtros e a grade ficam no computador
    if (MediaQuery.sizeOf(context).shortestSide < Quebra.celular) return const PainelLancamentos();
    final cad = ref.watch(cadastrosProvider);
    final motor = ref.watch(motorProvider);
    final hoje = ref.watch(hojeProvider);
    final periodo = _periodo ?? Periodo.atalhos(hoje)[1];
    final locais = _sel['Local'] ?? const {};
    final setores = _sel['Setor'] ?? const {};
    final q = RegrasCadastro.normalizar(_busca.trim());

    final lista = [
      for (final m in motor.movimentos.reversed)
        if (periodo.contem(m.quando) &&
            (locais.isEmpty || locais.contains(nomeLocal(cad, m.origem)) || locais.contains(nomeLocal(cad, m.destino))) &&
            (setores.isEmpty || setores.contains(cad.setor(m.setor ?? '')?.nome)) &&
            (q.isEmpty || RegrasCadastro.normalizar('${cad.item(m.item)?.rotulo} ${m.documento ?? ''} ${m.quem} ${m.lote ?? ''}').contains(q)))
          m,
    ];
    final contagem = {for (final t in TipoMovimento.values) t: lista.where((m) => m.tipo == t).length};
    final visiveis = _tipo == null
        ? lista
        : [
            for (final m in lista)
              if (m.tipo == _tipo) m,
          ];
    final entradas = lista.where((m) => m.tipo == TipoMovimento.entrada).fold(0.0, (s, m) => s + m.quantidade * (m.custoUnitario ?? 0));
    final saidas = lista.where((m) => m.tipo.consome).fold(0.0, (s, m) => s + m.quantidade * motor.custoMedio(m.item));

    return TelaPadrao(
      titulo: 'Movimentações',
      subtitulo: 'Entradas, saídas, transferências e ajustes, com quem, quando e por quê',
      passos: MovimentacoesTela.passos,
      filhos: [
        Grade(
          maxColunas: 3,
          larguraMinima: 220,
          filhos: [
            CartaoIndicador(rotulo: 'Movimentos no período', valor: Formato.inteiro(lista.length), icone: Icons.receipt_long_outlined, detalhe: periodo.rotulo),
            CartaoIndicador(rotulo: 'Entrou', valor: Formato.moedaCurta(entradas), icone: Icons.south_west_rounded, cor: Cores.sucesso, detalhe: 'Pelo custo das notas'),
            CartaoIndicador(rotulo: 'Saiu', valor: Formato.moedaCurta(saidas), icone: Icons.north_east_rounded, cor: Cores.inclusao, detalhe: 'Serviços, setores e descartes'),
          ],
        ),
        AlvoAjuda(
          id: 'lista',
          child: VisaoDados<Movimento>(
            filtros: (seletor) => AlvoAjuda(
              id: 'filtros',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  BarraFiltros(
                    dica: 'Buscar item, nota, lote ou pessoa',
                    aoBuscar: (v) => setState(() => _busca = v),
                    hoje: hoje,
                    periodo: periodo,
                    aoMudarPeriodo: (p) => setState(() => _periodo = p),
                    grupos: [
                      GrupoFiltro('Local', [for (final l in cad.locais) l.nome]),
                      GrupoFiltro('Setor', [for (final s in cad.setores) s.nome]),
                    ],
                    selecionados: _sel,
                    aoMudarSelecionados: (v) => setState(() => _sel = v),
                    direita: seletor,
                  ),
                  const SizedBox(height: Espaco.m),
                  _PilulasTipo(
                    atual: _tipo,
                    total: lista.length,
                    contagem: contagem,
                    aoMudar: (t) => setState(() {
                      _tipo = t;
                      _limite = 10;
                    }),
                  ),
                ],
              ),
            ),
            acoes: [
              AlvoAjuda(
                id: 'lancar',
                child: Wrap(
                  spacing: Espaco.p,
                  runSpacing: Espaco.p,
                  children: [
                    OutlinedButton.icon(onPressed: () => abrirAjuste(context, ref), icon: const Icon(Icons.tune_rounded, size: 18), label: const Text('Ajuste')),
                    OutlinedButton.icon(onPressed: () => abrirTransferencia(context, ref), icon: const Icon(Icons.swap_horiz_rounded, size: 18), label: const Text('Transferir')),
                    OutlinedButton.icon(onPressed: () => abrirSaida(context, ref), icon: const Icon(Icons.north_east_rounded, size: 18), label: const Text('Saída')),
                    FilledButton.icon(onPressed: () => abrirEntrada(context, ref), icon: const Icon(Icons.south_west_rounded, size: 18), label: const Text('Entrada')),
                  ],
                ),
              ),
            ],
            titulo: 'Histórico',
            itens: visiveis,
            chaveItem: (m) => m.id,
            rotuloContagem: 'movimentos',
            colunas: [
              ColunaGrade(chave: 'quando', titulo: 'Quando', texto: (m) => Formato.dataHora(m.quando), ordenavel: (m) => m.quando.millisecondsSinceEpoch, largura: 120),
              ColunaGrade(chave: 'tipo', titulo: 'Tipo', texto: (m) => m.tipo.rotulo, largura: 150, agrupavel: true),
              ColunaGrade(chave: 'item', titulo: 'Item', texto: (m) => cad.item(m.item)?.rotulo ?? m.item, largura: 300),
              ColunaGrade(chave: 'qtd', titulo: 'Qtd.', texto: (_) => '', numero: (m) => m.quantidade, largura: 80),
              ColunaGrade(
                chave: 'valor',
                titulo: 'Valor',
                texto: (_) => '',
                numero: (m) => m.quantidade.abs() * (m.custoUnitario ?? motor.custoMedio(m.item)),
                formatarNumero: (v) => Formato.moeda(v),
                largura: 110,
              ),
              ColunaGrade(chave: 'origem', titulo: 'De', texto: (m) => nomeLocal(cad, m.origem), largura: 160, agrupavel: true),
              ColunaGrade(chave: 'destino', titulo: 'Para', texto: (m) => nomeLocal(cad, m.destino), largura: 160, agrupavel: true),
              ColunaGrade(chave: 'lote', titulo: 'Lote', texto: (m) => m.lote ?? '', largura: 140),
              ColunaGrade(chave: 'doc', titulo: 'Documento', texto: (m) => m.documento ?? '', largura: 140),
              ColunaGrade(chave: 'quem', titulo: 'Quem', texto: (m) => m.quem, largura: 150, agrupavel: true),
              ColunaGrade(chave: 'motivo', titulo: 'Motivo', texto: (m) => m.motivo ?? '', largura: 200),
            ],
            construtorCartoes: (context, itens) => itens.isEmpty
                ? const EstadoVazio(titulo: 'Nenhum movimento', texto: 'Mude o período ou os filtros.')
                : Superficie(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        LinhaDoTempo(eventos: [for (final m in itens.take(_limite)) eventoDoMovimento(m, cad, motor)], agora: DateTime.now(), limite: _limite),
                        if (itens.length > _limite)
                          Center(
                            child: OutlinedButton(onPressed: () => setState(() => _limite += 10), child: Text('Ver mais (${itens.length - _limite})')),
                          ),
                      ],
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

/// Uma pílula por tipo de movimento, com quantos há no período.
class _PilulasTipo extends StatelessWidget {
  const _PilulasTipo({required this.atual, required this.total, required this.contagem, required this.aoMudar});
  final TipoMovimento? atual;
  final int total;
  final Map<TipoMovimento, int> contagem;
  final ValueChanged<TipoMovimento?> aoMudar;

  @override
  Widget build(BuildContext context) {
    final pilulas = [
      ChoiceChip(label: Text('Todos  $total'), selected: atual == null, onSelected: (_) => aoMudar(null)),
      for (final t in TipoMovimento.values)
        if ((contagem[t] ?? 0) > 0 || atual == t)
          ChoiceChip(avatar: Icon(t.icone, size: 16), label: Text('${t.rotulo}  ${contagem[t] ?? 0}'), selected: atual == t, onSelected: (_) => aoMudar(atual == t ? null : t)),
    ];
    // celular: numa linha só, deslizando para o lado
    if (MediaQuery.sizeOf(context).width < Quebra.celular) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        child: Row(
          children: [
            for (final (i, p) in pilulas.indexed) ...[if (i > 0) const SizedBox(width: Espaco.p), p],
          ],
        ),
      );
    }
    return Wrap(spacing: Espaco.p, runSpacing: Espaco.p, children: pilulas);
  }
}
