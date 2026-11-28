import 'package:flutter/material.dart';

import '../tema/tokens.dart';
import 'galpao_3d_partes.dart';
import 'mapa_calor.dart';

/// Galpão 3D no celular: a [cena] ocupa tudo, sem a barra de ferramentas.
/// Por cima ficam os corredores (deslizando para o lado), o botão "Precisa de
/// atenção" e, ao tocar numa posição, o cartão dela embaixo.
class Galpao3DCompacto extends StatelessWidget {
  const Galpao3DCompacto({
    super.key,
    required this.altura,
    required this.siglas,
    required this.foco,
    required this.aoFocar,
    required this.atencao,
    required this.aoAtencao,
    required this.selecionada,
    required this.aoFecharSelecionada,
    required this.cena,
  });

  final double altura;

  /// Sigla de cada corredor (o chip leva a câmera até ele).
  final List<String> siglas;

  /// 'geral' ou 'corredor:N'.
  final String foco;
  final ValueChanged<String> aoFocar;

  /// Quantas posições precisam de atenção.
  final int atencao;
  final VoidCallback aoAtencao;

  final CelulaMapa? selecionada;
  final VoidCallback aoFecharSelecionada;
  final Widget cena;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;
    Widget chip(String rotulo, String alvo) {
      final ativo = foco == alvo;
      return Padding(
        padding: const EdgeInsets.only(right: 6),
        child: Material(
          color: ativo ? cor : Cores.superficie.withValues(alpha: .94),
          shape: const StadiumBorder(),
          elevation: ativo ? 2 : 1,
          shadowColor: Colors.black26,
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () => aoFocar(alvo),
            child: Container(
              constraints: const BoxConstraints(minWidth: 44, minHeight: 40),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              child: Text(
                rotulo,
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: ativo ? Colors.white : Cores.texto),
              ),
            ),
          ),
        ),
      );
    }

    final sel = selecionada;
    return SizedBox(
      height: altura,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Raio.g),
        child: Stack(
          children: [
            Positioned.fill(child: cena),
            Positioned(
              top: Espaco.m,
              left: Espaco.m,
              right: Espaco.m,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(children: [chip('Geral', 'geral'), for (var i = 0; i < siglas.length; i++) chip(siglas[i], 'corredor:$i')]),
              ),
            ),
            if (sel == null && atencao > 0)
              Positioned(
                left: Espaco.m,
                right: Espaco.m,
                bottom: Espaco.m,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: Cores.perigo, minimumSize: const Size.fromHeight(48)),
                  onPressed: aoAtencao,
                  icon: const Icon(Icons.priority_high_rounded, size: 18),
                  label: Text('Precisa de atenção · $atencao'),
                ),
              ),
            if (sel == null && atencao == 0)
              const Positioned(
                left: Espaco.m,
                bottom: Espaco.m,
                child: IgnorePointer(child: DicaCena(texto: 'Um dedo gira · dois dedos aproximam e arrastam')),
              ),
            if (sel != null)
              Positioned(
                left: Espaco.p,
                right: Espaco.p,
                bottom: Espaco.p,
                child: Center(
                  child: CartaoPosicao(celula: sel, aoFechar: aoFecharSelecionada),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
