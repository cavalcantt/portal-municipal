import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/motor.dart';

/// Antes de confirmar a saída: de quais lotes a pessoa deve pegar (o que vence
/// primeiro sai primeiro) e o aviso do lote vencido que está na prateleira e
/// não pode ser usado. O sistema já lança pelos lotes certos; isto é para a
/// caixa pega na mão ser a mesma do registro.
class PegueLotes extends ConsumerWidget {
  const PegueLotes({super.key, required this.item, required this.local, required this.quantidade, this.compacto = false});
  final String item;

  /// No cartão rápido da placa: uma linha só, para o botão continuar à vista.
  final bool compacto;
  final String local;
  final double quantidade;

  /// Os lotes de onde a [quantidade] vai sair, na ordem (vazio se não há saldo).
  static List<Retirada> retiradas(MotorEstoque motor, String item, String local, double quantidade, DateTime hoje) {
    if (quantidade <= 0) return const [];
    try {
      return motor.escolherLotes(item, local, quantidade, hoje: hoje);
    } on SaldoInsuficiente {
      return const [];
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final motor = ref.watch(motorProvider);
    final hoje = ref.watch(hojeProvider);
    final unidade = ref.watch(cadastrosProvider).item(item)?.unidade ?? '';
    final pegar = [
      for (final r in retiradas(motor, item, local, quantidade, hoje))
        if (r.lote != null) r,
    ];
    final vencidos = [
      for (final s in motor.saldos)
        if (s.item == item && s.local == local && s.quantidade > 0 && (s.diasParaVencer(hoje) ?? 0) < 0) s,
    ];
    if (pegar.isEmpty && vencidos.isEmpty) return const SizedBox.shrink();
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    if (compacto) {
      final p = pegar.firstOrNull;
      final partes = [
        if (p != null) 'Pegue o lote ${p.lote}${p.validade == null ? '' : ' (vence ${Formato.data(p.validade!)})'}${pegar.length > 1 ? ' e depois ${pegar.length - 1 == 1 ? 'o lote ${pegar[1].lote}' : 'mais ${pegar.length - 1} lotes'}' : ''}',
        if (vencidos.isNotEmpty) 'não use o lote ${vencidos.map((v) => v.lote ?? '-').join(', ')} (vencido)',
      ];
      return Padding(
        padding: const EdgeInsets.only(top: Espaco.p),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(vencidos.isNotEmpty && p == null ? Icons.block_rounded : Icons.inventory_2_outlined, size: 16, color: vencidos.isNotEmpty ? Cores.perigo : cor),
            const SizedBox(width: 6),
            Expanded(
              child: Text('${partes.join('; ')}.', style: t.bodySmall?.copyWith(color: Cores.texto, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      );
    }

    Widget linha(IconData icone, Color c, String texto, String detalhe) => Padding(
      padding: const EdgeInsets.only(top: Espaco.p),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, size: 18, color: c),
          const SizedBox(width: Espaco.p),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: texto, style: const TextStyle(fontWeight: FontWeight.w700)),
                  TextSpan(text: ' · $detalhe'),
                ],
              ),
              style: t.bodyMedium?.copyWith(color: Cores.texto),
            ),
          ),
        ],
      ),
    );

    return Container(
      margin: const EdgeInsets.only(top: Espaco.m),
      padding: const EdgeInsets.all(Espaco.m),
      decoration: BoxDecoration(color: cor.withValues(alpha: .06), borderRadius: BorderRadius.circular(Raio.m)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (pegar.isNotEmpty) ...[
            Text(pegar.length == 1 ? 'Pegue a caixa deste lote' : 'Pegue as caixas destes lotes, nesta ordem', style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: cor)),
            for (final r in pegar)
              linha(
                Icons.inventory_2_outlined,
                cor,
                'Lote ${r.lote}',
                '${r.validade == null ? 'sem validade' : 'vence ${Formato.data(r.validade!)}'} · ${Formato.quantidade(r.quantidade)} $unidade',
              ),
          ],
          for (final v in vencidos)
            linha(
              Icons.block_rounded,
              Cores.perigo,
              'Lote ${v.lote ?? '-'} vencido',
              'não use; separe ${Formato.quantidade(v.quantidade)} $unidade para descarte',
            ),
        ],
      ),
    );
  }
}
