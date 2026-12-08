import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/financas.dart';

/// Painel financeiro: saldo, o que vence hoje, a próxima quinzena do caixa e
/// a inadimplência dos planos.
class PainelFinanceiroTela extends ConsumerWidget {
  const PainelFinanceiroTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Painel financeiro', texto: 'O saldo de hoje, o que vence, a projeção do caixa e a inadimplência dos planos.'),
    PassoAjuda(alvo: 'caixa', titulo: 'Próximos 14 dias', texto: 'Entradas e saídas de cada dia e a linha do saldo. Passe o mouse para ver os valores.'),
    PassoAjuda(alvo: 'hoje', titulo: 'Vence hoje e vencidas', texto: 'Contas a pagar e a receber que pedem ação agora.'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hoje = ref.watch(hojeProvider);
    final saldo = ref.watch(saldoProvider);
    final fluxo = ref.watch(fluxoProvider);
    final contas = ref.watch(contasProvider);
    final parcelas = ref.watch(parcelasAtrasadasProvider);
    final urgentes = [
      for (final c in contas)
        if (c.situacao(hoje) == SituacaoConta.vencida || c.situacao(hoje) == SituacaoConta.hoje) c,
    ]..sort((a, b) => a.vencimento.compareTo(b.vencimento));
    double soma(TipoConta t, int dias) => contas
        .where((c) => c.tipo == t && c.pagaEm == null && !c.vencimento.isAfter(DateTime(hoje.year, hoje.month, hoje.day + dias)))
        .fold(0.0, (s, c) => s + c.valor);
    final menor = fluxo.reduce((a, b) => a.saldo < b.saldo ? a : b);
    final atraso = parcelas.fold(0.0, (s, p) => s + p.total);

    return TelaPadrao(
      titulo: 'Painel financeiro',
      subtitulo: 'O caixa de hoje e o que vem pela frente',
      passos: passos,
      filhos: [
        Grade(
          maxColunas: 4,
          larguraMinima: 210,
          filhos: [
            CartaoIndicador(rotulo: 'Saldo hoje', valor: Formato.moedaCurta(saldo), icone: Icons.account_balance_outlined, onTap: () => context.go('/financeiro/fluxo')),
            CartaoIndicador(rotulo: 'A receber em 30 dias', valor: Formato.moedaCurta(soma(TipoConta.receber, 30)), icone: Icons.south_west_rounded, cor: Cores.sucesso, detalhe: 'Sem as mensalidades', onTap: () => context.go('/financeiro/receber')),
            CartaoIndicador(rotulo: 'A pagar em 30 dias', valor: Formato.moedaCurta(soma(TipoConta.pagar, 30)), icone: Icons.north_east_rounded, cor: Cores.perigo, onTap: () => context.go('/financeiro/pagar')),
            CartaoIndicador(rotulo: 'Mensalidades em atraso', valor: Formato.moedaCurta(atraso), icone: Icons.family_restroom_rounded, cor: Cores.alerta, detalhe: Formato.plural(parcelas.length, 'contrato'), onTap: () => context.go('/financeiro/mensalidades')),
          ],
        ),
        ColunasResponsivas(
          flex: const [3, 2],
          filhos: [
            AlvoAjuda(
              id: 'caixa',
              child: Secao(
                titulo: 'Próximos 14 dias',
                subtitulo: 'Dia mais apertado em 60 dias: ${Formato.data(menor.dia)} (${Formato.moeda(menor.saldo, casas: 0)})',
                child: GraficoColunasLinha(
                  rotuloA: 'Entradas',
                  rotuloB: 'Saídas',
                  rotuloLinha: 'Saldo',
                  corA: Cores.sucesso,
                  corB: Cores.perigo,
                  formatar: (v) => Formato.moeda(v, casas: 0),
                  pontos: [for (final d in fluxo.take(14)) PontoColunas(Formato.diaMes(d.dia), d.entradas, d.saidas, linha: d.saldo)],
                ),
              ),
            ),
            AlvoAjuda(
              id: 'hoje',
              child: Secao(
                titulo: 'Vence hoje e vencidas',
                subtitulo: Formato.plural(urgentes.length, 'conta'),
                child: urgentes.isEmpty
                    ? const EstadoVazio(titulo: 'Nada para hoje', texto: 'Nenhuma conta vencida ou vencendo hoje.', icone: Icons.verified_outlined)
                    : ListaCartoes<Conta>(
                        itens: urgentes.take(6).toList(),
                        cartao: (c) => CartaoItem(
                          titulo: c.descricao,
                          subtitulo: '${c.contraparte} · ${c.tipo == TipoConta.pagar ? 'a pagar' : 'a receber'} · ${Formato.moeda(c.valor)}',
                          alerta: c.situacao(hoje) == SituacaoConta.vencida ? (texto: '${c.diasAtraso(hoje)} dias', cor: Cores.perigo) : (texto: 'Hoje', cor: Cores.alerta),
                          explicacaoAlerta: 'Venceu em ${Formato.data(c.vencimento)}.',
                          onTap: () => context.go(c.tipo == TipoConta.pagar ? '/financeiro/pagar' : '/financeiro/receber'),
                        ),
                      ),
              ),
            ),
          ],
        ),
        BlocoLeituraIA(
          resumo: menor.saldo < 0
              ? 'O caixa fica negativo em ${Formato.data(menor.dia)}. Antecipe a cobrança das mensalidades em atraso (${Formato.moeda(atraso, casas: 0)}) ou renegocie os pagamentos dessa semana.'
              : 'O caixa fica positivo nos próximos 60 dias. Cobrar quem está entre 1 e 30 dias de atraso recupera a maior parte dos ${Formato.moeda(atraso, casas: 0)} das mensalidades.',
          nivel: menor.saldo < 0 ? NivelLeituraIA.alto : NivelLeituraIA.info,
        ),
      ],
    );
  }
}
