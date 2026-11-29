import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import 'mapa_corredores.dart';
import 'mapa_galpao.dart';

/// Mapa no celular: o galpão ocupa a página inteira, em pé ou deitado. Por
/// cima ficam o local e os números; os corredores e as posições abrem em
/// folha, sem tirar o galpão da tela.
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
    final deitado = MediaQuery.orientationOf(context) == Orientation.landscape;

    final total = local.corredores.length * local.niveis;
    int ocupadasNo(int c) => [for (var n = 0; n < local.niveis; n++) if (!celula(n, c).vazia) n].length;
    final ocupadas = [for (var c = 0; c < local.corredores.length; c++) ocupadasNo(c)].fold(0, (s, v) => s + v);
    final agora = DateTime.now();
    final doDia = motor.movimentos.where((m) => m.quando.year == agora.year && m.quando.month == agora.month && m.quando.day == agora.day).length;

    return LayoutBuilder(
      builder: (context, c) => Stack(
        children: [
          // o galpão ocupa tudo: é a página dele
          Positioned.fill(child: MapaGalpao(local: local, altura: c.maxHeight, compacto: true)),

          // em cima: o local e, em pé, os números
          Positioned(
            top: Espaco.m,
            left: Espaco.m,
            right: Espaco.m,
            child: IgnorePointer(
              ignoring: widget.locais.length <= 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.locais.length > 1)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final l in widget.locais)
                            Padding(
                              padding: const EdgeInsets.only(right: Espaco.p),
                              child: ChoiceChip(label: Text(l.nome), selected: l.codigo == local.codigo, onSelected: (_) => widget.aoMudarLocal(l.codigo)),
                            ),
                        ],
                      ),
                    ),
                  if (!deitado) ...[
                    const SizedBox(height: Espaco.p),
                    _Numeros(ocupacao: total == 0 ? 0 : ocupadas / total, ocupadas: ocupadas, total: total, lancamentos: doDia),
                  ],
                ],
              ),
            ),
          ),

          // embaixo: os corredores e a legenda, em folha, sem cobrir o galpão
          Positioned(
            right: Espaco.m,
            bottom: Espaco.m,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _Botao(
                  icone: Icons.help_outline_rounded,
                  rotulo: 'Legenda',
                  aoTocar: () => mostrarCartaoAcao<void>(
                    context,
                    construir: (ctx) => ConteudoCartaoAcao(
                      ilustracao: const Caixa3D(tamanho: 72),
                      titulo: 'Como ler a prateleira',
                      texto: 'A quantidade de caixas mostra como está o saldo daquela posição.',
                      miolo: const LegendaVolumes(),
                      principal: 'Entendi',
                      aoPrincipal: () => Navigator.pop(ctx),
                    ),
                  ),
                ),
                const SizedBox(height: Espaco.p),
                _Botao(
                  icone: Icons.view_week_outlined,
                  rotulo: 'Corredores · ${local.corredores.length}',
                  destaque: true,
                  aoTocar: () => abrirCorredores(context, ref, local, celula),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Números do galpão por cima da cena, em vidro para não tapar.
class _Numeros extends StatelessWidget {
  const _Numeros({required this.ocupacao, required this.ocupadas, required this.total, required this.lancamentos});
  final double ocupacao;
  final int ocupadas;
  final int total;
  final int lancamentos;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    Widget bloco(IconData icone, String valor, String detalhe) => Expanded(
      child: Row(
        children: [
          Icon(icone, size: 18, color: cor),
          const SizedBox(width: 6),
          Expanded(
            child: Text.rich(
              TextSpan(
                text: valor,
                style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                children: [TextSpan(text: '  $detalhe', style: t.bodySmall)],
              ),
            ),
          ),
        ],
      ),
    );
    return VidroFlutuante(
      padding: const EdgeInsets.symmetric(horizontal: Espaco.m, vertical: Espaco.p + 2),
      child: Row(
        children: [
          bloco(Icons.view_in_ar_rounded, Formato.porcento(ocupacao, casas: 0), '$ocupadas/$total'),
          const SizedBox(width: Espaco.m),
          bloco(Icons.inventory_2_outlined, Formato.inteiro(lancamentos), 'hoje'),
        ],
      ),
    );
  }
}

/// Botão redondo de vidro que flutua sobre o galpão.
class _Botao extends StatelessWidget {
  const _Botao({required this.icone, required this.rotulo, required this.aoTocar, this.destaque = false});
  final IconData icone;
  final String rotulo;
  final VoidCallback aoTocar;
  final bool destaque;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;
    return Material(
      color: destaque ? cor : Cores.superficie.withValues(alpha: .94),
      shape: const StadiumBorder(),
      elevation: 2,
      shadowColor: Colors.black26,
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: aoTocar,
        child: Container(
          constraints: const BoxConstraints(minHeight: Medidas.botao),
          padding: const EdgeInsets.symmetric(horizontal: Espaco.g),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icone, size: 18, color: destaque ? Colors.white : Cores.texto),
              const SizedBox(width: 6),
              Text(
                rotulo,
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: destaque ? Colors.white : Cores.texto),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
