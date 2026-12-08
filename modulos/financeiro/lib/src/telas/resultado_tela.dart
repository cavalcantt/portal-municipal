import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/demo_financeiro.dart';
import '../dados/providers.dart';
import '../dominio/financas.dart';

/// Resultado do mês (DRE gerencial) e a margem de cada plano, com o custo de
/// material que vem do estoque.
class ResultadoTela extends ConsumerWidget {
  const ResultadoTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Resultado do mês', texto: 'Receitas menos custos e despesas do mês, por categoria. É a conta gerencial; a contabilidade continua fazendo a oficial.'),
    PassoAjuda(alvo: 'planos', titulo: 'Margem por plano', texto: 'Quanto cada plano rendeu e quanto custou de material. O custo vem da baixa do kit no estoque, serviço por serviço.'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hoje = ref.watch(hojeProvider);
    final contas = ref.watch(contasProvider);
    final servicos = ref.watch(resumoServicosProvider);
    final t = Theme.of(context).textTheme;
    final inicio = DateTime(hoje.year, hoje.month);
    final fim = DateTime(hoje.year, hoje.month + 1);
    bool doMes(Conta c) => !c.vencimento.isBefore(inicio) && c.vencimento.isBefore(fim);

    final porCategoria = <CategoriaFinanceira, double>{
      CategoriaFinanceira.planos: carteiraPlanosDemo.contratos * carteiraPlanosDemo.mensalidadeMedia * carteiraPlanosDemo.adimplencia,
    };
    for (final c in contas.where(doMes)) {
      porCategoria[c.categoria] = (porCategoria[c.categoria] ?? 0) + c.valor;
    }
    final material = servicos.fold(0.0, (s, x) => s + x.custoMaterial);
    final receitas = [for (final c in CategoriaFinanceira.values) if (c.tipo == TipoConta.receber) (c, porCategoria[c] ?? 0)];
    final despesas = [for (final c in CategoriaFinanceira.values) if (c.tipo == TipoConta.pagar) (c, porCategoria[c] ?? 0)];
    final totalRec = receitas.fold(0.0, (s, e) => s + e.$2);
    final totalDesp = despesas.fold(0.0, (s, e) => s + e.$2);
    final resultado = totalRec - totalDesp;

    Widget linha(String rotulo, double valor, {bool forte = false, Color? cor}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(rotulo, style: forte ? t.titleMedium : t.bodyMedium)),
          Text(Formato.moeda(valor, casas: 0), style: (forte ? t.titleMedium : t.bodyMedium)?.copyWith(color: cor)),
        ],
      ),
    );

    return TelaPadrao(
      titulo: 'Resultado do mês',
      subtitulo: 'Receitas, custos e margem por plano',
      passos: passos,
      filhos: [
        Grade(
          maxColunas: 3,
          larguraMinima: 220,
          filhos: [
            CartaoIndicador(rotulo: 'Receitas', valor: Formato.moedaCurta(totalRec), icone: Icons.south_west_rounded, cor: Cores.sucesso),
            CartaoIndicador(rotulo: 'Custos e despesas', valor: Formato.moedaCurta(totalDesp), icone: Icons.north_east_rounded, cor: Cores.perigo),
            CartaoIndicador(
              rotulo: 'Resultado',
              valor: Formato.moedaCurta(resultado),
              icone: Icons.insights_rounded,
              cor: resultado >= 0 ? Cores.sucesso : Cores.perigo,
              detalhe: totalRec == 0 ? null : 'Margem de ${Formato.porcento(resultado / totalRec)}',
            ),
          ],
        ),
        ColunasResponsivas(
          filhos: [
            Secao(
              titulo: 'Demonstrativo do mês',
              subtitulo: '${Formato.data(inicio)} a ${Formato.data(fim.subtract(const Duration(days: 1)))}',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final e in receitas) linha(e.$1.rotulo, e.$2),
                  linha('Total de receitas', totalRec, forte: true, cor: Cores.sucesso),
                  const Divider(),
                  for (final e in despesas) linha(e.$1.rotulo, -e.$2),
                  linha('Total de custos e despesas', -totalDesp, forte: true, cor: Cores.perigo),
                  const Divider(),
                  linha('Resultado', resultado, forte: true, cor: resultado >= 0 ? Cores.sucesso : Cores.perigo),
                ],
              ),
            ),
            AlvoAjuda(
              id: 'planos',
              child: Secao(
                titulo: 'Margem por plano',
                subtitulo: servicos.isEmpty ? 'Ligue o módulo de Estoque para ver o custo de material' : 'Material de ${Formato.moeda(material, casas: 0)} nos serviços dos últimos 30 dias',
                child: servicos.isEmpty
                    ? const EstadoVazio(titulo: 'Sem dados do estoque', texto: 'O custo de cada serviço vem da baixa do kit no estoque.', icone: Icons.link_off_rounded)
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (final s in servicos) ...[
                            Row(
                              children: [
                                Expanded(child: Text('${s.plano} · ${Formato.plural(s.quantidade, 'serviço', 'serviços')}', style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600))),
                                Text(s.receita == 0 ? '-' : Formato.porcento(1 - s.custoMaterial / s.receita), style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                              ],
                            ),
                            Text('Valor ${Formato.moeda(s.receita, casas: 0)} · material ${Formato.moeda(s.custoMaterial, casas: 0)}', style: t.bodySmall),
                            const SizedBox(height: 6),
                            BarraProgresso(valor: s.receita == 0 ? 0 : 1 - s.custoMaterial / s.receita, cor: Cores.sucesso),
                            const SizedBox(height: Espaco.m),
                          ],
                        ],
                      ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
