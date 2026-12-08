import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/apoio_aluno_demo.dart';
import '../dominio/apoio_aluno.dart';
import '../widgets/colunas_grade_extra.dart';

/// 026 · Alimentação escolar: cardápios PNAE por faixa etária, estoque por escola e alergias.
class AlimentacaoTela extends ConsumerStatefulWidget {
  const AlimentacaoTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Alimentação escolar e PNAE',
      texto: 'Gerencie os cardápios nutricionais por faixa etária, saldos de estoque por escola e restrições alimentares dos alunos.',
    ),
    PassoAjuda(alvo: 'modo', titulo: 'Cardápios, Estoque e Alergias', texto: 'Alterne na cápsula fluida 3D entre a tabela semanal, despensas por unidade e alertas de alergia alimentar.'),
    PassoAjuda(alvo: 'lista', titulo: 'Reposição e alertas', texto: 'Itens com saldo baixo ou perto do vencimento pulsam em destaque para reposição imediata.'),
  ];

  @override
  ConsumerState<AlimentacaoTela> createState() => _AlimentacaoTelaState();
}

class _AlimentacaoTelaState extends ConsumerState<AlimentacaoTela> {
  int _aba = 0;
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final dados = ref.watch(alimentacaoProvider);
    final q = _busca.trim().toLowerCase();

    final criticos = dados.estoque.where((e) => e.abaixoMinimo || e.pertoVencer).length;
    final agrFam = dados.cardapios.where((c) => c.agriculturaFamiliar).length;

    return TelaPadrao(
      titulo: 'Alimentação escolar (Merenda PNAE)',
      subtitulo: 'Cardápios por faixa etária, estoque por escola e segurança contra alergias',
      passos: AlimentacaoTela.passos,
      filhos: [
        Grade(
          filhos: [
            CartaoIndicador(rotulo: 'Cardápios ativos', valor: '${dados.cardapios.length}', detalhe: '$agrFam com agricultura familiar', icone: Icons.restaurant_menu_rounded, cor: Cores.sucesso),
            CartaoIndicador(rotulo: 'Alertas na despensa', valor: '$criticos', detalhe: 'saldo baixo ou vencimento', icone: Icons.inventory_2_outlined, cor: criticos > 0 ? Cores.perigo : Cores.sucesso),
            CartaoIndicador(rotulo: 'Alergias monitoradas', valor: '${dados.restricoes.length}', detalhe: 'cardápio substituto ativo', icone: Icons.no_food_outlined, cor: Cores.alerta),
            const CartaoIndicador(rotulo: 'Cota PNAE Rural', valor: '75%', variacao: '↑ meta FNDE 30%', detalhe: 'acima do mínimo legal', icone: Icons.eco_outlined, cor: Cores.sucesso),
          ],
        ),
        BlocoLeituraIA(
          resumo: '${criticos == 1 ? 'Existe' : 'Existem'} ${Formato.plural(criticos, 'item')} na despensa abaixo do estoque mínimo ou próximos ao vencimento (ex.: Leite Integral na Creche São Francisco). '
              'Todos os ${dados.restricoes.length} alunos com restrição possuem cardápio alternativo vinculado.',
          nivel: criticos > 0 ? NivelLeituraIA.alto : NivelLeituraIA.baixo,
        ),
        AlvoAjuda(
          id: 'modo',
          child: SeletorCapsulaFluida<int>(
            valorSelecionado: _aba,
            corDestaque: Cores.sucesso,
            itens: [
              ItemCapsula(valor: 0, rotulo: 'Cardápios', icone: Icons.restaurant_outlined, badge: '${dados.cardapios.length}'),
              ItemCapsula(valor: 1, rotulo: 'Estoque por Escola', icone: Icons.kitchen_outlined, badge: '$criticos'),
              ItemCapsula(valor: 2, rotulo: 'Alergias', icone: Icons.health_and_safety_outlined, badge: '${dados.restricoes.length}'),
            ],
            aoMudar: (v) => setState(() => _aba = v),
          ),
        ),
        BarraFiltros(
          dica: 'Buscar prato, escola, insumo ou aluno alérgico',
          aoBuscar: (v) => setState(() => _busca = v),
          aoExportarExcel: () => _exportar(context, dados.estoque),
          aoExportarPdf: () => _exportar(context, dados.estoque),
        ),
        AlvoAjuda(
          id: 'lista',
          child: _aba == 0
              ? ListaCartoes<CardapioMerenda>(
                  itens: [
                    for (final c in dados.cardapios)
                      if (q.isEmpty || c.pratoPrincipal.toLowerCase().contains(q) || c.faixaEtaria.toLowerCase().contains(q)) c,
                  ],
                  cartao: (c) => CartaoItem(
                    inicio: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(color: Cores.sucessoSuave, borderRadius: BorderRadius.circular(Raio.m)),
                      child: const Icon(Icons.lunch_dining_outlined, color: Cores.sucesso),
                    ),
                    titulo: '${c.diaSemana} · ${c.pratoPrincipal}',
                    subtitulo: '${c.faixaEtaria} · Acompanhamento: ${c.acompanhamento} · ${c.nutricionistaCrn}',
                    etiquetas: [
                      Etiqueta('${c.kcal} kcal', cor: Cores.info),
                      if (c.agriculturaFamiliar) const Etiqueta('Agricultura familiar', cor: Cores.sucesso, icone: Icons.eco_outlined),
                      for (final al in c.alergenos) Etiqueta('Contém: $al', cor: Cores.alerta),
                    ],
                  ),
                )
              : _aba == 1
                  ? VisaoDados<ItemEstoqueMerenda>(
                      titulo: 'Despensas e Estoque de Merenda (PNAE)',
                      itens: [
                        for (final e in dados.estoque)
                          if (q.isEmpty || e.nome.toLowerCase().contains(q) || e.escolaNome.toLowerCase().contains(q)) e,
                      ],
                      colunas: colunasMerenda(),
                      chaveItem: (e) => e.id,
                      construtorCartoes: (context, itens) => ListaCartoes<ItemEstoqueMerenda>(
                        itens: itens,
                        cartao: (e) => CartaoItem(
                          inicio: Medidor3D(
                            valor: e.fracaoEstoque,
                            rotulo: '',
                            cor: e.abaixoMinimo ? Cores.perigo : Cores.sucesso,
                            tamanho: 54,
                          ),
                          titulo: '${e.nome} · ${e.escolaNome}',
                          subtitulo: 'Lote ${e.lote} · Saldo: ${e.saldo.toInt()} ${e.unidade} (mín. ${e.minimo.toInt()}) · Validade em ${e.validadeDias} dias',
                          alerta: e.abaixoMinimo
                              ? (texto: 'Abaixo do mínimo', cor: Cores.perigo)
                              : (e.pertoVencer ? (texto: 'Vence em ${e.validadeDias}d', cor: Cores.alerta) : null),
                          explicacaoAlerta: 'Estoque insuficiente para a semana ou próximo da data de validade.',
                          direita: e.abaixoMinimo
                              ? FilledButton(
                                  onPressed: () => ref.read(alimentacaoProvider.notifier).reporEstoque(e.id),
                                  child: const Text('Repor'),
                                )
                              : const Etiqueta('Em dia', cor: Cores.sucesso),
                        ),
                      ),
                    )
                  : ListaCartoes<RestricaoAlimentarAluno>(
                      itens: [
                        for (final r in dados.restricoes)
                          if (q.isEmpty || r.alunoNome.toLowerCase().contains(q) || r.alergia.toLowerCase().contains(q)) r,
                      ],
                      cartao: (r) => CartaoItem(
                        inicio: const CircleAvatar(backgroundColor: Cores.perigoSuave, child: Icon(Icons.warning_amber_rounded, color: Cores.perigo)),
                        titulo: '${r.alunoNome} · ${r.alergia}',
                        subtitulo: '${r.escolaNome} (${r.turma})\nAlternativa segura: ${r.cardapioAlternativo}',
                        alerta: (texto: r.gravidade, cor: Cores.perigo),
                        explicacaoAlerta: 'Cozinha e nutricionista devem preparar a porção separada e identificada com etiqueta.',
                      ),
                    ),
        ),
      ],
    );
  }

  void _exportar(BuildContext context, List<ItemEstoqueMerenda> itens) {
    mostrarPreviaExportacaoModal(
      context,
      titulo: 'Relatório PNAE · Merenda e Despensas',
      subtitulo: '${itens.length} itens monitorados',
      colunas: const ['Código', 'Item', 'Escola', 'Saldo', 'Validade'],
      linhas: [
        for (final i in itens) [i.codigo, i.nome, i.escolaNome, '${i.saldo.toInt()} ${i.unidade}', '${i.validadeDias} dias'],
      ],
    );
  }
}
