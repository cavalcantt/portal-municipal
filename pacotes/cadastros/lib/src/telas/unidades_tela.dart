import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/modelos.dart';
import 'formulario.dart';

/// Unidades de medida: un, cx, L, kg. "Fracionada" aceita quantidade quebrada.
class UnidadesTela extends ConsumerWidget {
  const UnidadesTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Unidades de medida', texto: 'Como cada item é contado. A sigla aparece em todo lugar: saldo, pedido, nota.'),
    PassoAjuda(alvo: 'lista', titulo: 'Fracionada', texto: 'Unidade fracionada aceita 1,5 (litro, quilo). As outras só aceitam número inteiro.'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cad = ref.watch(cadastrosProvider);
    return TelaPadrao(
      titulo: 'Unidades de medida',
      subtitulo: Formato.plural(cad.unidades.length, 'unidade'),
      passos: passos,
      filhos: [
        BarraAcoesLista(
          acoes: [FilledButton.icon(onPressed: () => abrirUnidade(context, ref), icon: const Icon(Icons.add_rounded, size: 18), label: const Text('Nova unidade'))],
        ),
        AlvoAjuda(
          id: 'lista',
          child: ListaCartoes<UnidadeMedida>(
            itens: cad.unidades,
            cartao: (u) => CartaoItem(
              inicio: Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary.withValues(alpha: .1), borderRadius: BorderRadius.circular(Raio.m)),
                child: Text(
                  u.sigla,
                  style: TextStyle(fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.primary),
                ),
              ),
              titulo: u.nome,
              subtitulo: '${Formato.plural(cad.itens.where((i) => i.unidade == u.sigla).length, 'item usa', 'itens usam')} · ${u.fracionada ? 'aceita quantidade quebrada' : 'só número inteiro'}',
              etiquetas: [if (!u.ativo) const Etiqueta('Inativa', cor: Cores.textoFraco)],
              onTap: () => abrirUnidade(context, ref, editar: u),
            ),
          ),
        ),
      ],
    );
  }
}

Future<void> abrirUnidade(BuildContext context, WidgetRef ref, {UnidadeMedida? editar}) {
  final sigla = TextEditingController(text: editar?.sigla);
  final nome = TextEditingController(text: editar?.nome);
  var frac = editar?.fracionada ?? false;
  var ativo = editar?.ativo ?? true;
  return abrirFormularioSimples(
    context,
    titulo: editar == null ? 'Nova unidade' : 'Editar ${editar.sigla}',
    sucesso: 'Unidade salva.',
    campos: (ctx, set) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            SizedBox(
              width: 140,
              child: TextField(
                controller: sigla,
                enabled: editar == null,
                decoration: const InputDecoration(labelText: 'Sigla', hintText: 'cx'),
              ),
            ),
            const SizedBox(width: Espaco.m),
            Expanded(
              child: TextField(
                controller: nome,
                decoration: const InputDecoration(labelText: 'Nome', hintText: 'Caixa'),
              ),
            ),
          ],
        ),
        SwitchListTile(contentPadding: EdgeInsets.zero, value: frac, onChanged: (v) => set(() => frac = v), title: const Text('Aceita quantidade quebrada (1,5)')),
        if (editar != null) InterruptorAtivo(ativo: ativo, aoMudar: (v) => set(() => ativo = v)),
      ],
    ),
    salvar: () => tentar(
      () => ref
          .read(cadastrosProvider.notifier)
          .salvarUnidade(
            UnidadeMedida(sigla: sigla.text, nome: nome.text, fracionada: frac, ativo: ativo),
            nova: editar == null,
          ),
    ),
  );
}
