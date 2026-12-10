import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/bem.dart';
import '../widgets/formularios_bem.dart';
import '../widgets/plaqueta.dart';

/// O caminho do bem novo: chegou pelo Compras → cadastrar → imprimir a
/// plaqueta → colar no bem.
class PlaquetasTela extends ConsumerWidget {
  const PlaquetasTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Plaquetas', texto: 'Onde o bem novo ganha número e plaqueta.'),
    PassoAjuda(
      alvo: 'compras',
      titulo: 'Chegou pelo Compras',
      texto: 'Quando o Compras recebe um item de categoria patrimonial (ex.: ar-condicionado, cadeira), cada unidade aparece aqui já com o valor, a nota e o pedido. Falta só dizer onde fica.',
    ),
    PassoAjuda(alvo: 'imprimir', titulo: 'Imprimir e colar', texto: 'As plaquetas dos bens sem plaqueta. Imprima esta página, cole cada uma no bem e toque em "Colada".'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final aCadastrar = ref.watch(bensACadastrarProvider);
    final cad = ref.watch(cadastrosProvider);
    final org = ref.watch(organizacaoProvider);
    final semPlaqueta = [for (final b in ref.watch(bensProvider)) if (b.situacao == SituacaoBem.semPlaqueta) b];

    return TelaPadrao(
      titulo: 'Plaquetas',
      subtitulo: 'Bens novos: cadastrar, imprimir a plaqueta e colar',
      passos: passos,
      filhos: [
        AlvoAjuda(
          id: 'compras',
          child: Secao(
            titulo: 'Chegaram pelo Compras',
            subtitulo: aCadastrar.isEmpty ? 'Nada esperando cadastro' : Formato.plural(aCadastrar.length, 'unidade para cadastrar', 'unidades para cadastrar'),
            child: aCadastrar.isEmpty
                ? const EstadoVazio(
                    titulo: 'Tudo cadastrado',
                    texto: 'Quando o Compras receber um bem durável (categoria marcada como patrimonial), ele aparece aqui.',
                    icone: Icons.inventory_2_outlined,
                  )
                : ListaCartoes<BemACadastrar>(
                    itens: aCadastrar,
                    cartao: (a) => CartaoItem(
                      inicio: Icon(Icons.local_shipping_outlined, color: Theme.of(context).colorScheme.primary),
                      titulo: a.descricao,
                      subtitulo: '${a.pedido} · ${cad.fornecedor(a.fornecedor)?.nomeFantasia ?? a.fornecedor} · ${a.notaFiscal} · chegou ${Formato.data(a.chegouEm)}',
                      etiquetas: [Etiqueta(Formato.moeda(a.valor), cor: Cores.textoSuave)],
                      direita: FilledButton(onPressed: () => abrirCadastroBem(context, ref, origem: a), child: const Text('Cadastrar')),
                    ),
                  ),
          ),
        ),
        AlvoAjuda(
          id: 'imprimir',
          child: Secao(
            titulo: 'Para imprimir e colar',
            subtitulo: semPlaqueta.isEmpty ? 'Todos os bens já têm plaqueta' : Formato.plural(semPlaqueta.length, 'plaqueta', 'plaquetas'),
            child: semPlaqueta.isEmpty
                ? const EstadoVazio(titulo: 'Nenhuma plaqueta pendente', texto: 'Todo bem cadastrado já está com a plaqueta colada.', icone: Icons.qr_code_2_rounded)
                : Wrap(
                    spacing: Espaco.g,
                    runSpacing: Espaco.g,
                    children: [
                      for (final b in semPlaqueta)
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Plaqueta(bem: b, organizacao: org.nome),
                            const SizedBox(height: Espaco.p),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                TextButton(onPressed: () => context.go('/patrimonio/bem?n=${b.numero}'), child: const Text('Ficha')),
                                const SizedBox(width: Espaco.p),
                                FilledButton.tonal(
                                  onPressed: () {
                                    ref.read(bensProvider.notifier).colarPlaqueta(b.numero);
                                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${b.numero} em uso.')));
                                  },
                                  child: const Text('Colada'),
                                ),
                              ],
                            ),
                          ],
                        ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}
