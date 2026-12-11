import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import 'mapa_corredores.dart';
import 'mapa_galpao.dart';

/// Mapa no celular: o galpão ocupa a página inteira, em pé ou deitado, e
/// nada fica em cima dele além do botão do painel. Local, números,
/// corredores e legenda moram dentro desse painel.
class MapaCelular extends ConsumerStatefulWidget {
  const MapaCelular({super.key, required this.locais, required this.local, required this.aoMudarLocal});
  final List<LocalEstoque> locais;
  final LocalEstoque local;
  final ValueChanged<String> aoMudarLocal;

  @override
  ConsumerState<MapaCelular> createState() => _MapaCelularState();
}

class _MapaCelularState extends ConsumerState<MapaCelular> {
  @override
  Widget build(BuildContext context) {
    final local = widget.local;
    final motor = ref.watch(motorProvider);
    final celula = celulasDoLocal(context, ref, local);

    final total = local.corredores.length * local.niveis;
    int ocupadasNo(int c) => [
      for (var n = 0; n < local.niveis; n++)
        if (!celula(n, c).vazia) n,
    ].length;
    final ocupadas = [for (var c = 0; c < local.corredores.length; c++) ocupadasNo(c)].fold(0, (s, v) => s + v);
    final agora = DateTime.now();
    final doDia = motor.movimentos.where((m) => m.quando.year == agora.year && m.quando.month == agora.month && m.quando.day == agora.day).length;

    return LayoutBuilder(
      builder: (context, c) => MapaGalpao(
        local: local,
        altura: c.maxHeight,
        compacto: true,
        tituloPainel: local.nome,
        extrasPainel: _ExtrasDoPainel(
          locais: widget.locais,
          local: local,
          aoMudarLocal: widget.aoMudarLocal,
          ocupacao: total == 0 ? 0 : ocupadas / total,
          ocupadas: ocupadas,
          total: total,
          lancamentos: doDia,
          aoVerCorredores: () => abrirCorredores(context, ref, local, celula),
        ),
      ),
    );
  }
}

/// O que a tela do estoque acrescenta ao painel do galpão: os números, a
/// troca de local, os corredores e a legenda.
class _ExtrasDoPainel extends StatelessWidget {
  const _ExtrasDoPainel({
    required this.locais,
    required this.local,
    required this.aoMudarLocal,
    required this.ocupacao,
    required this.ocupadas,
    required this.total,
    required this.lancamentos,
    required this.aoVerCorredores,
  });

  final List<LocalEstoque> locais;
  final LocalEstoque local;
  final ValueChanged<String> aoMudarLocal;
  final double ocupacao;
  final int ocupadas;
  final int total;
  final int lancamentos;
  final VoidCallback aoVerCorredores;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: Espaco.g),
        Text('Como está o galpão', style: t.titleSmall),
        const SizedBox(height: Espaco.p),
        Row(
          children: [
            Expanded(
              child: _Numero(icone: Icons.view_in_ar_rounded, valor: Formato.porcento(ocupacao, casas: 0), detalhe: 'ocupado · $ocupadas de $total'),
            ),
            const SizedBox(width: Espaco.m),
            Expanded(
              child: _Numero(icone: Icons.inventory_2_outlined, valor: Formato.inteiro(lancamentos), detalhe: 'lançamentos hoje'),
            ),
          ],
        ),
        const SizedBox(height: Espaco.g),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(Medidas.botao)),
          onPressed: () {
            Navigator.of(context).maybePop();
            aoVerCorredores();
          },
          icon: const Icon(Icons.view_week_outlined, size: 18),
          label: Text('Corredores e posições · ${local.corredores.length}'),
        ),
        if (locais.length > 1) ...[
          const SizedBox(height: Espaco.g),
          Text('Outro local', style: t.titleSmall),
          const SizedBox(height: Espaco.p),
          Wrap(
            spacing: Espaco.p,
            runSpacing: Espaco.p,
            children: [
              for (final l in locais)
                ChoiceChip(
                  label: Text(l.nome),
                  selected: l.codigo == local.codigo,
                  onSelected: (_) {
                    Navigator.of(context).maybePop();
                    aoMudarLocal(l.codigo);
                  },
                ),
            ],
          ),
        ],
        const SizedBox(height: Espaco.g),
        Text('Como ler a prateleira', style: t.titleSmall),
        const SizedBox(height: Espaco.p),
        const LegendaVolumes(),
        const SizedBox(height: Espaco.p),
        Text('As cores seguem as regras de mínimo e máximo de cada material.', style: t.bodySmall?.copyWith(color: cor)),
      ],
    );
  }
}

class _Numero extends StatelessWidget {
  const _Numero({required this.icone, required this.valor, required this.detalhe});
  final IconData icone;
  final String valor;
  final String detalhe;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.all(Espaco.m),
      decoration: BoxDecoration(color: Cores.fundo, borderRadius: BorderRadius.circular(Raio.m)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, size: 18, color: cor),
          const SizedBox(height: 4),
          Text(valor, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
          Text(detalhe, style: t.bodySmall),
        ],
      ),
    );
  }
}
