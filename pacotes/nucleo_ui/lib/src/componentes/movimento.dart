import 'package:flutter/material.dart';

/// Faz o filho aparecer subindo levemente (fade + deslize). [atraso] permite
/// encadear vários itens.
class Entrada extends StatefulWidget {
  const Entrada({super.key, required this.child, this.atraso = Duration.zero, this.deslocamento = 14});
  final Widget child;
  final Duration atraso;
  final double deslocamento;

  @override
  State<Entrada> createState() => _EntradaState();
}

class _EntradaState extends State<Entrada> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 360));
  late final _curva = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);

  @override
  void initState() {
    super.initState();
    if (widget.atraso == Duration.zero) {
      _c.forward();
    } else {
      Future.delayed(widget.atraso, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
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
      for (final (i, f) in filhos.indexed) ...[
        if (i > 0) SizedBox(height: espaco),
        Entrada(atraso: passo * (i < 12 ? i : 12), child: f),
      ],
    ],
  );
}

/// Efeito de toque padrão: o cartão afunda um pouco (escala 0,98) ao ser
/// pressionado e volta, dando a sensação de botão físico.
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
          scale: _apertado ? .98 : 1,
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOut,
          child: AnimatedSlide(
            offset: Offset(0, _mouse && !_apertado ? -.006 : 0),
            duration: const Duration(milliseconds: 160),
            child: widget.child,
          ),
        ),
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
                decoration: BoxDecoration(shape: BoxShape.circle, color: widget.cor.withValues(alpha: .35 * (1 - _c.value))),
              ),
            Container(width: t, height: t, decoration: BoxDecoration(shape: BoxShape.circle, color: widget.cor)),
          ],
        ),
      ),
    );
  }
}
