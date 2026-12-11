import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/enderecos.dart';
import '../dominio/movimento.dart';
import 'apoio.dart';
import 'ficha_item_folha.dart';
import 'formularios.dart';

/// Ficha do item: o saldo em destaque, três números, onde está, os lotes e os
/// últimos movimentos. Listas longas mostram poucas linhas e "Ver mais".
///
/// No celular abre em folha, subindo de baixo e ocupando só o que precisa;
/// no computador abre no modal de sempre, com as ações no rodapé.
Future<void> abrirFichaItem(BuildContext context, WidgetRef ref, String codigo) {
  final cad = ref.read(cadastrosProvider);
  final item = cad.item(codigo);
  if (item == null) return Future.value();
  void ir(BuildContext ctx, void Function() acao) {
    Navigator.pop(ctx);
    acao();
  }

  if (MediaQuery.sizeOf(context).shortestSide < Quebra.celular) return abrirFichaItemEmFolha(context, ref, codigo);

  return mostrarModal<void>(
    context,
    titulo: item.descricao,
    subtitulo: 'Nº ${item.codigo} · ${item.categoria.nome} · ${item.controle.rotulo.toLowerCase()}',
    conteudo: (ctx) => _Ficha(codigo: codigo),
    acoes: (ctx) => [
      TextButton.icon(
        onPressed: () => ir(ctx, () => abrirFormularioItem(context, ref, editar: ref.read(cadastrosProvider).item(codigo))),
        icon: const Icon(Icons.edit_outlined, size: 18),
        label: const Text('Editar'),
      ),
      OutlinedButton.icon(
        onPressed: () => ir(ctx, () => abrirTransferencia(context, ref, item: codigo)),
        icon: const Icon(Icons.swap_horiz_rounded, size: 18),
        label: const Text('Transferir'),
      ),
      OutlinedButton.icon(
        onPressed: () => ir(ctx, () => abrirEntrada(context, ref, item: codigo)),
        icon: const Icon(Icons.south_west_rounded, size: 18),
        label: const Text('Entrada'),
      ),
      FilledButton.icon(
        onPressed: () => ir(ctx, () => abrirSaida(context, ref, item: codigo)),
        icon: const Icon(Icons.north_east_rounded, size: 18),
        label: const Text('Saída'),
      ),
    ],
  );
}

class _Ficha extends ConsumerStatefulWidget {
  const _Ficha({required this.codigo});
  final String codigo;

  @override
  ConsumerState<_Ficha> createState() => _FichaState();
}

class _FichaState extends ConsumerState<_Ficha> {
  bool _todosLocais = false;
  bool _todosLotes = false;
  int _movs = 4;
  int _filtro = 0; // 0 todos, 1 entradas, 2 saídas
  bool _maiorPrimeiro = false;

  @override
  Widget build(BuildContext context) {
    final cad = ref.watch(cadastrosProvider);
    final motor = ref.watch(motorProvider);
    final hoje = ref.watch(hojeProvider);
    final item = cad.item(widget.codigo)!;
    final t = Theme.of(context).textTheme;
    final saldo = motor.saldoItem(item.codigo);
    final cob = motor.coberturaDias(item.codigo, hoje: hoje);
    final compra = motor.sugestaoCompra(item.codigo, hoje: hoje);
    final enderecos = ref.watch(enderecosProvider);
    final porLocal = motor.saldoPorLocal(item.codigo).entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final lotes = [for (final l in porLocal) ...motor.lotesNaOrdemDeSaida(item.codigo, l.key)];
    final movs = [
      for (final m in motor.movimentos.reversed)
        if (m.item == item.codigo && (_filtro == 0 || (_filtro == 1 ? m.tipo == TipoMovimento.entrada : m.tipo.consome))) m,
    ];
    if (_maiorPrimeiro) movs.sort((a, b) => b.quantidade.abs().compareTo(a.quantidade.abs()));

    Widget titulo(String texto, {Widget? direita}) => Padding(
      padding: const EdgeInsets.only(top: Espaco.gg, bottom: Espaco.p),
      child: Row(
        children: [
          Expanded(child: Text(texto, style: t.titleMedium)),
          ?direita,
        ],
      ),
    );
    Widget verMais(int total, int mostrando, VoidCallback aoTocar, {bool aberto = false}) => total <= mostrando && !aberto
        ? const SizedBox.shrink()
        : Align(
            alignment: Alignment.centerLeft,
            child: TextButton(onPressed: aoTocar, child: Text(aberto ? 'Ver menos' : 'Ver mais (${total - mostrando})')),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // saldo em destaque
        Row(
          children: [
            ImagemCategoria(item.categoria, tamanho: 64),
            const SizedBox(width: Espaco.g),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Saldo', style: t.bodySmall),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: Formato.quantidade(saldo),
                          style: t.displaySmall?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        TextSpan(
                          text: ' ${item.unidade}',
                          style: t.titleMedium?.copyWith(color: Cores.textoSuave),
                        ),
                      ],
                    ),
                  ),
                  Text('mínimo ${Formato.quantidade(item.minimo)} · máximo ${Formato.quantidade(item.maximo)}', style: t.bodySmall),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: Espaco.g),
        Row(
          children: [
            Expanded(child: _Numero('Dá para', cob == null ? 'sem saída' : '${cob.floor()} dias')),
            const SizedBox(width: Espaco.p),
            Expanded(child: _Numero('Custo médio', Formato.moeda(motor.custoMedio(item.codigo)))),
            const SizedBox(width: Espaco.p),
            Expanded(child: _Numero('Comprar', compra > 0 ? '${Formato.quantidade(compra)} ${item.unidade}' : 'não precisa', destaque: compra > 0)),
          ],
        ),

        // onde está
        titulo('Onde está'),
        if (porLocal.isEmpty) Text('Sem saldo em nenhum estoque.', style: t.bodyMedium),
        for (final e in porLocal.take(_todosLocais ? 99 : 3))
          _Linha(
            esquerda: nomeLocal(cad, e.key),
            meio: switch (enderecos.prateleiraDe(item.codigo, e.key)) {
              final p? => 'prateleira $p',
              _ => null,
            },
            direita: '${Formato.quantidade(e.value)} ${item.unidade}',
          ),
        verMais(porLocal.length, 3, () => setState(() => _todosLocais = !_todosLocais), aberto: _todosLocais),

        // lotes
        if (item.controle != ControleItem.quantidade && lotes.isNotEmpty) ...[
          titulo(item.controle == ControleItem.serie ? 'Unidades (sai primeiro a mais antiga)' : 'Lotes (sai primeiro o que vence antes)'),
          for (final (n, l) in lotes.take(_todosLotes ? 999 : 3).indexed)
            _Linha(
              esquerda: '${n + 1}º  ${l.lote ?? 'sem lote'}',
              meio: l.validade == null ? nomeLocal(cad, l.local) : 'vence ${Formato.data(l.validade!)}',
              direita: Formato.quantidade(l.quantidade),
              cor: (l.diasParaVencer(hoje) ?? 99) < 0
                  ? Cores.perigo
                  : (l.diasParaVencer(hoje) ?? 99) <= 30
                  ? Cores.alerta
                  : null,
            ),
          verMais(lotes.length, 3, () => setState(() => _todosLotes = !_todosLotes), aberto: _todosLotes),
        ],

        // movimentos
        titulo(
          'Movimentos',
          direita: Wrap(
            spacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final (i, r) in const ['Todos', 'Entradas', 'Saídas'].indexed)
                ChoiceChip(
                  label: Text(r),
                  selected: _filtro == i,
                  visualDensity: VisualDensity.compact,
                  onSelected: (_) => setState(() {
                    _filtro = i;
                    _movs = 4;
                  }),
                ),
              IconButton(
                tooltip: _maiorPrimeiro ? 'Ordenar: mais novos primeiro' : 'Ordenar: maior quantidade primeiro',
                onPressed: () => setState(() => _maiorPrimeiro = !_maiorPrimeiro),
                icon: Icon(_maiorPrimeiro ? Icons.format_list_numbered_rounded : Icons.schedule_rounded, size: 20),
              ),
            ],
          ),
        ),
        if (movs.isEmpty) Text('Nenhum movimento deste tipo.', style: t.bodyMedium),
        LinhaDoTempo(eventos: [for (final m in movs.take(_movs)) eventoDoMovimento(m, cad, motor)], agora: DateTime.now(), limite: _movs, espaco: Espaco.p),
        if (movs.length > _movs)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(onPressed: () => setState(() => _movs += 8), child: Text('Ver mais (${movs.length - _movs})')),
          ),
      ],
    );
  }
}

class _Numero extends StatelessWidget {
  const _Numero(this.rotulo, this.valor, {this.destaque = false});
  final String rotulo;
  final String valor;
  final bool destaque;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(Espaco.m),
      decoration: BoxDecoration(color: Cores.fundo, borderRadius: BorderRadius.circular(Raio.m)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(rotulo, style: t.bodySmall),
          Text(valor, style: t.titleMedium?.copyWith(color: destaque ? Cores.alerta : null)),
        ],
      ),
    );
  }
}

class _Linha extends StatelessWidget {
  const _Linha({required this.esquerda, required this.direita, this.meio, this.cor});
  final String esquerda;
  final String? meio;
  final String direita;
  final Color? cor;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: Espaco.p),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Cores.borda)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(esquerda, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
          ),
          if (meio != null)
            Expanded(
              child: Text(meio!, style: t.bodySmall?.copyWith(color: cor)),
            ),
          Text(direita, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
