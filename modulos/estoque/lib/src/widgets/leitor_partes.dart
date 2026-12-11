import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

/// Botão redondo de vidro, que aparece por cima da câmera.
class Redondo extends StatelessWidget {
  const Redondo({super.key, required this.icone, required this.dica, required this.aoTocar, this.ativo = false});
  final IconData icone;
  final String dica;
  final VoidCallback? aoTocar;
  final bool ativo;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: dica,
    onPressed: aoTocar,
    style: IconButton.styleFrom(
      minimumSize: const Size(Medidas.botao, Medidas.botao),
      backgroundColor: ativo ? Colors.white : Cores.texto.withValues(alpha: .55),
      foregroundColor: ativo ? Cores.texto : Colors.white,
      disabledForegroundColor: Colors.white38,
    ),
    icon: Icon(icone),
  );
}

/// O botão grande do meio, como o disparo da câmera.
class Disparo extends StatelessWidget {
  const Disparo({super.key, required this.icone, required this.dica, required this.aoTocar});
  final IconData icone;
  final String dica;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: dica,
    child: Semantics(
      button: true,
      label: dica,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: aoTocar,
          child: Container(
            width: 78,
            height: 78,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(color: aoTocar == null ? Cores.textoFraco : Colors.white, shape: BoxShape.circle),
              child: Icon(icone, color: Cores.texto, size: 28),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Quando a câmera não abre: explica e oferece o teclado.
class SemCamera extends StatelessWidget {
  const SemCamera({super.key, required this.erro, required this.aoDigitar});
  final String erro;
  final VoidCallback aoDigitar;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Cores.texto,
    child: Center(
      child: Padding(
        padding: const EdgeInsets.all(Espaco.xg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.no_photography_outlined, color: Colors.white54, size: 54),
            const SizedBox(height: Espaco.g),
            Text(
              'Não deu para abrir a câmera ($erro). Digite o código para continuar.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: Espaco.g),
            FilledButton.icon(onPressed: aoDigitar, icon: const Icon(Icons.keyboard_outlined, size: 18), label: const Text('Digitar o código')),
          ],
        ),
      ),
    ),
  );
}

/// Quatro cantos arredondados da área de leitura.
class Moldura extends CustomPainter {
  const Moldura();

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final sombra = Paint()
      ..color = Colors.black.withValues(alpha: .18)
      ..strokeWidth = 6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final l = s.shortestSide * .18;
    const r = 18.0;
    Path canto(Offset o, double dx, double dy) => Path()
      ..moveTo(o.dx, o.dy + dy * l)
      ..lineTo(o.dx, o.dy + dy * r)
      ..quadraticBezierTo(o.dx, o.dy, o.dx + dx * r, o.dy)
      ..lineTo(o.dx + dx * l, o.dy);
    for (final c in [canto(Offset.zero, 1, 1), canto(Offset(s.width, 0), -1, 1), canto(Offset(0, s.height), 1, -1), canto(Offset(s.width, s.height), -1, -1)]) {
      canvas.drawPath(c, sombra);
      canvas.drawPath(c, p);
    }
  }

  @override
  bool shouldRepaint(Moldura old) => false;
}
