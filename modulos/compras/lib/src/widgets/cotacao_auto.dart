import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/compras.dart';

/// Cotação automática: pega o que o estoque está pedindo (abaixo do mínimo),
/// monta a cotação e já chama os fornecedores habituais de cada item e os
/// que vendem aquelas categorias. A pessoa só confere e manda.
///
/// Devolve a cotação criada, ou nulo se desistiu ou não havia o que cotar.
Future<Cotacao?> cotarOqueOEstoquePede(BuildContext context, WidgetRef ref) async {
  final cad = ref.read(cadastrosProvider);
  final necessidades = ref.read(necessidadesCompraProvider);
  if (necessidades.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nada abaixo do mínimo: não há o que cotar agora.')));
    return null;
  }

  final itens = [
    for (final n in necessidades)
      if (n.quantidade > 0) (item: n.item, quantidade: n.quantidade),
  ];
  final fornecedores = <String>{
    for (final i in itens) ...?cad.item(i.item)?.fornecedores,
    for (final i in itens)
      for (final f in cad.fornecedores)
        if (f.categorias.contains(cad.item(i.item)?.categoria.prefixo)) f.codigo,
  };

  final confirmou = await mostrarCartaoAcao<bool>(
    context,
    construir: (ctx) {
      final t = Theme.of(ctx).textTheme;
      return ConteudoCartaoAcao(
        ilustracao: const Caixa3D(forma: FormaCaixa3D.esteira, tamanho: 72),
        titulo: 'Cotar o que o estoque pede',
        texto: 'O estoque está pedindo ${Formato.plural(itens.length, 'item', 'itens')}. Vamos pedir preço para ${Formato.plural(fornecedores.length, 'fornecedor', 'fornecedores')}.',
        miolo: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final i in itens.take(6))
              Padding(
                padding: const EdgeInsets.only(bottom: Espaco.xs),
                child: Row(
                  children: [
                    Expanded(child: Text(cad.item(i.item)?.rotulo ?? i.item, style: t.bodyMedium)),
                    Text('${Formato.quantidade(i.quantidade)} ${cad.item(i.item)?.unidade ?? ''}', style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            if (itens.length > 6) Text('e mais ${itens.length - 6}...', style: t.bodySmall),
          ],
        ),
        principal: 'Criar a cotação',
        aoPrincipal: () => Navigator.pop(ctx, true),
        secundario: 'Agora não',
      );
    },
  );
  if (confirmou != true) return null;

  final cotacao = ref.read(cotacoesProvider.notifier).abrir(itens);
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${cotacao.codigo} criada com ${Formato.plural(cotacao.propostas.length, 'fornecedor', 'fornecedores')}. Confira e mande pelo WhatsApp.')));
  }
  return cotacao;
}
