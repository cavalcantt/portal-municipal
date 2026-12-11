import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/bem.dart';
import '../widgets/celular_patrimonio.dart';

/// Painel do patrimônio: quanto o grupo tem, onde está e o que pede atenção.
class PainelPatrimonioTela extends ConsumerWidget {
  const PainelPatrimonioTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Painel do patrimônio', texto: 'O resumo dos bens do grupo: quantos são, quanto custaram e quanto valem hoje.'),
    PassoAjuda(alvo: 'numeros', titulo: 'Números', texto: '"Vale hoje" desconta a depreciação pela vida útil de cada categoria. Toque num número para ver a lista.'),
    PassoAjuda(alvo: 'onde', titulo: 'Onde está o patrimônio', texto: 'O valor de hoje por empresa (CNPJ) e por filial.'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // celular: a versão no padrão do estoque (mesmas regras)
    if (MediaQuery.sizeOf(context).width < Quebra.celular) return const PainelPatrimonioCelular();
    final bens = ref.watch(bensProvider);
    final aCadastrar = ref.watch(bensACadastrarProvider);
    final grupo = ref.watch(empresasGrupoProvider);
    final hoje = ref.watch(hojeProvider);
    final ativos = bens.where((b) => b.ativo).toList();
    final compra = ativos.fold(0.0, (s, b) => s + b.valor);
    final atual = ativos.fold(0.0, (s, b) => s + b.valorAtual(hoje));
    final semPlaqueta = ativos.where((b) => b.situacao == SituacaoBem.semPlaqueta).length;
    final manutencao = ativos.where((b) => b.situacao == SituacaoBem.emManutencao).toList();
    final conferir = ativos.where((b) => b.precisaConferir(hoje)).length;
    final naoAchados = ativos.where((b) => b.naoEncontrado).length;

    Map<String, double> somar(String Function(Bem) chave) {
      final m = <String, double>{};
      for (final b in ativos) {
        m[chave(b)] = (m[chave(b)] ?? 0) + b.valorAtual(hoje);
      }
      return m;
    }

    List<ItemGrafico> barras(Map<String, double> m) {
      final ordem = m.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
      final maior = ordem.isEmpty ? 1.0 : ordem.first.value;
      return [for (final e in ordem.take(8)) ItemGrafico(e.key, maior == 0 ? 0 : e.value / maior, texto: Formato.moedaCurta(e.value))];
    }

    return TelaPadrao(
      titulo: 'Painel do patrimônio',
      subtitulo: 'Bens de todas as empresas e filiais do grupo',
      passos: passos,
      filhos: [
        if (aCadastrar.isNotEmpty)
          DicaSistema(
            texto: 'O Compras recebeu ${Formato.plural(aCadastrar.length, 'bem novo', 'bens novos')}. Cadastre para gerar o número e a plaqueta.',
            acao: 'Cadastrar',
            aoAgir: () => context.go('/patrimonio/plaquetas'),
          )
        else if (semPlaqueta > 0)
          DicaSistema(texto: '${Formato.plural(semPlaqueta, 'bem está', 'bens estão')} sem plaqueta. Imprima e cole.', acao: 'Ver plaquetas', aoAgir: () => context.go('/patrimonio/plaquetas')),
        AlvoAjuda(
          id: 'numeros',
          child: Grade(
            filhos: [
              CartaoIndicador(rotulo: 'Bens ativos', valor: Formato.inteiro(ativos.length), icone: Icons.chair_outlined, detalhe: 'Compra: ${Formato.moedaCurta(compra)}', onTap: () => context.go('/patrimonio/bens')),
              CartaoIndicador(rotulo: 'Vale hoje', valor: Formato.moedaCurta(atual), icone: Icons.trending_down_rounded, detalhe: 'Depreciação: ${Formato.moedaCurta(compra - atual)}'),
              CartaoIndicador(
                rotulo: 'Em manutenção',
                valor: Formato.inteiro(manutencao.length),
                icone: Icons.build_outlined,
                cor: manutencao.isEmpty ? Cores.sucesso : Cores.alerta,
                onTap: () => context.go('/patrimonio/bens'),
              ),
              CartaoIndicador(
                rotulo: 'Para conferir',
                valor: Formato.inteiro(conferir),
                icone: Icons.fact_check_outlined,
                detalhe: naoAchados == 0 ? 'Sem inventário há mais de 1 ano' : Formato.plural(naoAchados, 'não encontrado', 'não encontrados'),
                cor: naoAchados > 0 ? Cores.perigo : Cores.info,
                onTap: () => context.go('/patrimonio/inventario'),
              ),
            ],
          ),
        ),
        AlvoAjuda(
          id: 'onde',
          child: ColunasResponsivas(
            filhos: [
              Secao(titulo: 'Por empresa', subtitulo: 'Valor de hoje', child: BarrasHorizontais(itens: barras(somar((b) => grupo.empresa(b.lugar.empresa)?.nome ?? b.lugar.empresa)), larguraRotulo: 170)),
              Secao(titulo: 'Por filial', subtitulo: 'Valor de hoje', child: BarrasHorizontais(itens: barras(somar((b) => b.lugar.filial)), larguraRotulo: 170)),
            ],
          ),
        ),
        if (manutencao.isNotEmpty)
          Secao(
            titulo: 'Em manutenção',
            child: ListaCartoes<Bem>(
              itens: manutencao,
              cartao: (b) {
                final ida = b.historico.lastWhere((m) => m.tipo == TipoMovimentoBem.manutencao, orElse: () => b.historico.last);
                return CartaoItem(
                  inicio: Icon(Icons.build_outlined, color: Theme.of(context).colorScheme.primary),
                  titulo: '${b.numero} · ${b.descricao}',
                  subtitulo: '${b.lugar.filial} · ${b.lugar.sala}${ida.texto == null ? '' : ' · ${ida.texto}'}',
                  etiquetas: [Etiqueta('há ${Formato.plural(hoje.difference(ida.quando).inDays, 'dia')}', cor: Cores.alerta)],
                  onTap: () => context.go('/patrimonio/bem?n=${b.numero}'),
                );
              },
            ),
          ),
      ],
    );
  }
}
