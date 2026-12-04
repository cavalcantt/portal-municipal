import 'dart:async';

import 'package:flutter/material.dart';

import '../tema/tokens.dart';

/// Faz o filho aparecer subindo levemente (fade + deslize). [atraso] permite
/// encadear vários itens.
class Entrada extends StatefulWidget {
  const Entrada({super.key, required this.child, this.atraso = Duration.zero, this.deslocamento = 10});
  final Widget child;
  final Duration atraso;
  final double deslocamento;

  @override
  State<Entrada> createState() => _EntradaState();
}

class _EntradaState extends State<Entrada> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 220));
  late final _curva = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
  Timer? _espera;

  @override
  void initState() {
    super.initState();
    if (widget.atraso == Duration.zero) {
      _c.forward();
    } else {
      // cancelável: se o item sair da tela antes, a espera não fica pendurada
      _espera = Timer(widget.atraso, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _espera?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // sem animação para quem pediu menos movimento no sistema
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return widget.child;
    return AnimatedBuilder(
      animation: _curva,
      builder: (_, filho) => Opacity(
        opacity: _curva.value,
        child: Transform.translate(offset: Offset(0, (1 - _curva.value) * widget.deslocamento), child: filho),
      ),
      child: widget.child,
    );
  }
}

/// Lista em que cada item entra um pouco depois do anterior (no máximo os
/// primeiros 12, para listas longas não demorarem).
class EntradaEmSequencia extends StatelessWidget {
  const EntradaEmSequencia({super.key, required this.filhos, this.espaco = 8, this.passo = const Duration(milliseconds: 40)});
  final List<Widget> filhos;
  final double espaco;
  final Duration passo;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final (i, f) in filhos.indexed) ...[if (i > 0) SizedBox(height: espaco), Entrada(atraso: passo * (i < 12 ? i : 12), child: f)],
    ],
  );
}

/// Efeito de toque padrão: o cartão eleva sutilmente ao passar o mouse e
/// afunda (escala 0,985) ao ser pressionado, dando resposta física tátil.
class Toque extends StatefulWidget {
  const Toque({super.key, required this.child, this.onTap});
  final Widget child;
  final VoidCallback? onTap;

  @override
  State<Toque> createState() => _ToqueState();
}

class _ToqueState extends State<Toque> {
  bool _apertado = false;
  bool _mouse = false;

  @override
  Widget build(BuildContext context) {
    if (widget.onTap == null) return widget.child;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _mouse = true),
      onExit: (_) => setState(() => _mouse = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _apertado = true),
        onTapCancel: () => setState(() => _apertado = false),
        onTapUp: (_) => setState(() => _apertado = false),
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _apertado ? .985 : (_mouse ? 1.006 : 1.0),
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          child: AnimatedSlide(offset: Offset(0, _mouse && !_apertado ? -.008 : 0), duration: const Duration(milliseconds: 160), curve: Curves.easeOutCubic, child: widget.child),
        ),
      ),
    );
  }
}

/// Dá inclinação 3D sutil (±3°) que acompanha o cursor no desktop com reflexo
/// especular suave e retorno elástico. Respeita redução de movimento do sistema.
class Cartao3DInterativo extends StatefulWidget {
  const Cartao3DInterativo({super.key, required this.child, this.raio = Raio.g, this.intensidade = 1.0});

  final Widget child;
  final double raio;
  final double intensidade;

  @override
  State<Cartao3DInterativo> createState() => _Cartao3DInterativoState();
}

class _Cartao3DInterativoState extends State<Cartao3DInterativo> {
  Offset _foco = Offset.zero;
  bool _ativo = false;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return widget.child;
    }
    // Builder (e não LayoutBuilder): o cartão fica dentro da Grade, que mede a
    // altura intrínseca da fileira, e o LayoutBuilder não aceita isso.
    return Builder(
      builder: (context) {
        final maxTilt = 0.048 * widget.intensidade;
        return MouseRegion(
          onEnter: (_) => setState(() => _ativo = true),
          onExit: (_) => setState(() {
            _ativo = false;
            _foco = Offset.zero;
          }),
          onHover: (ev) {
            final box = context.findRenderObject();
            if (box is! RenderBox || !box.hasSize) return;
            final w = box.size.width;
            final h = box.size.height;
            if (w <= 0 || h <= 0) return;
            final nx = ((ev.localPosition.dx / w) * 2 - 1).clamp(-1.0, 1.0);
            final ny = ((ev.localPosition.dy / h) * 2 - 1).clamp(-1.0, 1.0);
            setState(() => _foco = Offset(nx, ny));
          },
          child: TweenAnimationBuilder<Offset>(
            tween: Tween(begin: Offset.zero, end: _foco),
            duration: Duration(milliseconds: _ativo ? 90 : 280),
            curve: Curves.easeOutCubic,
            builder: (context, val, child) {
              final matriz = Matrix4.identity()
                ..setEntry(3, 2, 0.0011)
                ..rotateX(-val.dy * maxTilt)
                ..rotateY(val.dx * maxTilt);
              return Transform(
                alignment: Alignment.center,
                transform: matriz,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    child!,
                    if (_ativo && val.distance > 0.02)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(widget.raio),
                              gradient: RadialGradient(
                                center: Alignment(val.dx * 0.85, val.dy * 0.85),
                                radius: 1.15,
                                colors: [Colors.white.withValues(alpha: 0.14), Theme.of(context).colorScheme.primary.withValues(alpha: 0.03), Colors.transparent],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
            child: widget.child,
          ),
        );
      },
    );
  }
}

/// Fundo atmosférico com brilhos radiais pastel suaves sem impacto em FPS.
class FundoAmbiente extends StatelessWidget {
  const FundoAmbiente({super.key, required this.child, this.cor});

  final Widget child;
  final Color? cor;

  @override
  Widget build(BuildContext context) {
    final c = cor ?? Theme.of(context).colorScheme.primary;
    return ColoredBox(
      color: Cores.fundo,
      child: Stack(
        fit: StackFit.expand,
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned(
            top: -140,
            right: -90,
            child: IgnorePointer(
              child: Container(
                width: 440,
                height: 440,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [c.withValues(alpha: 0.09), c.withValues(alpha: 0.0)]),
                ),
              ),
            ),
          ),
          Positioned(
            top: 180,
            left: -120,
            child: IgnorePointer(
              child: Container(
                width: 380,
                height: 380,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(colors: [Cores.inclusao.withValues(alpha: 0.06), Colors.transparent]),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Ponto que pulsa (anel crescendo e sumindo). É o jeito de chamar atenção
/// para um alerta, no lugar de borda ou fundo vermelho.
class Pulso extends StatefulWidget {
  const Pulso({super.key, required this.cor, this.tamanho = 10});
  final Color cor;
  final double tamanho;

  @override
  State<Pulso> createState() => _PulsoState();
}

class _PulsoState extends State<Pulso> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // quem pediu menos movimento (e os testes) vê o ponto parado
    final parado = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (parado) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tamanho;
    final parado = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return SizedBox.square(
      dimension: t * 2.4,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, _) => Stack(
          alignment: Alignment.center,
          children: [
            if (!parado)
              Container(
                width: t + t * 1.4 * _c.value,
                height: t + t * 1.4 * _c.value,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.cor.withValues(alpha: .35 * (1 - _c.value)),
                ),
              ),
            Container(
              width: t,
              height: t,
              decoration: BoxDecoration(shape: BoxShape.circle, color: widget.cor),
            ),
          ],
        ),
      ),
    );
  }
}
