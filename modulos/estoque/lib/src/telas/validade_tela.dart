import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/motor.dart';
import '../widgets/apoio.dart';
import '../widgets/ficha_item.dart';

/// Validade e lotes: o que já venceu, o que vence em 30, 60 e 90 dias, e o
/// dinheiro em risco. Lote vencido não sai: vai para descarte com registro.
class ValidadeTela extends ConsumerStatefulWidget {
  const ValidadeTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Validade e lotes', texto: 'Todos os lotes com validade, do que vence primeiro para o último. Flores, fluidos, café e produtos de limpeza entram aqui.'),
    PassoAjuda(alvo: 'faixas', titulo: 'Dinheiro em risco', texto: 'Quanto vale o que já venceu e o que vence em até 30, 60 e 90 dias, pelo custo médio.'),
    PassoAjuda(
      alvo: 'lista',
      titulo: 'O que fazer',
      texto: 'Lote vencido: o sistema já não deixa sair; registre o descarte. Lote vencendo: ele é o primeiro a sair em qualquer saída ou baixa de kit.',
    ),
  ];

  @override
  ConsumerState<ValidadeTela> createState() => _ValidadeTelaState();
}

class _ValidadeTelaState extends ConsumerState<ValidadeTela> {
  int _faixa = 0;

  @override
  Widget build(BuildContext context) {
    final cad = ref.watch(cadastrosProvider);
    final motor = ref.watch(motorProvider);
    final hoje = ref.watch(hojeProvider);
    final lotes = [
      for (final s in motor.saldos)
        if (s.validade != null) s,
    ]..sort((a, b) => a.validade!.compareTo(b.validade!));

    int faixa(Saldo s) {
      final d = s.diasParaVencer(hoje)!;
      if (d < 0) return 1;
      if (d <= 30) return 2;
      if (d <= 60) return 3;
      if (d <= 90) return 4;
      return 5;
    }

    double valor(int f) => lotes.where((s) => faixa(s) == f).fold(0.0, (t, s) => t + s.quantidade * motor.custoMedio(s.item));
    final lista = [
      for (final s in lotes)
        if (_faixa == 0 || faixa(s) == _faixa || (_faixa == 4 && faixa(s) >= 3 && faixa(s) <= 4)) s,
    ];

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
              CartaoIndicador(
                rotulo: 'Vencido',
                valor: Formato.moeda(valor(1), casas: 0),
                icone: Icons.block_rounded,
                cor: Cores.perigo,
                detalhe: Formato.plural(lotes.where((s) => faixa(s) == 1).length, 'lote'),
              ),
              CartaoIndicador(
                rotulo: 'Vence em 30 dias',
                valor: Formato.moeda(valor(2), casas: 0),
                icone: Icons.timer_outlined,
                cor: Cores.alerta,
                detalhe: Formato.plural(lotes.where((s) => faixa(s) == 2).length, 'lote'),
              ),
              CartaoIndicador(
                rotulo: '31 a 90 dias',
                valor: Formato.moeda(valor(3) + valor(4), casas: 0),
                icone: Icons.event_outlined,
                cor: Cores.info,
                detalhe: Formato.plural(lotes.where((s) => faixa(s) == 3 || faixa(s) == 4).length, 'lote'),
              ),
              CartaoIndicador(
                rotulo: 'Mais de 90 dias',
                valor: Formato.moeda(valor(5), casas: 0),
                icone: Icons.verified_outlined,
                cor: Cores.sucesso,
                detalhe: Formato.plural(lotes.where((s) => faixa(s) == 5).length, 'lote'),
              ),
            ],
          ),
        ),
        BarraFiltros(
          dica: 'Buscar lote ou item',
          aoBuscar: (_) {},
          rapidos: const [FiltroRapido('Todos'), FiltroRapido('Vencidos'), FiltroRapido('Até 30 dias'), FiltroRapido('Até 90 dias')],
          rapidoAtual: _faixa == 0 ? 0 : (_faixa == 1 ? 1 : (_faixa == 2 ? 2 : 3)),
          aoMudarRapido: (v) => setState(() => _faixa = [0, 1, 2, 4][v]),
        ),
        AlvoAjuda(
          id: 'lista',
          child: ListaCartoes<Saldo>(
            itens: lista,
            vazio: const EstadoVazio(titulo: 'Nada nesta faixa', texto: 'Nenhum lote vence neste período.', icone: Icons.verified_outlined),
            cartao: (s) {
              final i = cad.item(s.item);
              final d = s.diasParaVencer(hoje)!;
              final f = faixa(s);
              final cor = f == 1
                  ? Cores.perigo
                  : f == 2
                  ? Cores.alerta
                  : f <= 4
                  ? Cores.info
                  : Cores.sucesso;
              return CartaoItem(
                inicio: i == null ? null : IconeCategoria(i.categoria, cor: cor),
                titulo: i?.rotulo ?? s.item,
                subtitulo: 'Lote ${s.lote} · ${nomeLocal(cad, s.local)} · ${Formato.quantidade(s.quantidade)} ${i?.unidade ?? ''} · vence ${Formato.data(s.validade!)}',
                alerta: f <= 2 ? (texto: f == 1 ? 'Vencido' : 'Vence logo', cor: cor) : null,
                explicacaoAlerta: f == 1 ? 'Venceu há ${-d} dias. Não sai mais: registre o descarte.' : 'Vence em $d dias. É o primeiro a sair.',
                direita: f == 1
                    ? OutlinedButton(onPressed: () => _descartar(context, s), child: const Text('Descartar'))
                    : Text(d == 0 ? 'hoje' : '$d dias', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: cor)),
                onTap: () => abrirFichaItem(context, ref, s.item),
              );
            },
          ),
        ),
      ],
    );
  }

  void _descartar(BuildContext context, Saldo s) {
    try {
      ref.read(acoesEstoqueProvider).descartar(item: s.item, local: s.local, lote: s.lote!, motivo: 'Vencido');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Lote ${s.lote} descartado e registrado.')));
    } on ArgumentError catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${e.message}')));
    }
  }
}
