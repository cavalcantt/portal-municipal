import 'dart:ui';

import 'package:flutter/material.dart';

import '../tema/tokens.dart';
import 'movimento.dart';

/// Painel translúcido estilo vidro fosco (*glassmorphism*) para flutuar sobre mapas.
class VidroFlutuante extends StatelessWidget {
  const VidroFlutuante({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Espaco.m),
    this.raio = Raio.g,
    this.opacidade = 0.90,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double raio;
  final double opacidade;

  @override
  Widget build(BuildContext context) {
    final borda = BorderRadius.circular(raio);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borda,
        boxShadow: Sombras.media,
      ),
      child: ClipRRect(
        borderRadius: borda,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: Cores.superficie.withValues(alpha: opacidade),
              borderRadius: borda,
              border: Border.all(color: Colors.white.withValues(alpha: 0.94), width: 1.2),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Botão flutuante compacto com efeito tátil para controles sobre o mapa.
class BotaoHudMapa extends StatelessWidget {
  const BotaoHudMapa({
    super.key,
    required this.icone,
    required this.tooltip,
    required this.aoClicar,
    this.rotulo,
    this.ativo = false,
  });

  final IconData icone;
  final String tooltip;
  final VoidCallback aoClicar;
  final String? rotulo;
  final bool ativo;

  @override
  Widget build(BuildContext context) {
    final corTexto = ativo ? Colors.white : Cores.texto;
    return Tooltip(
      message: tooltip,
      child: Toque(
        onTap: aoClicar,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: ativo
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color.lerp(Theme.of(context).colorScheme.primary, Colors.white, 0.22)!, Theme.of(context).colorScheme.primary],
                  )
                : null,
            color: ativo ? null : Cores.superficie.withValues(alpha: 0.94),
            borderRadius: BorderRadius.circular(rotulo == null ? Raio.m : Raio.total),
            border: Border.all(color: ativo ? Theme.of(context).colorScheme.primary : Colors.white.withValues(alpha: 0.9)),
            boxShadow: ativo ? Sombras.flutuante(Theme.of(context).colorScheme.primary) : Sombras.media,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: rotulo == null ? 10 : 14,
              vertical: 10,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icone, size: 18, color: corTexto),
                if (rotulo != null) ...[
                  const SizedBox(width: 6),
                  Text(
                    rotulo!,
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: corTexto),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Container imersivo de mapa com HUDs flutuantes em vidro fosco POR CIMA do mapa
/// (topo, lateral recolhível, base e controles à direita) e modo **Expandir tela cheia**.
class MapaHudFlutuante extends StatefulWidget {
  const MapaHudFlutuante({
    super.key,
    required this.construirMapa,
    this.altura = 600,
    this.tituloTelaCheia = 'Mapa em tela cheia',
    this.painelTopo,
    this.painelEsquerdo,
    this.painelInferior,
    this.larguraPainelEsquerdo = 328,
    this.rotuloListaEsquerda = 'Lista',
    this.aoZoomMais,
    this.aoZoomMenos,
    this.aoCentralizar,
    this.estiloLimpo = true,
    this.aoAlternarEstilo,
    this.aoAlterarTelaCheia,
    this.acoesExtrasDireita = const [],
  });

  final Widget Function(BuildContext context, bool expandido) construirMapa;
  final double altura;
  final String tituloTelaCheia;
  final Widget? painelTopo;
  final Widget? painelEsquerdo;
  final Widget? painelInferior;
  final double larguraPainelEsquerdo;
  final String rotuloListaEsquerda;
  final VoidCallback? aoZoomMais;
  final VoidCallback? aoZoomMenos;
  final VoidCallback? aoCentralizar;
  final bool estiloLimpo;
  final VoidCallback? aoAlternarEstilo;
  final ValueChanged<bool>? aoAlterarTelaCheia;
  final List<Widget> acoesExtrasDireita;

  @override
  State<MapaHudFlutuante> createState() => _MapaHudFlutuanteState();
}

class _MapaHudFlutuanteState extends State<MapaHudFlutuante> {
  final ValueNotifier<int> _versao = ValueNotifier<int>(0);
  bool _listaVisivel = true;
  bool _expandido = false;

  @override
  void didUpdateWidget(covariant MapaHudFlutuante oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Propaga qualquer atualização de estado da tela pai para o overlay em tela cheia.
    if (_expandido) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _expandido) _versao.value++;
      });
    }
  }

  @override
  void dispose() {
    _versao.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final largo = constraints.maxWidth >= 960;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Raio.g + 2),
                boxShadow: Sombras.media,
                border: Border.all(color: Cores.borda),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(Raio.g + 2),
                child: SizedBox(
                  height: widget.altura,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Offstage(
                        offstage: _expandido,
                        child: _montarCenario(context, expandido: false, largo: largo),
                      ),
                      if (_expandido)
                        Container(
                          color: Cores.fundo,
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.open_in_full_rounded, size: 32, color: Theme.of(context).colorScheme.primary),
                                const SizedBox(height: Espaco.p),
                                Text('Mapa aberto em tela cheia', style: Theme.of(context).textTheme.titleMedium),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            if (!largo && widget.painelEsquerdo != null) ...[
              const SizedBox(height: Espaco.m),
              VidroFlutuante(
                padding: const EdgeInsets.all(Espaco.m),
                child: SizedBox(height: 260, child: widget.painelEsquerdo!),
              ),
            ],
            if (!largo && widget.painelInferior != null) ...[
              const SizedBox(height: Espaco.m),
              widget.painelInferior!,
            ],
          ],
        );
      },
    );
  }

  Widget _montarCenario(BuildContext context, {required bool expandido, required bool largo}) {
    final temEsquerda = largo && widget.painelEsquerdo != null;
    final mostraEsquerda = temEsquerda && _listaVisivel;

    return Stack(
      children: [
        Positioned.fill(child: widget.construirMapa(context, expandido)),

        // Controles superiores direitos: Expandir / Recolher, estilo Clean/OSM, Zoom e Centralizar.
        Positioned(
          top: Espaco.m,
          right: Espaco.m,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Wrap(
                spacing: Espaco.p,
                children: [
                  ...widget.acoesExtrasDireita,
                  if (widget.aoAlternarEstilo != null)
                    BotaoHudMapa(
                      icone: widget.estiloLimpo ? Icons.layers_outlined : Icons.map_outlined,
                      tooltip: widget.estiloLimpo ? 'Trocar para ruas OSM coloridas' : 'Trocar para mapa Clean',
                      rotulo: widget.estiloLimpo ? 'Clean' : 'OSM',
                      aoClicar: () {
                        widget.aoAlternarEstilo?.call();
                        _versao.value++;
                      },
                    ),
                  BotaoHudMapa(
                    icone: expandido ? Icons.close_fullscreen_rounded : Icons.open_in_full_rounded,
                    tooltip: expandido ? 'Recolher mapa' : 'Expandir mapa em tela cheia',
                    rotulo: expandido ? 'Recolher' : 'Expandir mapa',
                    ativo: true,
                    aoClicar: expandido ? () => Navigator.of(context).maybePop() : () => _abrirTelaCheia(context),
                  ),
                ],
              ),
              const SizedBox(height: Espaco.m),
              if (widget.aoZoomMais != null)
                BotaoHudMapa(icone: Icons.add_rounded, tooltip: 'Aproximar zoom', aoClicar: widget.aoZoomMais!),
              if (widget.aoZoomMenos != null) ...[
                const SizedBox(height: 6),
                BotaoHudMapa(icone: Icons.remove_rounded, tooltip: 'Afastar zoom', aoClicar: widget.aoZoomMenos!),
              ],
              if (widget.aoCentralizar != null) ...[
                const SizedBox(height: 6),
                BotaoHudMapa(icone: Icons.my_location_rounded, tooltip: 'Centralizar visão', aoClicar: widget.aoCentralizar!),
              ],
            ],
          ),
        ),

        // HUD superior esquerdo/central sobre o mapa (camadas, busca ou status).
        if (widget.painelTopo != null)
          Positioned(
            top: Espaco.m,
            left: mostraEsquerda ? widget.larguraPainelEsquerdo + Espaco.g : Espaco.m,
            right: 272,
            child: Align(alignment: Alignment.topLeft, child: widget.painelTopo!),
          )
        else if (expandido && widget.tituloTelaCheia.isNotEmpty)
          Positioned(
            top: Espaco.m,
            left: mostraEsquerda ? widget.larguraPainelEsquerdo + Espaco.g : Espaco.m,
            child: VidroFlutuante(
              padding: const EdgeInsets.symmetric(horizontal: Espaco.m, vertical: Espaco.p),
              raio: Raio.total,
              child: Text(widget.tituloTelaCheia, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            ),
          ),

        // Painel lateral esquerdo recolhível POR CIMA do mapa (referência Tracking Loads / Floware).
        if (temEsquerda)
          Positioned(
            top: Espaco.m,
            left: Espaco.m,
            bottom: Espaco.m,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: mostraEsquerda
                  ? SizedBox(
                      key: const ValueKey('lista-aberta'),
                      width: widget.larguraPainelEsquerdo,
                      child: VidroFlutuante(
                        padding: const EdgeInsets.all(Espaco.p),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.view_sidebar_outlined, size: 16, color: Theme.of(context).colorScheme.primary),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(widget.rotuloListaEsquerda, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                                ),
                                IconButton(
                                  tooltip: 'Ocultar lista do mapa',
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () {
                                    setState(() => _listaVisivel = false);
                                    _versao.value++;
                                  },
                                  icon: const Icon(Icons.chevron_left_rounded, size: 20),
                                ),
                              ],
                            ),
                            const Divider(height: 8),
                            Expanded(child: widget.painelEsquerdo!),
                          ],
                        ),
                      ),
                    )
                  : Align(
                      key: const ValueKey('lista-recolhida'),
                      alignment: Alignment.topLeft,
                      child: BotaoHudMapa(
                        icone: Icons.menu_open_rounded,
                        tooltip: 'Mostrar lista sobre o mapa',
                        rotulo: widget.rotuloListaEsquerda,
                        aoClicar: () {
                          setState(() => _listaVisivel = true);
                          _versao.value++;
                        },
                      ),
                    ),
            ),
          ),

        // HUD inferior direito/central com ficha/telemetria flutuante POR CIMA do mapa.
        if (largo && widget.painelInferior != null)
          Positioned(
            left: mostraEsquerda ? widget.larguraPainelEsquerdo + Espaco.g : Espaco.m,
            right: Espaco.m,
            bottom: Espaco.m,
            child: widget.painelInferior!,
          ),
      ],
    );
  }

  Future<void> _abrirTelaCheia(BuildContext context) async {
    setState(() => _expandido = true);
    widget.aoAlterarTelaCheia?.call(true);
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Fechar mapa em tela cheia',
      barrierColor: const Color(0x881B1F36),
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (ctx, _, _) {
        final tela = MediaQuery.sizeOf(ctx);
        return Center(
          child: Material(
            color: Colors.transparent,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Raio.g + 4),
              child: SizedBox(
                width: tela.width * 0.96,
                height: tela.height * 0.94,
                child: ValueListenableBuilder<int>(
                  valueListenable: _versao,
                  builder: (ctx, _, _) => _montarCenario(
                    ctx,
                    expandido: true,
                    largo: tela.width >= 960,
                  ),
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (ctx, anim, _, filho) {
        final curva = CurvedAnimation(parent: anim, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curva,
          child: ScaleTransition(scale: Tween(begin: 0.96, end: 1.0).animate(curva), child: filho),
        );
      },
    );
    widget.aoAlterarTelaCheia?.call(false);
    if (mounted) {
      setState(() => _expandido = false);
    }
  }
}
