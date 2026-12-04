import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/enderecos.dart';
import '../dominio/motor.dart';
import 'apoio.dart';
import 'ficha_item.dart';
import 'operacao_rapida.dart';

/// "O que tem aqui": tudo o que tem saldo num local, com busca por nome,
/// código ou lote, e a posição de cada material na prateleira.
///
/// É a resposta da etiqueta: quem leu o QR da prateleira quer ver o que está
/// ali e, se for o caso, lançar na hora — sem passar pela lista de materiais
/// do estoque todo.
Future<void> abrirOQueTemAqui(BuildContext context, WidgetRef ref, {required String local, String? endereco}) {
  final cad = ref.read(cadastrosProvider);
  return mostrarModal<void>(
    context,
    titulo: endereco == null ? 'O que tem em ${nomeLocal(cad, local)}' : 'Prateleira $endereco',
    subtitulo: endereco == null ? 'Busque por nome, número ou lote' : '${nomeLocal(cad, local)} · o que está guardado nesta posição',
    conteudo: (ctx) => _OQueTemAqui(local: local, endereco: endereco),
  );
}

class _OQueTemAqui extends ConsumerStatefulWidget {
  const _OQueTemAqui({required this.local, this.endereco});
  final String local;
  final String? endereco;

  @override
  ConsumerState<_OQueTemAqui> createState() => _OQueTemAquiState();
}

class _OQueTemAquiState extends ConsumerState<_OQueTemAqui> {
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cad = ref.watch(cadastrosProvider);
    final motor = ref.watch(motorProvider);
    final hoje = ref.watch(hojeProvider);
    final enderecos = ref.watch(enderecosProvider);

    // na posição, só o item endereçado ali; no local, tudo o que tem saldo
    final naPosicao = enderecos.itemEm(widget.local, widget.endereco);
    final codigos = widget.endereco == null
        ? (motor.saldos.where((s) => s.local == widget.local).map((s) => s.item).toSet().toList()..sort())
        : [?naPosicao];

    final achados = <({ItemCadastro item, double pode, double vencido, String? prateleira, List<Saldo> lotes})>[];
    for (final c in codigos) {
      final item = cad.item(c);
      if (item == null) continue;
      final lotes = motor.lotesNaOrdemDeSaida(c, widget.local, hoje: hoje);
      final combina = _busca.trim().isEmpty || RegrasCadastro.corresponde(item, _busca) || lotes.any((l) => (l.lote ?? '').toLowerCase().contains(_busca.trim().toLowerCase()));
      if (!combina) continue;
      achados.add((
        item: item,
        pode: motor.disponivelItem(c, hoje: hoje, local: widget.local),
        vencido: motor.saldoItem(c, local: widget.local) - motor.disponivelItem(c, hoje: hoje, local: widget.local),
        prateleira: enderecos.prateleiraDe(c, widget.local),
        lotes: lotes,
      ));
    }
    achados.sort((a, b) => b.pode.compareTo(a.pode));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.endereco == null) ...[
          TextField(
            autofocus: true,
            onChanged: (v) => setState(() => _busca = v),
            decoration: const InputDecoration(hintText: 'Nome, número ou lote', prefixIcon: Icon(Icons.search_rounded)),
          ),
          const SizedBox(height: Espaco.m),
          Text(
            achados.isEmpty ? 'Nada com saldo por aqui' : '${Formato.plural(achados.length, 'material', 'materiais')} com saldo',
            style: t.bodySmall,
          ),
          const SizedBox(height: Espaco.m),
        ],
        if (achados.isEmpty)
          EstadoVazio(
            titulo: widget.endereco == null ? 'Nada encontrado' : 'Posição livre',
            texto: widget.endereco == null ? 'Mude a busca ou confira outro local.' : 'Nenhum material está guardado nesta prateleira.',
            icone: Icons.inventory_2_outlined,
          )
        else
          for (final a in achados)
            Padding(
              padding: const EdgeInsets.only(bottom: Espaco.p),
              child: _CartaoAqui(dados: a, hoje: hoje),
            ),
      ],
    );
  }
}

/// Um material nesta prateleira ou neste local: o que dá para usar, o que já
/// venceu, os primeiros lotes a sair e os dois lançamentos de sempre.
class _CartaoAqui extends ConsumerWidget {
  const _CartaoAqui({required this.dados, required this.hoje});
  final ({ItemCadastro item, double pode, double vencido, String? prateleira, List<Saldo> lotes}) dados;
  final DateTime hoje;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final item = dados.item;
    final primeiro = dados.lotes.firstOrNull;
    return Superficie(
      padding: const EdgeInsets.all(Espaco.m),
      onTap: () => abrirFichaItem(context, ref, item.codigo),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ImagemCategoria(item.categoria, tamanho: 46),
              const SizedBox(width: Espaco.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.descricao, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                    Text(
                      [
                        'Nº ${item.codigo}',
                        if (dados.prateleira != null) 'prateleira ${dados.prateleira}',
                        if (primeiro?.lote != null) 'sai o lote ${primeiro!.lote}',
                      ].join(' · '),
                      style: t.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Espaco.p),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(Formato.quantidade(dados.pode), style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                  Text(item.unidade, style: t.bodySmall),
                ],
              ),
            ],
          ),
          if (dados.vencido > 0.009) ...[
            const SizedBox(height: Espaco.p),
            Align(
              alignment: Alignment.centerLeft,
              child: EtiquetaAlerta(
                '${Formato.quantidade(dados.vencido)} ${item.unidade} vencidos',
                cor: Cores.perigo,
                explicacao: 'Está na prateleira, mas não pode sair. Separe para descarte.',
              ),
            ),
          ],
          const SizedBox(height: Espaco.m),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => lancarItemRapido(context, ref, item.codigo, entrada: true),
                  child: const Text('Entrada'),
                ),
              ),
              const SizedBox(width: Espaco.p),
              Expanded(
                child: FilledButton(
                  onPressed: dados.pode <= 0 ? null : () => lancarItemRapido(context, ref, item.codigo),
                  child: const Text('Saída'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
