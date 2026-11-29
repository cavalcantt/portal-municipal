import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/motor.dart';
import '../widgets/apoio.dart';
import '../widgets/ficha_lote.dart';
import '../widgets/painel_validade.dart';

/// Validade e lotes: o que já venceu, o que vence em 30, 60 e 90 dias, e o
/// dinheiro em risco. Lote vencido não sai: vai para descarte com registro.
class ValidadeTela extends ConsumerStatefulWidget {
  const ValidadeTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Validade e lotes', texto: 'Todos os lotes com validade, do que vence primeiro para o último. Flores, fluidos, café e produtos de limpeza entram aqui.'),
    PassoAjuda(alvo: 'faixas', titulo: 'Dinheiro em risco', texto: 'Quanto vale o que já venceu e o que vence em até 30 e 90 dias, pelo custo médio. Toque num número para filtrar a lista.'),
    PassoAjuda(
      alvo: 'lista',
      titulo: 'O que fazer',
      texto: 'Toque no lote para ver tudo dele e resolver ali: dar saída, descartar ou abrir a ficha do item. Lote vencido não sai mais; lote vencendo é o primeiro a sair.',
    ),
  ];

  @override
  ConsumerState<ValidadeTela> createState() => _ValidadeTelaState();
}

class _ValidadeTelaState extends ConsumerState<ValidadeTela> {
  /// 0 todos · 1 vencidos · 2 até 30 dias · 3 até 90 dias
  int _faixa = 0;
  String _busca = '';

  /// Em que faixa o lote cai, pelos dias que faltam.
  static int _faixaDe(int dias) {
    if (dias < 0) return 1;
    if (dias <= 30) return 2;
    if (dias <= 90) return 3;
    return 4;
  }

  /// O filtro rápido escolhido bate com o lote?
  bool _noFiltro(int faixa) => switch (_faixa) {
    1 => faixa == 1,
    2 => faixa == 2,
    3 => faixa == 2 || faixa == 3,
    _ => true,
  };

  @override
  Widget build(BuildContext context) {
    // celular: números, busca, faixas e a lista; tocar abre o lote
    if (MediaQuery.sizeOf(context).shortestSide < Quebra.celular) return const PainelValidade();
    final cad = ref.watch(cadastrosProvider);
    final motor = ref.watch(motorProvider);
    final hoje = ref.watch(hojeProvider);
    final lotes = [
      for (final s in motor.saldos)
        if (s.validade != null) s,
    ]..sort((a, b) => a.validade!.compareTo(b.validade!));

    int dias(Saldo s) => s.diasParaVencer(hoje) ?? 0;
    int faixa(Saldo s) => _faixaDe(dias(s));
    List<Saldo> na(List<int> faixas) => [
      for (final s in lotes)
        if (faixas.contains(faixa(s))) s,
    ];
    double valor(List<int> faixas) => na(faixas).fold(0.0, (t, s) => t + s.quantidade * motor.custoMedio(s.item));

    final busca = _busca.trim().toLowerCase();
    final lista = [
      for (final s in lotes)
        if (_noFiltro(faixa(s)) && (busca.isEmpty || '${cad.item(s.item)?.rotulo ?? s.item} ${s.lote ?? ''} ${nomeLocal(cad, s.local)}'.toLowerCase().contains(busca))) s,
    ];

    Widget numero(String rotulo, List<int> faixas, IconData icone, Color cor, int filtro) => CartaoIndicador(
      rotulo: rotulo,
      valor: Formato.moeda(valor(faixas), casas: 0),
      icone: icone,
      cor: cor,
      detalhe: Formato.plural(na(faixas).length, 'lote'),
      onTap: () => setState(() => _faixa = _faixa == filtro ? 0 : filtro),
    );

    return TelaPadrao(
      titulo: 'Validade e lotes',
      subtitulo: 'Sai primeiro o que vence antes; vencido vai para descarte',
      passos: ValidadeTela.passos,
      filhos: [
        AlvoAjuda(
          id: 'faixas',
          child: Grade(
            maxColunas: 4,
            larguraMinima: 200,
            filhos: [
              numero('Vencido', const [1], Icons.block_rounded, Cores.perigo, 1),
              numero('Vence em 30 dias', const [2], Icons.timer_outlined, Cores.alerta, 2),
              numero('31 a 90 dias', const [3], Icons.event_outlined, Cores.info, 3),
              numero('Mais de 90 dias', const [4], Icons.verified_outlined, Cores.sucesso, 0),
            ],
          ),
        ),
        BarraFiltros(
          dica: 'Buscar lote, item ou local',
          aoBuscar: (v) => setState(() => _busca = v),
          rapidos: [
            FiltroRapido('Todos', contagem: lotes.length),
            FiltroRapido('Vencidos', contagem: na(const [1]).length),
            FiltroRapido('Até 30 dias', contagem: na(const [2]).length),
            FiltroRapido('Até 90 dias', contagem: na(const [2, 3]).length),
          ],
          rapidoAtual: _faixa,
          aoMudarRapido: (v) => setState(() => _faixa = v),
        ),
        AlvoAjuda(
          id: 'lista',
          child: ListaCartoes<Saldo>(
            itens: lista,
            vazio: const EstadoVazio(titulo: 'Nada nesta faixa', texto: 'Nenhum lote vence neste período.', icone: Icons.verified_outlined),
            cartao: (s) => _CartaoLote(saldo: s, dias: dias(s), faixa: faixa(s), item: cad.item(s.item)),
          ),
        ),
      ],
    );
  }
}

/// Um lote na lista: só o que importa para decidir. O resto fica no detalhe.
class _CartaoLote extends ConsumerWidget {
  const _CartaoLote({required this.saldo, required this.dias, required this.faixa, required this.item});
  final Saldo saldo;
  final int dias;
  final int faixa;
  final ItemCadastro? item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cad = ref.watch(cadastrosProvider);
    final cor = switch (faixa) {
      1 => Cores.perigo,
      2 => Cores.alerta,
      3 => Cores.info,
      _ => Cores.sucesso,
    };
    final i = item;
    return CartaoItem(
      inicio: i == null ? const Icon(Icons.inventory_2_outlined, size: 30) : IconeCategoria(i.categoria, cor: cor),
      titulo: i?.rotulo ?? saldo.item,
      subtitulo: '${saldo.lote == null ? 'Sem lote' : 'Lote ${saldo.lote}'} · ${nomeLocal(cad, saldo.local)}',
      alerta: faixa <= 2 ? (texto: faixa == 1 ? 'Vencido' : 'Vence logo', cor: cor) : null,
      explicacaoAlerta: faixa == 1 ? 'Venceu há ${-dias} dias. Não sai mais: registre o descarte.' : 'Vence em $dias dias. É o primeiro a sair.',
      direita: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('${Formato.quantidade(saldo.quantidade)} ${i?.unidade ?? ''}', style: Theme.of(context).textTheme.titleMedium),
          Text(
            dias < 0
                ? 'venceu'
                : dias == 0
                ? 'vence hoje'
                : 'em $dias dias',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: cor, fontWeight: FontWeight.w700),
          ),
        ],
      ),
      onTap: () => abrirFichaLote(context, ref, saldo),
    );
  }
}
