import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/enderecos.dart';
import '../dominio/leitura.dart';

/// Cadastro de material pelo estoque: o item (código, descrição, unidade,
/// controle, mínimo e máximo), onde ele fica na prateleira e o saldo inicial.
/// [lido] vem da câmera (código de barras ou foto do rótulo): os campos já
/// chegam preenchidos e a pessoa só confere.
Future<void> abrirCadastroMaterial(BuildContext context, WidgetRef ref, {ProdutoLido? lido}) async {
  final cad = ref.read(cadastrosProvider);
  final config = ref.read(configuracaoProvider);
  final hoje = ref.read(hojeProvider);
  final r = RascunhoItem();
  var local = cad.local(config.localPadrao)?.codigo ?? cad.locaisAtivos.first.codigo;
  String? endereco;
  final qtd = TextEditingController(text: '0');
  final lote = TextEditingController();
  final nota = TextEditingController();
  DateTime? validade = lido?.validade;
  if (lido != null) {
    r.descricao.text = lido.descricaoCompleta;
    r.barras.text = lido.gtin ?? '';
    r.categoria = lido.categoria == null ? null : cad.categoria(lido.categoria!);
    if (lido.unidade != null && cad.unidade(lido.unidade!) != null) r.unidade = lido.unidade!;
    if (lido.controlaValidade) r.controle = ControleItem.loteValidade;
    lote.text = lido.lote ?? '';
  }

  List<String> livres(String l) {
    final ocupados = ref.read(enderecosProvider).ocupadosEm(l);
    return [
      for (final e in cad.local(l)?.enderecos ?? const <String>[])
        if (!ocupados.contains(e)) e,
    ];
  }

  await abrirFormularioItem(
    context,
    ref,
    titulo: lido == null ? 'Novo material' : 'Conferir e cadastrar',
    subtitulo: lido == null ? null : 'Preenchido por: ${lido.fonte}. Confira cada campo antes de salvar.${lido.observacao == null ? '' : ' ${lido.observacao}'}',
    rascunho: r,
    passosExtras: [
      PassoCadastro(
        titulo: 'Onde fica',
        construir: (ctx) => StatefulBuilder(
          builder: (ctx, set) {
            if (r.categoria != null && !(cad.local(local)?.guarda(r.categoria!) ?? true)) {
              local = cad.locaisAtivos.firstWhere((l) => l.guarda(r.categoria!), orElse: () => cad.locaisAtivos.first).codigo;
            }
            final lv = livres(local);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  isExpanded: true,
                  initialValue: local,
                  decoration: const InputDecoration(labelText: 'Local onde fica guardado'),
                  items: [
                    for (final l in cad.locaisAtivos)
                      if (r.categoria == null || l.guarda(r.categoria!) || l.codigo == local) DropdownMenuItem(value: l.codigo, child: Text(l.rotulo)),
                  ],
                  onChanged: (v) => set(() {
                    local = v ?? local;
                    endereco = null;
                  }),
                ),
                const SizedBox(height: Espaco.g),
                if (cad.local(local)?.temPrateleiras ?? false) ...[
                  DropdownButtonFormField<String?>(
                    isExpanded: true,
                    initialValue: endereco,
                    decoration: InputDecoration(labelText: 'Endereço na prateleira (${lv.length} livres)'),
                    items: [
                      const DropdownMenuItem<String?>(value: null, child: Text('Sem endereço por enquanto')),
                      for (final e in lv) DropdownMenuItem<String?>(value: e, child: Text('Corredor ${e.split('-').first} · nível ${e.split('-').last}')),
                    ],
                    onChanged: (v) => set(() => endereco = v),
                  ),
                  const SizedBox(height: Espaco.p),
                  Text('Os corredores e níveis vêm do cadastro de locais. O endereço aparece no mapa do estoque.', style: Theme.of(ctx).textTheme.bodySmall),
                ] else
                  const DicaSistema(texto: 'Este local não tem prateleiras cadastradas. Dá para criar os corredores e níveis em Locais e prateleiras.'),
              ],
            );
          },
        ),
      ),
      PassoCadastro(
        titulo: 'Saldo inicial',
        construir: (ctx) => StatefulBuilder(
          builder: (ctx, set) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const DicaSistema(texto: 'Quanto já tem hoje. Deixe 0 se o material ainda vai ser comprado: a entrada vem pelo recebimento da compra.'),
              const SizedBox(height: Espaco.g),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: qtd,
                      decoration: InputDecoration(labelText: 'Quantidade', suffixText: r.unidade),
                    ),
                  ),
                  const SizedBox(width: Espaco.m),
                  Expanded(
                    child: TextField(
                      controller: r.custo,
                      decoration: const InputDecoration(labelText: 'Custo unitário', prefixText: 'R\$ '),
                    ),
                  ),
                  const SizedBox(width: Espaco.m),
                  Expanded(
                    child: TextField(
                      controller: nota,
                      decoration: const InputDecoration(labelText: 'Documento (opcional)'),
                    ),
                  ),
                ],
              ),
              if (r.controle != ControleItem.quantidade) ...[
                const SizedBox(height: Espaco.g),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: lote,
                        decoration: InputDecoration(labelText: r.controle == ControleItem.serie ? 'Série (base, opcional)' : 'Lote'),
                      ),
                    ),
                    if (r.controle == ControleItem.loteValidade) ...[
                      const SizedBox(width: Espaco.m),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final d = await showDatePicker(context: ctx, firstDate: hoje, lastDate: DateTime(hoje.year + 5), initialDate: validade ?? hoje.add(const Duration(days: 180)));
                            if (d != null) set(() => validade = d);
                          },
                          icon: const Icon(Icons.event_outlined, size: 18),
                          label: Text(validade == null ? 'Validade' : 'Vence ${Formato.data(validade!)}'),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    ],
    depois: (item) {
      if (endereco != null) ref.read(enderecosProvider.notifier).definir(item.codigo, local, endereco!);
      final q = numero(qtd.text) ?? 0;
      if (q <= 0) return;
      final custo = numero(r.custo.text) ?? item.custoReferencia;
      try {
        ref
            .read(acoesEstoqueProvider)
            .entrada(
              item: item.codigo,
              local: local,
              quantidade: q,
              custoUnitario: custo,
              // lote e validade vão como vieram da embalagem: inventar um
              // lote "INICIAL" com validade chutada cria estoque que vence
              // numa data que ninguém conferiu
              lote: lote.text.trim().isEmpty ? null : lote.text.trim(),
              validade: validade,
              documento: nota.text.trim().isEmpty ? 'Saldo inicial' : nota.text.trim(),
            );
      } on ArgumentError catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Item salvo, mas o saldo inicial não entrou: ${e.message}. Lance a entrada com o lote e a validade da embalagem.')));
      }
    },
  );
}
