import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/compras.dart';

/// A conferência do recebimento: a nota fiscal e, para cada material
/// controlado por lote, o lote e a validade lidos na embalagem. É aqui que
/// esses dois dados entram no sistema — antes disso eles só existem impressos
/// na caixa, e o sistema não tem como adivinhar nenhum dos dois.
void abrirRecebimento(BuildContext context, WidgetRef ref, PedidoCompra pedido) {
  final cad = ref.read(cadastrosProvider);
  final hoje = ref.read(hojeProvider);
  final nf = TextEditingController(text: 'NF ${19000 + pedido.codigo.hashCode.abs() % 900}');
  final lotes = <String, TextEditingController>{};
  final validades = <String, DateTime?>{};
  for (final l in pedido.linhas) {
    if (cad.item(l.item)?.controle != ControleItem.loteValidade) continue;
    lotes[l.item] = TextEditingController();
    validades[l.item] = null;
  }
  final erro = ValueNotifier<String?>(null);

  mostrarModal<void>(
    context,
    titulo: 'Receber ${pedido.codigo}',
    subtitulo: '${cad.fornecedor(pedido.fornecedor)?.nomeFantasia ?? pedido.fornecedor} · ${Formato.moeda(pedido.total)}',
    conteudo: (ctx) => _Conferencia(pedido: pedido, cad: cad, hoje: hoje, nf: nf, lotes: lotes, validades: validades, erro: erro),
    acoes: (ctx) => [
      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
      FilledButton(
        onPressed: () {
          final faltando = <String>[];
          final conferidos = <String, LoteRecebido>{};
          for (final e in lotes.entries) {
            final validade = validades[e.key];
            if (e.value.text.trim().isEmpty || validade == null) {
              faltando.add(cad.item(e.key)?.rotulo ?? e.key);
              continue;
            }
            conferidos[e.key] = (lote: e.value.text.trim(), validade: validade);
          }
          if (faltando.isNotEmpty) {
            erro.value = 'Falta o lote e a validade de ${faltando.join(', ')}. Os dois estão impressos na embalagem.';
            return;
          }
          try {
            ref.read(pedidosProvider.notifier).receber(pedido.codigo, notaFiscal: nf.text.trim(), lotes: conferidos);
          } on StateError catch (e) {
            erro.value = e.message;
            return;
          }
          Navigator.pop(ctx);
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${pedido.codigo} recebido. Entrada no estoque e conta a pagar lançadas.')));
        },
        child: const Text('Confirmar recebimento'),
      ),
    ],
  ).whenComplete(() {
    for (final c in [nf, ...lotes.values]) {
      c.dispose();
    }
    erro.dispose();
  });
}

class _Conferencia extends StatefulWidget {
  const _Conferencia({
    required this.pedido,
    required this.cad,
    required this.hoje,
    required this.nf,
    required this.lotes,
    required this.validades,
    required this.erro,
  });
  final PedidoCompra pedido;
  final Cadastros cad;
  final DateTime hoje;
  final TextEditingController nf;
  final Map<String, TextEditingController> lotes;
  final Map<String, DateTime?> validades;
  final ValueNotifier<String?> erro;

  @override
  State<_Conferencia> createState() => _ConferenciaState();
}

class _ConferenciaState extends State<_Conferencia> {
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cad = widget.cad;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DicaSistema(texto: 'Confira as quantidades com a nota. Ao confirmar, o estoque recebe a entrada e o financeiro, a conta a pagar.'),
        const SizedBox(height: Espaco.g),
        TextField(
          controller: widget.nf,
          decoration: const InputDecoration(labelText: 'Nota fiscal', prefixIcon: Icon(Icons.receipt_long_outlined)),
        ),
        ValueListenableBuilder<String?>(
          valueListenable: widget.erro,
          builder: (context, erro, _) => erro == null
              ? const SizedBox.shrink()
              : Padding(
                  padding: const EdgeInsets.only(top: Espaco.g),
                  child: Aviso(titulo: 'Não deu para receber', texto: erro, cor: Cores.perigo, icone: Icons.block_rounded),
                ),
        ),
        const SizedBox(height: Espaco.gg),
        Text('O que chegou', style: t.titleMedium),
        const SizedBox(height: Espaco.m),
        for (final l in widget.pedido.linhas)
          Padding(
            padding: const EdgeInsets.only(bottom: Espaco.m),
            child: _Linha(
              item: cad.item(l.item),
              codigo: l.item,
              quantidade: l.quantidade,
              preco: l.preco,
              lote: widget.lotes[l.item],
              validade: widget.validades[l.item],
              hoje: widget.hoje,
              aoEscolherValidade: (d) => setState(() => widget.validades[l.item] = d),
            ),
          ),
      ],
    );
  }
}

/// Uma linha da nota: o que é, quanto chegou e, quando o material é
/// controlado por lote, o lote e a validade da embalagem.
class _Linha extends StatefulWidget {
  const _Linha({
    required this.item,
    required this.codigo,
    required this.quantidade,
    required this.preco,
    required this.lote,
    required this.validade,
    required this.hoje,
    required this.aoEscolherValidade,
  });
  final ItemCadastro? item;
  final String codigo;
  final double quantidade;
  final double preco;
  final TextEditingController? lote;
  final DateTime? validade;
  final DateTime hoje;
  final ValueChanged<DateTime> aoEscolherValidade;

  @override
  State<_Linha> createState() => _LinhaState();
}

class _LinhaState extends State<_Linha> {
  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final item = widget.item;
    final lote = widget.lote;
    final validade = widget.validade;
    final completo = lote != null && lote.text.trim().isNotEmpty && validade != null;
    return Superficie(
      padding: const EdgeInsets.all(Espaco.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(item?.rotulo ?? widget.codigo, style: t.bodyMedium)),
              const SizedBox(width: Espaco.p),
              Text('${Formato.quantidade(widget.quantidade)} ${item?.unidade ?? ''} × ${Formato.moeda(widget.preco)}', style: t.bodySmall),
            ],
          ),
          if (lote != null) ...[
            const SizedBox(height: Espaco.m),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: lote,
                    // o selo "Conferido" ao lado acompanha a digitação
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(labelText: 'Lote da embalagem'),
                  ),
                ),
                const SizedBox(width: Espaco.m),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final d = await showDatePicker(
                        context: context,
                        firstDate: widget.hoje,
                        lastDate: DateTime(widget.hoje.year + 5),
                        initialDate: validade ?? widget.hoje.add(const Duration(days: 180)),
                      );
                      if (d != null) widget.aoEscolherValidade(d);
                    },
                    icon: const Icon(Icons.event_outlined, size: 18),
                    label: Text(validade == null ? 'Validade' : 'Vence ${Formato.data(validade)}'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Espaco.p),
            Align(
              alignment: Alignment.centerLeft,
              child: Etiqueta(completo ? 'Conferido' : 'Falta lote e validade', cor: completo ? Cores.sucesso : Cores.alerta),
            ),
          ],
        ],
      ),
    );
  }
}
