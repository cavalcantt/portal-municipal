import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/servicos.dart';

/// Cria ou edita um kit (composição): nome, valor e os itens com a quantidade
/// que cada serviço consome. Mostra o custo enquanto a pessoa monta.
Future<void> abrirEditorKit(BuildContext context, WidgetRef ref, {KitServico? editar}) {
  final config = ref.read(configuracaoProvider);
  final cad = ref.read(cadastrosProvider);
  final motor = ref.read(motorProvider);
  final nome = TextEditingController(text: editar?.nome);
  final desc = TextEditingController(text: editar?.descricao);
  final preco = TextEditingController(text: editar == null ? '' : Formato.decimal(editar.precoVenda, casas: 2));
  final linhas = <(String, TextEditingController)>[for (final l in editar?.linhas ?? const <LinhaKit>[]) (l.item, TextEditingController(text: Formato.quantidade(l.quantidade)))];
  final codigo = editar?.codigo ?? ref.read(kitsProvider.notifier).proximoCodigo();

  return abrirFormularioSimples(
    context,
    titulo: editar == null ? 'Novo ${config.kit.toLowerCase()}' : 'Editar ${editar.codigo}',
    subtitulo: 'O que cada ${config.servico.toLowerCase()} consome. A baixa tira tudo de uma vez.',
    sucesso: '${config.kit} salvo.',
    campos: (ctx, set) {
      final t = Theme.of(ctx).textTheme;
      final custo = linhas.fold(0.0, (s, l) => s + (numero(l.$2.text) ?? 0) * motor.custoMedio(l.$1));
      final valor = numero(preco.text) ?? 0;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                flex: 3,
                child: TextField(
                  controller: nome,
                  decoration: InputDecoration(labelText: 'Nome', hintText: config.kit),
                ),
              ),
              const SizedBox(width: Espaco.m),
              Expanded(
                flex: 2,
                child: TextField(
                  controller: preco,
                  onChanged: (_) => set(() {}),
                  decoration: const InputDecoration(labelText: 'Valor cobrado (opcional)', prefixText: 'R\$ '),
                ),
              ),
            ],
          ),
          const SizedBox(height: Espaco.g),
          TextField(
            controller: desc,
            decoration: const InputDecoration(labelText: 'Descrição (opcional)'),
          ),
          const SizedBox(height: Espaco.g),
          Text('Itens do kit', style: t.titleMedium),
          const SizedBox(height: Espaco.p),
          for (final (i, l) in linhas.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: Espaco.p),
              child: Row(
                children: [
                  Expanded(child: Text(cad.item(l.$1)?.rotulo ?? l.$1, style: t.bodyMedium)),
                  SizedBox(
                    width: 90,
                    child: TextField(
                      controller: l.$2,
                      onChanged: (_) => set(() {}),
                      decoration: InputDecoration(isDense: true, suffixText: cad.item(l.$1)?.unidade),
                    ),
                  ),
                  SizedBox(
                    width: 96,
                    child: Text(Formato.moeda((numero(l.$2.text) ?? 0) * motor.custoMedio(l.$1)), textAlign: TextAlign.right, style: t.bodySmall),
                  ),
                  IconButton(tooltip: 'Tirar do kit', onPressed: () => set(() => linhas.removeAt(i)), icon: const Icon(Icons.close_rounded, size: 18)),
                ],
              ),
            ),
          Autocomplete<ItemCadastro>(
            displayStringForOption: (i) => i.rotulo,
            optionsBuilder: (v) {
              final ja = {for (final l in linhas) l.$1};
              return cad.itens.where((i) => i.ativo && !ja.contains(i.codigo) && RegrasCadastro.corresponde(i, v.text)).take(10);
            },
            onSelected: (i) => set(() => linhas.add((i.codigo, TextEditingController(text: '1')))),
            fieldViewBuilder: (context, c, f, _) => TextField(
              controller: c,
              focusNode: f,
              decoration: const InputDecoration(labelText: 'Adicionar item (código ou descrição)', prefixIcon: Icon(Icons.add_rounded)),
            ),
          ),
          const SizedBox(height: Espaco.g),
          Row(
            children: [
              Expanded(child: Text('Custo de material', style: t.titleMedium)),
              Text(Formato.moeda(custo), style: t.titleMedium),
            ],
          ),
          if (valor > 0) Text('Material é ${Formato.porcento(custo / valor)} do valor cobrado', style: t.bodySmall),
        ],
      );
    },
    salvar: () => tentar(
      () => ref
          .read(kitsProvider.notifier)
          .salvar(
            KitServico(
              codigo: codigo,
              nome: nome.text.trim(),
              descricao: desc.text.trim().isEmpty ? null : desc.text.trim(),
              precoVenda: numero(preco.text) ?? 0,
              linhas: [for (final l in linhas) (item: l.$1, quantidade: numero(l.$2.text) ?? 0)],
            ),
          ),
    ),
  );
}
