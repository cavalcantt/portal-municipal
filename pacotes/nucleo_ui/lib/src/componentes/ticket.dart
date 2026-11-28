import 'package:flutter/material.dart';

import '../tema/tokens.dart';

/// Comprovante em forma de ticket (celular): ícone de feito, título, as
/// linhas "rótulo · valor" e o número embaixo. Entra subindo com fade, como a
/// modal padrão. Os módulos usam esta função em vez de abrir um diálogo.
Future<void> mostrarTicket(
  BuildContext context, {
  required String titulo,
  required List<(String, String)> linhas,
  required String codigo,
  String subtitulo = 'O registro já foi salvo.',
  String rotuloCodigo = 'Nº DO REGISTRO',
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Fechar',
    barrierColor: const Color(0x591B1F36),
    transitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (ctx, _, _) => SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: Espaco.gg),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Material(
              type: MaterialType.transparency,
              child: _Ticket(titulo: titulo, subtitulo: subtitulo, linhas: linhas, rotuloCodigo: rotuloCodigo, codigo: codigo, aoFechar: () => Navigator.pop(ctx)),
            ),
          ),
        ),
      ),
    ),
    transitionBuilder: (context, a, _, filho) {
      final c = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: c,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, .04), end: Offset.zero).animate(c),
          child: filho,
        ),
      );
    },
  );
}

class _Ticket extends StatelessWidget {
  const _Ticket({required this.titulo, required this.subtitulo, required this.linhas, required this.rotuloCodigo, required this.codigo, required this.aoFechar});
  final String titulo;
  final String subtitulo;
  final String rotuloCodigo;
  final List<(String, String)> linhas;
  final String codigo;
  final VoidCallback aoFechar;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    return ClipPath(
      clipper: _Recorte(),
      child: Container(
        color: Cores.superficie,
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(color: Cores.sucesso.withValues(alpha: .14), shape: BoxShape.circle),
                child: const Icon(Icons.check_rounded, color: Cores.sucesso, size: 30),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              titulo,
              textAlign: TextAlign.center,
              style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(subtitulo, textAlign: TextAlign.center, style: t.bodySmall),
            const SizedBox(height: 22),
            const _Tracejado(),
            const SizedBox(height: 18),
            for (final (rotulo, valor) in linhas)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(rotulo, style: t.bodySmall?.copyWith(fontSize: 13)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        valor,
                        textAlign: TextAlign.right,
                        style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            const _Tracejado(),
            const SizedBox(height: 14),
            Text(
              rotuloCodigo,
              textAlign: TextAlign.center,
              style: t.bodySmall?.copyWith(fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 2),
            Text(
              codigo,
              textAlign: TextAlign.center,
              style: t.titleMedium?.copyWith(fontFeatures: const [FontFeature.tabularFigures()], color: cor),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: aoFechar,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50), shape: const StadiumBorder()),
              child: const Text('Pronto'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tracejado extends StatelessWidget {
  const _Tracejado();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, c) => Row(
      children: [for (var i = 0; i < (c.maxWidth / 10).floor(); i++) Container(width: 5, height: 1.4, margin: const EdgeInsets.only(right: 5), color: Cores.borda)],
    ),
  );
}

/// Cantos arredondados com dois recortes de ticket nas laterais.
class _Recorte extends CustomClipper<Path> {
  @override
  Path getClip(Size s) {
    const r = 24.0, furo = 12.0;
    final y = s.height * .36;
    final base = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & s, const Radius.circular(r)));
    final furos = Path()
      ..addOval(Rect.fromCircle(center: Offset(0, y), radius: furo))
      ..addOval(Rect.fromCircle(center: Offset(s.width, y), radius: furo));
    return Path.combine(PathOperation.difference, base, furos);
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> old) => false;
}
