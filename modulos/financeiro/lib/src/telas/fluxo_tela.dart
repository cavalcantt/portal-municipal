import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/demo_financeiro.dart';
import '../dados/providers.dart';

/// Fluxo de caixa projetado: o saldo de cada dia nos próximos 60 dias, com o
/// dia mais apertado em destaque.
class FluxoCaixaTela extends ConsumerStatefulWidget {
  const FluxoCaixaTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Fluxo de caixa', texto: 'O saldo de hoje mais o que vai entrar menos o que vai sair, dia a dia. As mensalidades entram pela média da carteira.'),
    PassoAjuda(alvo: 'grafico', titulo: 'Entradas, saídas e saldo', texto: 'Cada semana tem o que entra (verde) e o que sai (vermelho). A linha é o saldo no fim da semana.'),
    PassoAjuda(alvo: 'aperto', titulo: 'Dia mais apertado', texto: 'O menor saldo do período. Se ficar negativo, o sistema avisa com antecedência para antecipar recebimentos ou adiar compras.'),
  ];

  @override
  ConsumerState<FluxoCaixaTela> createState() => _FluxoCaixaTelaState();
}

class _FluxoCaixaTelaState extends ConsumerState<FluxoCaixaTela> {
  @override
  Widget build(BuildContext context) {
    final fluxo = ref.watch(fluxoProvider);
    final saldo = ref.watch(saldoProvider);
    final menor = fluxo.reduce((a, b) => a.saldo < b.saldo ? a : b);
    final semanas = <({String rotulo, double ent, double sai, double saldo})>[];
    for (var i = 0; i < fluxo.length; i += 7) {
      final w = fluxo.sublist(i, (i + 7).clamp(0, fluxo.length));
      semanas.add((rotulo: Formato.diaMes(w.first.dia), ent: w.fold(0, (s, d) => s + d.entradas), sai: w.fold(0, (s, d) => s + d.saidas), saldo: w.last.saldo));
    }
    final ent30 = fluxo.take(30).fold(0.0, (s, d) => s + d.entradas);
    final sai30 = fluxo.take(30).fold(0.0, (s, d) => s + d.saidas);

    return TelaPadrao(
      titulo: 'Fluxo de caixa',
      subtitulo: 'Projeção dos próximos 60 dias',
      passos: FluxoCaixaTela.passos,
      filhos: [
        Grade(
          maxColunas: 4,
          larguraMinima: 200,
          filhos: [
            CartaoIndicador(rotulo: 'Saldo hoje', valor: Formato.moedaCurta(saldo), icone: Icons.account_balance_outlined, detalhe: Formato.plural(contasBancariasDemo.length, 'conta')),
            CartaoIndicador(rotulo: 'Entra em 30 dias', valor: Formato.moedaCurta(ent30), icone: Icons.south_west_rounded, cor: Cores.sucesso),
            CartaoIndicador(rotulo: 'Sai em 30 dias', valor: Formato.moedaCurta(sai30), icone: Icons.north_east_rounded, cor: Cores.perigo),
            CartaoIndicador(rotulo: 'Saldo em 60 dias', valor: Formato.moedaCurta(fluxo.last.saldo), icone: Icons.trending_up_rounded, variacao: '${fluxo.last.saldo >= saldo ? '↑' : '↓'} ${Formato.moedaCurta((fluxo.last.saldo - saldo).abs())}', variacaoPositiva: fluxo.last.saldo >= saldo),
          ],
        ),
        AlvoAjuda(
          id: 'aperto',
          child: menor.saldo < 0
              ? Aviso(titulo: 'O caixa fica negativo em ${Formato.data(menor.dia)}', texto: 'O saldo chega a ${Formato.moeda(menor.saldo, casas: 0)}. Antecipe recebimentos ou adie pagamentos antes dessa data.', cor: Cores.perigo)
              : DicaSistema(texto: 'Dia mais apertado: ${Formato.data(menor.dia)}, com ${Formato.moeda(menor.saldo, casas: 0)} em caixa. O saldo não fica negativo nos próximos 60 dias.'),
        ),
        AlvoAjuda(
          id: 'grafico',
          child: Secao(
            titulo: 'Semana a semana',
            subtitulo: 'Entradas, saídas e saldo no fim da semana',
            child: GraficoColunasLinha(
              rotuloA: 'Entradas',
              rotuloB: 'Saídas',
              rotuloLinha: 'Saldo',
              corA: Cores.sucesso,
              corB: Cores.perigo,
              formatar: (v) => Formato.moeda(v, casas: 0),
              pontos: [for (final s in semanas) PontoColunas(s.rotulo, s.ent, s.sai, linha: s.saldo)],
            ),
          ),
        ),
        Secao(
          titulo: 'Contas bancárias',
          child: Column(
            children: [
              for (final c in contasBancariasDemo)
                Padding(
                  padding: const EdgeInsets.only(bottom: Espaco.p),
                  child: Row(children: [Expanded(child: Text(c.nome)), Text(Formato.moeda(c.saldo), style: const TextStyle(fontWeight: FontWeight.w700))]),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

