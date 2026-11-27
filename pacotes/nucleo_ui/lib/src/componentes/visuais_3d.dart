import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tema/tokens.dart';
import 'cartoes.dart';
import 'movimento.dart';

/// Emblema 3D suave no estilo *clay / frosted glass* da plataforma.
/// Carrega imagem renderizada em `assets/3d/<assetNome>` com fallback vetorial
/// tridimensional desenhado em tela e flutuação senoidal sutil (desligada se o
/// sistema/teste pedir redução de movimento).
class Emblema3D extends StatefulWidget {
  const Emblema3D({super.key, this.assetNome, required this.iconeFallback, this.cor, this.tamanho = 56, this.flutuar = true});

  final String? assetNome;
  final IconData iconeFallback;
  final Color? cor;
  final double tamanho;
  final bool flutuar;

  @override
  State<Emblema3D> createState() => _Emblema3DState();
}

class _Emblema3DState extends State<Emblema3D> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduzido = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!widget.flutuar || reduzido) {
      _c.stop();
      _c.value = 0;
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
  Widget build(BuildContext context) {
    final corpo = widget.assetNome != null
        ? ClipRRect(
            borderRadius: BorderRadius.circular(widget.tamanho * 0.24),
            child: Image.asset(
              'assets/3d/${widget.assetNome}',
              width: widget.tamanho,
              height: widget.tamanho,
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => _EmblemaVetorial3D(icone: widget.iconeFallback, cor: widget.cor ?? Theme.of(context).colorScheme.primary, tamanho: widget.tamanho),
            ),
          )
        : _EmblemaVetorial3D(icone: widget.iconeFallback, cor: widget.cor ?? Theme.of(context).colorScheme.primary, tamanho: widget.tamanho);

    final reduzido = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (!widget.flutuar || reduzido) {
      return SizedBox.square(dimension: widget.tamanho, child: corpo);
    }

    return SizedBox.square(
      dimension: widget.tamanho,
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, child) {
          final dy = math.sin(_c.value * math.pi) * -2.5;
          return Transform.translate(offset: Offset(0, dy), child: child);
        },
        child: corpo,
      ),
    );
  }
}

class _EmblemaVetorial3D extends StatelessWidget {
  const _EmblemaVetorial3D({required this.icone, required this.cor, required this.tamanho});
  final IconData icone;
  final Color cor;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final clara = Color.lerp(cor, Colors.white, 0.35)!;
    final escura = Color.lerp(cor, Colors.black, 0.22)!;
    return SizedBox.square(
      dimension: tamanho,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: 0,
            child: Container(
              width: tamanho * 0.68,
              height: tamanho * 0.14,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(Raio.total),
                boxShadow: [BoxShadow(color: cor.withValues(alpha: 0.35), blurRadius: tamanho * 0.2, spreadRadius: 1)],
              ),
            ),
          ),
          CustomPaint(
            size: Size.square(tamanho * 0.88),
            painter: _PintorCuboClay3D(clara: clara, principal: cor, escura: escura),
          ),
          Transform.translate(
            offset: Offset(0, -tamanho * 0.02),
            child: Icon(
              icone,
              size: tamanho * 0.42,
              color: Colors.white,
              shadows: [Shadow(color: Colors.black.withValues(alpha: 0.22), offset: const Offset(0, 2), blurRadius: 4)],
            ),
          ),
        ],
      ),
    );
  }
}

class _PintorCuboClay3D extends CustomPainter {
  const _PintorCuboClay3D({required this.clara, required this.principal, required this.escura});
  final Color clara, principal, escura;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(size.width * 0.28));
    canvas.drawRRect(
      rrect,
      Paint()..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [clara, principal, escura], stops: const [0.0, 0.55, 1.0]).createShader(rect),
    );
    final glossRect = RRect.fromRectAndRadius(Rect.fromLTWH(size.width * 0.14, size.height * 0.08, size.width * 0.72, size.height * 0.34), Radius.circular(size.width * 0.2));
    canvas.drawRRect(
      glossRect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white.withValues(alpha: 0.38), Colors.white.withValues(alpha: 0.0)],
        ).createShader(glossRect.outerRect),
    );
  }

  @override
  bool shouldRepaint(_PintorCuboClay3D old) => old.clara != clara || old.principal != principal || old.escura != escura;
}

/// Medidor circular 3D animado ("82%" / "98%") para explicar lotação, acurácia ou prontidão.
class Medidor3D extends StatelessWidget {
  const Medidor3D({super.key, required this.valor, required this.rotulo, this.subtitulo, this.cor, this.tamanho = 112, this.textoCentro});

  final double valor;
  final String rotulo;
  final String? subtitulo;
  final Color? cor;
  final double tamanho;
  final String? textoCentro;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final clamped = valor.clamp(0.0, 1.0);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: tamanho,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: clamped),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => CustomPaint(
              painter: _PintorMedidor3D(progresso: v, cor: cor ?? Theme.of(context).colorScheme.primary),
              child: Center(
                child: Text(
                  textoCentro ?? '${(v * 100).round()}%',
                  style: t.titleLarge?.copyWith(fontSize: (tamanho * 0.21).clamp(11.0, 22.0), fontWeight: FontWeight.w800, color: Cores.texto),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ),
        if (rotulo.isNotEmpty) ...[
          const SizedBox(height: Espaco.p),
          Text(
            rotulo,
            style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            textAlign: TextAlign.center,
          ),
        ],
        if (subtitulo != null) Text(subtitulo!, style: t.bodySmall, textAlign: TextAlign.center),
      ],
    );
  }
}

class _PintorMedidor3D extends CustomPainter {
  const _PintorMedidor3D({required this.progresso, required this.cor});
  final double progresso;
  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.13;
    final centro = Offset(size.width / 2, size.height / 2);
    final raio = (size.width - stroke) / 2;
    final rect = Rect.fromCircle(center: centro, radius: raio);

    canvas.drawCircle(
      centro,
      raio - stroke * 0.65,
      Paint()
        ..color = Colors.white
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1),
    );
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = cor.withValues(alpha: 0.12)
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    if (progresso <= 0) return;

    final sweep = math.pi * 2 * progresso;
    canvas.drawArc(
      rect.shift(const Offset(0, 2)),
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..color = cor.withValues(alpha: 0.28)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );
    final clara = Color.lerp(cor, Colors.white, 0.25)!;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      sweep,
      false,
      Paint()
        ..shader = SweepGradient(startAngle: -math.pi / 2, endAngle: math.pi * 1.5, colors: [clara, cor, cor], stops: const [0.0, 0.5, 1.0]).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke,
    );
  }

  @override
  bool shouldRepaint(_PintorMedidor3D old) => old.progresso != progresso || old.cor != cor;
}

/// Cartão de destaque 3D com pedestal luminoso, paralaxe ao cursor e selo vivo opcional.
class CartaoDestaque3D extends StatelessWidget {
  const CartaoDestaque3D({super.key, required this.titulo, required this.subtitulo, required this.emblema, this.metrica, this.variacao, this.seloVivo, this.cor, this.acao});

  final String titulo;
  final String subtitulo;
  final Widget emblema;
  final String? metrica;
  final String? variacao;
  final String? seloVivo;
  final Color? cor;
  final Widget? acao;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = cor ?? Theme.of(context).colorScheme.primary;
    final topoLuminoso = Color.lerp(Cores.superficie, c, 0.09)!;
    final meio = Color.lerp(Cores.superficie, c, 0.025)!;
    return Entrada(
      child: Cartao3DInterativo(
        intensidade: 0.65,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Raio.g),
            border: Border.all(color: Color.lerp(Cores.borda, cor ?? Theme.of(context).colorScheme.primary, 0.25)!),
            boxShadow: Sombras.media,
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [topoLuminoso, meio, Cores.superficie], stops: const [0.0, 0.45, 1.0]),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Raio.g),
            child: Stack(
              children: [
                Positioned(
                  right: -32,
                  top: -36,
                  child: IgnorePointer(
                    child: Container(
                      width: 150,
                      height: 150,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(colors: [(cor ?? Theme.of(context).colorScheme.primary).withValues(alpha: 0.12), Colors.transparent]),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(Espaco.g + 4),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(Espaco.p + 2),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(Raio.g),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Colors.white, Color.lerp(Cores.superficie, cor ?? Theme.of(context).colorScheme.primary, 0.08)!],
                          ),
                          border: Border.all(color: Colors.white, width: 1.5),
                          boxShadow: Sombras.leve,
                        ),
                        child: emblema,
                      ),
                      const SizedBox(width: Espaco.g + 2),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (seloVivo != null) ...[
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Pulso(cor: Cores.sucesso, tamanho: 6),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      seloVivo!,
                                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: cor ?? Theme.of(context).colorScheme.primary),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                            ],
                            Text(titulo, style: t.titleLarge),
                            const SizedBox(height: 4),
                            Text(subtitulo, style: t.bodySmall),
                            if (metrica != null) ...[
                              const SizedBox(height: Espaco.p),
                              Wrap(
                                spacing: Espaco.p,
                                runSpacing: Espaco.xs,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    metrica!,
                                    style: t.titleLarge?.copyWith(color: cor ?? Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w800),
                                  ),
                                  if (variacao != null) Etiqueta(variacao!, cor: cor ?? Theme.of(context).colorScheme.primary),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (acao != null) ...[const SizedBox(width: Espaco.m), acao!],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
