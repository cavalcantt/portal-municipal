import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dominio/movimento.dart';
import 'apoio.dart';

/// Comprovante do lançamento no celular, em forma de ticket: o que foi feito,
/// por quem e quando, com o número do lançamento embaixo.
Future<void> mostrarComprovante(BuildContext context, WidgetRef ref, Movimento m) {
  final cad = ref.read(cadastrosProvider);
  final item = cad.item(m.item);
  final linhas = <(String, String)>[
    ('Material', item?.descricao ?? m.item),
    ('Quantidade', quantidadeItem(cad, m.item, m.quantidade)),
    if (m.origem != null) ('Saiu de', nomeLocal(cad, m.origem)),
    if (m.destino != null) ('Foi para', nomeLocal(cad, m.destino)),
    if (m.lote != null) ('Lote', m.lote!),
    ('Quem lançou', m.quem),
    ('Data e hora', Formato.dataHora(m.quando)),
  ];
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: .35),
    builder: (ctx) => Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28),
      child: _Ticket(titulo: '${m.tipo.rotulo} registrada', linhas: linhas, codigo: m.id, aoFechar: () => Navigator.pop(ctx)),
    ),
  );
}

class _Ticket extends StatelessWidget {
  const _Ticket({required this.titulo, required this.linhas, required this.codigo, required this.aoFechar});
  final String titulo;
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
        color: Colors.white,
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
            Text(titulo, textAlign: TextAlign.center, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('O saldo e o mapa já foram atualizados.', textAlign: TextAlign.center, style: t.bodySmall),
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
                      child: Text(valor, textAlign: TextAlign.right, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            const _Tracejado(),
            const SizedBox(height: 14),
            Text('Nº DO LANÇAMENTO', textAlign: TextAlign.center, style: t.bodySmall?.copyWith(fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(codigo, textAlign: TextAlign.center, style: t.titleMedium?.copyWith(fontFeatures: const [FontFeature.tabularFigures()], color: cor)),
            const SizedBox(height: 18),
            FilledButton(onPressed: aoFechar, style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50), shape: const StadiumBorder()), child: const Text('Pronto')),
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
      children: [
        for (var i = 0; i < (c.maxWidth / 10).floor(); i++)
          Container(width: 5, height: 1.4, margin: const EdgeInsets.only(right: 5), color: Cores.borda),
      ],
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
