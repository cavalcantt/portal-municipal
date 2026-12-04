part of 'estantes_3d.dart';

/// Etiqueta presa na viga, embaixo da posição: o número do item e a cor da
/// situação. Abaixo do mínimo e sem saldo acendem a luz de separação.
class _EtiquetaViga extends StatelessWidget {
  const _EtiquetaViga({required this.dados});
  final CelulaMapa dados;

  @override
  Widget build(BuildContext context) {
    if (dados.vazia) return const SizedBox.shrink();
    final acende = dados.cor == Cores.perigo || dados.cor == Cores.alerta;
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        if (acende)
          Positioned(
            left: _montante + 4,
            right: _montante + 4,
            top: 1,
            child: Container(
              height: 3,
              decoration: BoxDecoration(
                color: dados.cor,
                borderRadius: BorderRadius.circular(2),
                boxShadow: [BoxShadow(color: dados.cor.withValues(alpha: .7), blurRadius: 8, spreadRadius: 1)],
              ),
            ),
          ),
        Positioned(
          top: 2,
          child: Container(
            height: 13,
            padding: const EdgeInsets.only(right: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(2),
              boxShadow: const [BoxShadow(color: Color(0x30000000), blurRadius: 2)],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 5,
                  decoration: BoxDecoration(
                    color: dados.cor,
                    borderRadius: const BorderRadius.horizontal(left: Radius.circular(2)),
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  dados.sigla ?? '',
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 10, height: 1.1, color: Cores.texto),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Bolinha que flutua em cima da posição quando algo pede atenção.
class _Selo extends StatefulWidget {
  const _Selo({required this.icone, required this.cor});
  final IconData icone;
  final Color cor;

  @override
  State<_Selo> createState() => _SeloState();
}

class _SeloState extends State<_Selo> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // quem pediu menos movimento (e os testes) vê o selo parado
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (context, child) => Transform.translate(offset: Offset(0, -4 * Curves.easeInOut.transform(_c.value)), child: child),
    child: Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: widget.cor,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [BoxShadow(color: widget.cor.withValues(alpha: .55), blurRadius: 10, spreadRadius: 1)],
      ),
      child: Icon(widget.icone, size: 14, color: Colors.white),
    ),
  );
}

class _Posicao extends StatefulWidget {
  const _Posicao({required this.dados, required this.dx, required this.aoReceber});
  final CelulaMapa dados;
  final double dx;
  final void Function(String chave)? aoReceber;

  @override
  State<_Posicao> createState() => _PosicaoState();
}

class _PosicaoState extends State<_Posicao> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final d = widget.dados;
    Widget corpo(bool recebendo) => Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned.fill(
          child: ClipRect(child: LayoutBuilder(builder: (context, c) => _cena(c.maxWidth, c.maxHeight, recebendo))),
        ),
        if (d.selo != null)
          Positioned(
            top: 22,
            right: 6,
            child: Center(
              child: _Selo(icone: d.selo!, cor: d.cor == Cores.alerta ? Cores.alerta : Cores.perigo),
            ),
          ),
      ],
    );

    Widget w;
    if (d.vazia && widget.aoReceber != null) {
      w = DragTarget<String>(onWillAcceptWithDetails: (_) => true, onAcceptWithDetails: (x) => widget.aoReceber!(x.data), builder: (context, candidatos, _) => corpo(candidatos.isNotEmpty));
    } else {
      w = corpo(false);
    }
    if (!d.vazia && d.chave != null && widget.aoReceber != null) {
      w = LongPressDraggable<String>(
        data: d.chave!,
        delay: const Duration(milliseconds: 220),
        feedback: _Arrastando(dados: d),
        childWhenDragging: Opacity(opacity: .3, child: w),
        child: w,
      );
    }
    return Tooltip(
      richMessage: d.cartao == null ? null : WidgetSpan(child: d.cartao!),
      message: d.cartao == null ? d.dica : null,
      waitDuration: const Duration(milliseconds: 200),
      decoration: d.cartao == null ? null : const BoxDecoration(color: Colors.transparent),
      padding: d.cartao == null ? null : EdgeInsets.zero,
      child: MouseRegion(
        cursor: d.aoTocar == null ? MouseCursor.defer : SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: d.aoTocar, child: w),
      ),
    );
  }

  /// As duas fileiras de volumes (a de trás mais escura e mais alta, como
  /// vista de cima) ou a posição vazia.
  Widget _cena(double largura, double altura, bool recebendo) {
    final d = widget.dados;
    final dx = widget.dx;
    final p1 = Offset(dx * .42, _fundoY * .42);
    final tras = Offset(dx * .55, _fundoY * .55);
    if (d.vazia || d.volumes <= 0) {
      return Stack(
        children: [
          if (!d.vazia)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 34,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(center: Alignment.bottomCenter, radius: 1.4, colors: [Cores.perigo.withValues(alpha: .35), Cores.perigo.withValues(alpha: 0)]),
                ),
              ),
            ),
          Positioned.fill(
            child: AnimatedOpacity(
              opacity: _hover || recebendo ? 1 : 0,
              duration: const Duration(milliseconds: 150),
              child: Container(
                margin: const EdgeInsets.fromLTRB(4, 20, 4, 2),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: recebendo ? Cores.sucesso : (d.vazia ? Cores.textoFraco : d.cor), width: recebendo ? 2.5 : 1.5),
                  color: (recebendo ? Cores.sucesso : Colors.white).withValues(alpha: recebendo ? .15 : .35),
                ),
                alignment: Alignment.center,
                child: Icon(recebendo ? Icons.south_rounded : (d.vazia ? Icons.add_rounded : Icons.inventory_2_outlined), color: recebendo ? Cores.sucesso : Cores.textoSuave, size: 22),
              ),
            ),
          ),
        ],
      );
    }
    final forma = d.forma;
    final n = d.volumes.clamp(1, 5);
    // pneu: em pilhas de até 3 (5 pneus = uma pilha de 3 e outra de 2)
    final pilhas = forma == FormaVolume.pneu ? (n <= 3 ? [n] : [3, n - 3]) : [for (var k = 0; k < n; k++) 1];
    final frente = pilhas.length;
    // a fileira de trás só aparece quando está cheio ou diminuindo
    final fundo = n >= 3 ? frente : 0;
    final semente = (d.chave ?? d.sigla ?? d.dica).codeUnits.fold(7, (s, c) => (s * 31 + c) & 0xFFFF);
    final lado = dx.abs() * .42 + 4;
    final folgaTras = (dx * .55).abs();
    final inicio = dx < 0 ? lado + folgaTras : 4.0;
    final util = largura - lado - 4 - folgaTras;

    List<Widget> fileira(int quantos, bool escuro, Offset deslocamento, double alturaMax, int s) {
      final pesos = [for (var k = 0; k < quantos; k++) forma.variaLargura ? 8 + (s >> (k * 2)) % 4 : 10];
      final total = pesos.fold(0, (a, b) => a + b);
      const vao = 4.0;
      final livre = util - vao * (quantos - 1);
      final larguras = [for (final p in pesos) (livre * p / total).clamp(0, forma.larguraMax * p / 10).toDouble()];
      final usada = larguras.fold(0.0, (a, b) => a + b) + vao * (quantos - 1);
      var x = inicio + (util - usada) / 2;
      return [
        for (var k = 0; k < quantos; k++)
          () {
            final w = larguras[k];
            final h = forma == FormaVolume.pneu ? alturaMax * pilhas[k] / 3 : alturaMax * forma.altura((s >> (k * 3)) % 5);
            final ladoX = x;
            x += w + vao;
            return Positioned(
              left: ladoX + deslocamento.dx,
              bottom: -deslocamento.dy + (!escuro && _hover ? 3 : 0),
              width: w,
              height: h,
              child: CustomPaint(
                painter: _VolumePainter(forma: forma, d: p1, tom: (s >> k) % 3, escuro: escuro, icone: d.icone, pilha: pilhas[k]),
              ),
            );
          }(),
      ];
    }

    final alturaFrente = (altura - (-p1.dy) - 6) * .78;
    final alturaFundo = alturaFrente;
    return Stack(clipBehavior: Clip.hardEdge, children: [...fileira(fundo, true, tras, alturaFundo, semente ^ 0x5A5A), ...fileira(frente, false, Offset.zero, alturaFrente, semente)]);
  }
}

/// O que aparece embaixo do dedo enquanto se arrasta um volume.
class _Arrastando extends StatelessWidget {
  const _Arrastando({required this.dados});
  final CelulaMapa dados;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10), boxShadow: Sombras.hover),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 34,
            height: 30,
            child: CustomPaint(
              painter: _VolumePainter(forma: dados.forma, d: const Offset(6, -8), tom: 0, escuro: false, icone: dados.icone, pilha: 2),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'Nº ${dados.sigla ?? ''}',
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Cores.texto),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.open_with_rounded, size: 16, color: Cores.textoSuave),
        ],
      ),
    ),
  );
}
