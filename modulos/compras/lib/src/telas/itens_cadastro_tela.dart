import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

/// Cadastro de itens: tudo o que a empresa compra, cada um com código e
/// descrição padronizada. O código sai sozinho pela categoria.
class ItensCadastroTela extends ConsumerStatefulWidget {
  const ItensCadastroTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Cadastro de itens', texto: 'O catálogo único da empresa. Estoque, Compras e Financeiro usam o mesmo cadastro, então cada item existe uma vez só.'),
    PassoAjuda(
      alvo: 'novo',
      titulo: 'Item novo',
      texto: 'Escolha a categoria e o sistema dá o próximo código (URN-007, TAN-008). A descrição é padronizada e, se já existir um item parecido, o sistema avisa antes de duplicar.',
    ),
    PassoAjuda(alvo: 'lista', titulo: 'Busca', texto: 'Ache pelo código, pela descrição ou pelo código de barras. Na grade, dá para exportar o catálogo para planilha.'),
  ];

  @override
  ConsumerState<ItensCadastroTela> createState() => _ItensCadastroTelaState();
}

class _ItensCadastroTelaState extends ConsumerState<ItensCadastroTela> {
  String _busca = '';
  Map<String, Set<String>> _sel = const {};

  @override
  Widget build(BuildContext context) {
    final cad = ref.watch(cadastrosProvider);
    final cats = _sel['Categoria'] ?? const {};
    final controles = _sel['Controle'] ?? const {};
    final itens = [
      for (final i in cad.itens)
        if (RegrasCadastro.corresponde(i, _busca) && (cats.isEmpty || cats.contains(i.categoria.nome)) && (controles.isEmpty || controles.contains(i.controle.rotulo))) i,
    ];
    return TelaPadrao(
      titulo: 'Cadastro de itens',
      subtitulo: '${Formato.plural(cad.itens.length, 'item', 'itens')} em ${Formato.plural(cad.categorias.length, 'categoria')} · todo item com código e descrição',
      passos: ItensCadastroTela.passos,
      filhos: [
        Grade(
          maxColunas: 5,
          larguraMinima: 180,
          filhos: [
            for (final c in cad.categorias.take(5))
              CartaoIndicador(rotulo: c.nome, valor: Formato.inteiro(cad.itens.where((i) => i.categoria == c).length), icone: c.icone, detalhe: 'Prefixo ${c.prefixo}'),
          ],
        ),
        AlvoAjuda(
          id: 'lista',
          child: VisaoDados<ItemCadastro>(
            filtros: (seletor) => BarraFiltros(
              dica: 'Buscar por código, descrição ou código de barras',
              aoBuscar: (v) => setState(() => _busca = v),
              grupos: [
                GrupoFiltro('Categoria', [for (final c in cad.categorias) c.nome]),
                GrupoFiltro('Controle', [for (final c in ControleItem.values) c.rotulo]),
              ],
              selecionados: _sel,
              aoMudarSelecionados: (v) => setState(() => _sel = v),
              direita: seletor,
            ),
            acoes: [
              AlvoAjuda(
                id: 'novo',
                child: FilledButton.icon(onPressed: () => abrirFormularioItem(context, ref), icon: const Icon(Icons.add_rounded, size: 18), label: const Text('Novo item')),
              ),
            ],
            titulo: 'Catálogo',
            itens: itens,
            chaveItem: (i) => i.codigo,
            rotuloContagem: 'itens',
            aoTocarItem: (i) => abrirFormularioItem(context, ref, editar: i),
            colunas: [
              ColunaGrade(chave: 'codigo', titulo: 'Código', texto: (i) => i.codigo, largura: 100),
              ColunaGrade(chave: 'descricao', titulo: 'Descrição', texto: (i) => i.descricao, largura: 320),
              ColunaGrade(chave: 'categoria', titulo: 'Categoria', texto: (i) => i.categoria.nome, largura: 180, agrupavel: true),
              ColunaGrade(chave: 'unidade', titulo: 'Un.', texto: (i) => i.unidade, largura: 60),
              ColunaGrade(chave: 'controle', titulo: 'Controle', texto: (i) => i.controle.rotulo, largura: 150, agrupavel: true),
              ColunaGrade(
                chave: 'custo',
                titulo: 'Última compra',
                texto: (_) => '',
                numero: (i) => i.custoReferencia,
                formatarNumero: (v) => Formato.moeda(v),
                largura: 130,
                agregacaoPadrao: TipoAgregacao.media,
              ),
              ColunaGrade(chave: 'min', titulo: 'Mínimo', texto: (_) => '', numero: (i) => i.minimo, largura: 90, agregacaoPadrao: TipoAgregacao.nenhuma),
              ColunaGrade(chave: 'max', titulo: 'Máximo', texto: (_) => '', numero: (i) => i.maximo, largura: 90, agregacaoPadrao: TipoAgregacao.nenhuma),
              ColunaGrade(chave: 'forn', titulo: 'Fornecedores', texto: (i) => [for (final f in i.fornecedores) cad.fornecedor(f)?.nomeFantasia ?? f].join(', '), largura: 240),
            ],
            construtorCartoes: (context, lista) => ListaCartoes<ItemCadastro>(
              itens: lista,
              vazio: const EstadoVazio(titulo: 'Nenhum item', texto: 'Mude a busca ou cadastre o item.'),
              cartao: (i) => CartaoItem(
                inicio: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: Theme.of(context).colorScheme.primary.withValues(alpha: .1), borderRadius: BorderRadius.circular(Raio.m)),
                  child: Icon(i.categoria.icone, color: Theme.of(context).colorScheme.primary),
                ),
                titulo: i.rotulo,
                subtitulo:
                    '${i.categoria.nome} · ${i.unidade} · mínimo ${Formato.quantidade(i.minimo)} · máximo ${Formato.quantidade(i.maximo)} · ${[for (final f in i.fornecedores) cad.fornecedor(f)?.nomeFantasia ?? f].join(', ')}',
                etiquetas: [
                  if (i.controle != ControleItem.quantidade) Etiqueta(i.controle.rotulo, cor: Cores.textoSuave),
                  if (!i.ativo) const Etiqueta('Inativo', cor: Cores.textoFraco),
                ],
                direita: Text(Formato.moeda(i.custoReferencia), style: Theme.of(context).textTheme.titleMedium),
                onTap: () => abrirFormularioItem(context, ref, editar: i),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
