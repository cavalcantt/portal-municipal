import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/compras.dart';

/// Fornecedores: quem vende, o que vende, prazo, pontualidade e quanto já se
/// comprou de cada um.
class FornecedoresTela extends ConsumerStatefulWidget {
  const FornecedoresTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Fornecedores', texto: 'Quem vende para a empresa, com CNPJ conferido, categorias que atende, prazo de entrega e pontualidade.'),
    PassoAjuda(alvo: 'lista', titulo: 'Pontualidade', texto: 'A barra mostra a fração das entregas que chegaram no prazo. "Entrega atrasada" aparece quando há pedido dele vencido.'),
    PassoAjuda(alvo: 'novo', titulo: 'Novo fornecedor', texto: 'O CNPJ é conferido pelos dígitos. Fornecedor repetido não entra.'),
  ];

  @override
  ConsumerState<FornecedoresTela> createState() => _FornecedoresTelaState();
}

class _FornecedoresTelaState extends ConsumerState<FornecedoresTela> {
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final cad = ref.watch(cadastrosProvider);
    final pedidos = ref.watch(pedidosProvider);
    final hoje = ref.watch(hojeProvider);
    final q = RegrasCadastro.normalizar(_busca.trim());
    final lista = [
      for (final f in cad.fornecedores)
        if (q.isEmpty || RegrasCadastro.normalizar('${f.rotulo} ${f.razaoSocial} ${f.cnpj} ${f.cidade}').contains(q)) f,
    ];
    double comprado(String f) => pedidos.where((p) => p.fornecedor == f && p.etapa == EtapaPedido.recebido).fold(0, (s, p) => s + p.total);

    return TelaPadrao(
      titulo: 'Fornecedores',
      subtitulo: '${Formato.plural(cad.fornecedores.length, 'fornecedor', 'fornecedores')} com CNPJ conferido',
      passos: FornecedoresTela.passos,
      filhos: [
        BarraFiltros(dica: 'Buscar nome, CNPJ ou cidade', aoBuscar: (v) => setState(() => _busca = v)),
        BarraAcoesLista(
          acoes: [
            AlvoAjuda(
              id: 'novo',
              child: FilledButton.icon(onPressed: () => _novo(context), icon: const Icon(Icons.add_business_outlined, size: 18), label: const Text('Novo fornecedor')),
            ),
          ],
        ),
        AlvoAjuda(
          id: 'lista',
          child: ListaCartoes<Fornecedor>(
            itens: lista,
            cartao: (f) {
              final atrasado = pedidos.any((p) => p.fornecedor == f.codigo && p.atrasado(hoje));
              final cor = f.pontualidade >= .9
                  ? Cores.sucesso
                  : f.pontualidade >= .8
                  ? Cores.alerta
                  : Cores.perigo;
              return CartaoItem(
                inicio: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary.withValues(alpha: .1), borderRadius: BorderRadius.circular(Raio.m)),
                  child: Text(
                    f.nomeFantasia.substring(0, 1),
                    style: TextStyle(fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.primary),
                  ),
                ),
                titulo: f.rotulo,
                subtitulo: '${f.razaoSocial} · CNPJ ${f.cnpj} · ${f.cidade}${f.contato == null ? '' : ' · ${f.contato}'}${f.telefone == null ? '' : ' ${f.telefone}'}',
                alerta: atrasado ? (texto: 'Entrega atrasada', cor: Cores.perigo) : null,
                explicacaoAlerta: 'Há pedido deste fornecedor com a previsão de entrega vencida.',
                etiquetas: [for (final c in f.categorias.take(3)) Etiqueta(cad.categorias.where((x) => x.prefixo == c).firstOrNull?.nome ?? c, cor: Cores.textoSuave)],
                detalhe: Padding(
                  padding: const EdgeInsets.only(top: Espaco.p),
                  child: Row(
                    children: [
                      Text('No prazo ${Formato.porcento(f.pontualidade, casas: 0)}', style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(width: Espaco.m),
                      Expanded(
                        child: BarraProgresso(valor: f.pontualidade, cor: cor, altura: 6),
                      ),
                    ],
                  ),
                ),
                direita: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(Formato.moeda(comprado(f.codigo), casas: 0), style: Theme.of(context).textTheme.titleMedium),
                    Text('em 60 dias · entrega em ${f.prazoEntregaDias} d', style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _novo(BuildContext context) {
    final cad = ref.read(cadastrosProvider);
    final razao = TextEditingController();
    final fantasia = TextEditingController();
    final cnpj = TextEditingController();
    final cidade = TextEditingController(text: 'Araçatuba / SP');
    final prazo = TextEditingController(text: '3');
    var categorias = <String>{};
    mostrarModal<void>(
      context,
      titulo: 'Novo fornecedor',
      subtitulo: 'O CNPJ é conferido antes de salvar',
      conteudo: (ctx) => StatefulBuilder(
        builder: (ctx, set) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: cnpj,
              decoration: const InputDecoration(labelText: 'CNPJ', hintText: '00.000.000/0000-00'),
            ),
            const SizedBox(height: Espaco.g),
            TextField(
              controller: razao,
              decoration: const InputDecoration(labelText: 'Razão social'),
            ),
            const SizedBox(height: Espaco.g),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: fantasia,
                    decoration: const InputDecoration(labelText: 'Nome fantasia'),
                  ),
                ),
                const SizedBox(width: Espaco.m),
                Expanded(
                  child: TextField(
                    controller: cidade,
                    decoration: const InputDecoration(labelText: 'Cidade / UF'),
                  ),
                ),
                const SizedBox(width: Espaco.m),
                SizedBox(
                  width: 140,
                  child: TextField(
                    controller: prazo,
                    decoration: const InputDecoration(labelText: 'Prazo (dias)'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: Espaco.g),
            CampoMultiSelecao(
              rotulo: 'O que fornece',
              opcoes: [for (final c in cad.categorias) c.nome],
              selecionadas: {
                for (final c in cad.categorias)
                  if (categorias.contains(c.prefixo)) c.nome,
              },
              aoMudar: (v) => set(
                () => categorias = {
                  for (final c in cad.categorias)
                    if (v.contains(c.nome)) c.prefixo,
                },
              ),
            ),
          ],
        ),
      ),
      acoes: (ctx) => [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
        FilledButton(
          onPressed: () {
            try {
              final n = ref.read(cadastrosProvider.notifier);
              n.cadastrarFornecedor(
                Fornecedor(
                  codigo: n.proximoCodigoFornecedor(),
                  razaoSocial: razao.text.trim(),
                  nomeFantasia: fantasia.text.trim().isEmpty ? razao.text.trim() : fantasia.text.trim(),
                  cnpj: cnpj.text.trim(),
                  cidade: cidade.text.trim(),
                  categorias: categorias,
                  prazoEntregaDias: int.tryParse(prazo.text) ?? 3,
                  pontualidade: 1,
                ),
              );
              Navigator.pop(ctx);
            } on ArgumentError catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${e.message}')));
            }
          },
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
