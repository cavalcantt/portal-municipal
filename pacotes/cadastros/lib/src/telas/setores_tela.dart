import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/modelos.dart';
import 'formulario.dart';

/// Setores (centros de custo): quem pede material e para onde vai o gasto.
/// Na prefeitura, as secretarias e unidades; na empresa, os departamentos.
class SetoresTela extends ConsumerWidget {
  const SetoresTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Setores e centros de custo', texto: 'Quem recebe o material na saída e para onde o gasto é lançado. É assim que se sabe quanto cada setor consome.'),
    PassoAjuda(alvo: 'lista', titulo: 'Responsável', texto: 'O responsável aprova as requisições do setor.'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cad = ref.watch(cadastrosProvider);
    return TelaPadrao(
      titulo: 'Setores e centros de custo',
      subtitulo: Formato.plural(cad.setores.length, 'setor', 'setores'),
      passos: passos,
      filhos: [
        BarraAcoesLista(
          acoes: [FilledButton.icon(onPressed: () => abrirSetor(context, ref), icon: const Icon(Icons.add_rounded, size: 18), label: const Text('Novo setor'))],
        ),
        AlvoAjuda(
          id: 'lista',
          child: ListaCartoes<Setor>(
            itens: cad.setores,
            cartao: (s) => CartaoItem(
              inicio: Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary.withValues(alpha: .1), borderRadius: BorderRadius.circular(Raio.m)),
                child: Text(
                  s.codigo,
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: Theme.of(context).colorScheme.primary),
                ),
              ),
              titulo: s.nome,
              subtitulo: s.responsavel == null ? 'Sem responsável' : 'Responsável: ${s.responsavel}',
              etiquetas: [if (!s.ativo) const Etiqueta('Inativo', cor: Cores.textoFraco)],
              onTap: () => abrirSetor(context, ref, editar: s),
            ),
          ),
        ),
      ],
    );
  }
}

Future<void> abrirSetor(BuildContext context, WidgetRef ref, {Setor? editar}) {
  final codigo = TextEditingController(text: editar?.codigo);
  final nome = TextEditingController(text: editar?.nome);
  final resp = TextEditingController(text: editar?.responsavel);
  var ativo = editar?.ativo ?? true;
  return abrirFormularioSimples(
    context,
    titulo: editar == null ? 'Novo setor' : 'Editar ${editar.codigo}',
    sucesso: 'Setor salvo.',
    campos: (ctx, set) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            SizedBox(
              width: 140,
              child: TextField(
                controller: codigo,
                enabled: editar == null,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(labelText: 'Código', hintText: 'ADM'),
              ),
            ),
            const SizedBox(width: Espaco.m),
            Expanded(
              child: TextField(
                controller: nome,
                decoration: const InputDecoration(labelText: 'Nome', hintText: 'Administrativo'),
              ),
            ),
          ],
        ),
        const SizedBox(height: Espaco.g),
        TextField(
          controller: resp,
          decoration: const InputDecoration(labelText: 'Responsável (opcional)'),
        ),
        if (editar != null) InterruptorAtivo(ativo: ativo, aoMudar: (v) => set(() => ativo = v)),
      ],
    ),
    salvar: () => tentar(
      () => ref
          .read(cadastrosProvider.notifier)
          .salvarSetor(
            Setor(codigo: codigo.text, nome: nome.text, responsavel: resp.text.trim().isEmpty ? null : resp.text.trim(), ativo: ativo),
            nova: editar == null,
          ),
    ),
  );
}
