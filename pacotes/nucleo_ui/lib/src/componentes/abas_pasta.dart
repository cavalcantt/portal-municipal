import 'package:flutter/material.dart';

import '../tema/tokens.dart';

/// Modelo de dados para aba de fichário estilo pasta física.
class ItemAbaPasta {
  const ItemAbaPasta({
    required this.titulo,
    required this.quantidade,
    this.icone,
    this.badge,
    this.cor,
  });

  final String titulo;
  final int quantidade;
  final Widget? icone;
  final String? badge;
  final Color? cor;
}

/// Barra de abas estilo Fichário / Orelhas de Pasta com cantos arredondados ("WITH ROUND CORNERS").
/// Inspirado nas pastas físicas e divisórias de arquivo de fichário.
/// Suporta modo pasta clara (para fichários e documentos) e modo contraste
/// (com aba ativa escura/destaque e linha de base marcante, como no padrão visual solicitado).
class AbasPastaFichario extends StatelessWidget {
  const AbasPastaFichario({
    super.key,
    required this.itens,
    required this.indiceSelecionado,
    required this.aoSelecionar,
    this.modoContraste = false,
    this.corFundoAtivo,
    this.corTextoAtivo,
    this.corFundoInativo,
    this.corTextoInativo,
    this.corLinhaBase,
    this.alturaAba = 42,
  });

  final List<ItemAbaPasta> itens;
  final int indiceSelecionado;
  final ValueChanged<int> aoSelecionar;
  final bool modoContraste;
  final Color? corFundoAtivo;
  final Color? corTextoAtivo;
  final Color? corFundoInativo;
  final Color? corTextoInativo;
  final Color? corLinhaBase;
  final double alturaAba;

  @override
  Widget build(BuildContext context) {
    final fundoAtivo = corFundoAtivo ?? (modoContraste ? const Color(0xFF0F172A) : Colors.white);
    final textoAtivo = corTextoAtivo ?? (modoContraste ? Colors.white : Cores.texto);
    final fundoInativo = corFundoInativo ?? (modoContraste ? Colors.white : const Color(0xFFF8FAFC));
    final textoInativo = corTextoInativo ?? (modoContraste ? const Color(0xFF475569) : Cores.textoSuave);
    final linhaBase = corLinhaBase ?? (modoContraste ? const Color(0xFF0F172A) : const Color(0xFFCBD5E1));

    return SizedBox(
      height: alturaAba,
      child: Stack(
        alignment: Alignment.bottomLeft,
        children: [
          // Linha de base contínua do fichário
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              height: modoContraste ? 2.5 : 1.5,
              color: linhaBase,
            ),
          ),
          // Lista horizontal de abas de pasta
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(itens.length, (index) {
                final item = itens[index];
                final ativa = index == indiceSelecionado;
                return _OrelhaPastaItem(
                  item: item,
                  ativa: ativa,
                  altura: alturaAba,
                  corFundoAtivo: fundoAtivo,
                  corTextoAtivo: textoAtivo,
                  corFundoInativo: fundoInativo,
                  corTextoInativo: textoInativo,
                  corLinhaBase: linhaBase,
                  modoContraste: modoContraste,
                  aoTocar: () => aoSelecionar(index),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrelhaPastaItem extends StatelessWidget {
  const _OrelhaPastaItem({
    required this.item,
    required this.ativa,
    required this.altura,
    required this.corFundoAtivo,
    required this.corTextoAtivo,
    required this.corFundoInativo,
    required this.corTextoInativo,
    required this.corLinhaBase,
    required this.modoContraste,
    required this.aoTocar,
  });

  final ItemAbaPasta item;
  final bool ativa;
  final double altura;
  final Color corFundoAtivo;
  final Color corTextoAtivo;
  final Color corFundoInativo;
  final Color corTextoInativo;
  final Color corLinhaBase;
  final bool modoContraste;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final corAcento = item.cor ?? Theme.of(context).colorScheme.primary;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: aoTocar,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.only(right: 6),
          child: CustomPaint(
            painter: _PintorOrelhaPasta(
              ativa: ativa,
              corFundoAtivo: corFundoAtivo,
              corFundoInativo: corFundoInativo,
              corLinhaBase: corLinhaBase,
              corAcento: corAcento,
              modoContraste: modoContraste,
            ),
            child: Container(
              height: ativa ? altura : altura - 3,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              alignment: Alignment.center,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (item.icone != null) ...[
                    item.icone!,
                    const SizedBox(width: 8),
                  ],
                  Text(
                    item.titulo,
                    style: t.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 12.5,
                      letterSpacing: 0.3,
                      color: ativa ? corTextoAtivo : corTextoInativo,
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Badge com contagem
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: ativa
                          ? (modoContraste ? Colors.white.withValues(alpha: 0.22) : corAcento.withValues(alpha: 0.15))
                          : const Color(0xFFE2E8F0),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${item.quantidade}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: ativa
                            ? (modoContraste ? Colors.white : corAcento)
                            : const Color(0xFF64748B),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pintor que desenha a orelha trapezoidal de fichário com cantos superiores e inferiores arredondados ("WITH ROUND CORNERS").
class _PintorOrelhaPasta extends CustomPainter {
  const _PintorOrelhaPasta({
    required this.ativa,
    required this.corFundoAtivo,
    required this.corFundoInativo,
    required this.corLinhaBase,
    required this.corAcento,
    required this.modoContraste,
  });

  final bool ativa;
  final Color corFundoAtivo;
  final Color corFundoInativo;
  final Color corLinhaBase;
  final Color corAcento;
  final bool modoContraste;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const slant = 12.0;
    const radius = 8.0;

    final path = Path();

    // Começa na base esquerda com curva suave
    path.moveTo(0, h);
    path.quadraticBezierTo(slant * 0.45, h - 1.5, slant * 0.65, h - 5.5);

    // Subida inclinada à esquerda até o ombro arredondado
    path.lineTo(slant + 1, radius + 2);
    path.quadraticBezierTo(slant + 3, 0, slant + radius + 3, 0);

    // Topo plano da aba
    path.lineTo(w - slant - radius - 3, 0);

    // Ombro superior direito arredondado
    path.quadraticBezierTo(w - slant - 3, 0, w - slant - 1, radius + 2);

    // Descida inclinada à direita com curva suave na base
    path.lineTo(w - slant * 0.65, h - 5.5);
    path.quadraticBezierTo(w - slant * 0.45, h - 1.5, w, h);

    if (ativa) {
      // Aba ativa: preenchimento sólido conectando ao corpo
      final fillPaint = Paint()
        ..color = corFundoAtivo
        ..style = PaintingStyle.fill;
      canvas.drawPath(path, fillPaint);

      final borderPaint = Paint()
        ..color = modoContraste ? corFundoAtivo : corLinhaBase
        ..style = PaintingStyle.stroke
        ..strokeWidth = modoContraste ? 2.0 : 1.5;

      // Contorno apenas nos lados e topo
      final borderPath = Path()
        ..moveTo(0, h)
        ..quadraticBezierTo(slant * 0.45, h - 1.5, slant * 0.65, h - 5.5)
        ..lineTo(slant + 1, radius + 2)
        ..quadraticBezierTo(slant + 3, 0, slant + radius + 3, 0)
        ..lineTo(w - slant - radius - 3, 0)
        ..quadraticBezierTo(w - slant - 3, 0, w - slant - 1, radius + 2)
        ..lineTo(w - slant * 0.65, h - 5.5)
        ..quadraticBezierTo(w - slant * 0.45, h - 1.5, w, h);
      canvas.drawPath(borderPath, borderPaint);

      if (!modoContraste) {
        // Linha de acento sutil no topo para pasta física
        final acentoPath = Path()
          ..moveTo(slant + radius + 3, 1.5)
          ..lineTo(w - slant - radius - 3, 1.5);
        final acentoPaint = Paint()
          ..color = corAcento
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round;
        canvas.drawPath(acentoPath, acentoPaint);
      }
    } else {
      // Aba inativa: fundo suave com borda arredondada completa
      final fillPaint = Paint()
        ..color = corFundoInativo
        ..style = PaintingStyle.fill;
      canvas.drawPath(path, fillPaint);

      final borderPaint = Paint()
        ..color = modoContraste ? const Color(0xFFCBD5E1) : corLinhaBase
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3;
      canvas.drawPath(path, borderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _PintorOrelhaPasta oldDelegate) {
    return oldDelegate.ativa != ativa ||
        oldDelegate.corFundoAtivo != corFundoAtivo ||
        oldDelegate.corFundoInativo != corFundoInativo ||
        oldDelegate.corLinhaBase != corLinhaBase ||
        oldDelegate.corAcento != corAcento ||
        oldDelegate.modoContraste != modoContraste;
  }
}
