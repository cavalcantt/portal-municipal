import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tema/tokens.dart';
import 'cartoes.dart';
import 'movimento.dart';

/// Etapa individual de [FunilConversao3D] (referência Pinterest Funil Glassmorphism).
@immutable
class EtapaFunil {
  const EtapaFunil({
    required this.rotulo,
    required this.valor,
    required this.cor,
    this.detalhe,
  });

  final String rotulo;
  final int valor;
  final Color cor;
  final String? detalhe;
}

/// Funil de conversão 3D em camadas volumétricas com taxas percentuais animadas.
class FunilConversao3D extends StatelessWidget {
  const FunilConversao3D({
    super.key,
    required this.titulo,
    this.subtitulo,
    required this.etapas,
    this.acao,
  });

  final String titulo;
  final String? subtitulo;
  final List<EtapaFunil> etapas;
  final Widget? acao;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final topo = etapas.isEmpty || etapas.first.valor <= 0 ? 1 : etapas.first.valor;

    return Secao(
      titulo: titulo,
      subtitulo: subtitulo,
      acao: acao,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, etapa) in etapas.indexed) ...[
            if (i > 0) const SizedBox(height: Espaco.m),
            Builder(
              builder: (_) {
                final fracAlvo = (etapa.valor / topo).clamp(0.16, 1.0);
                final cabeDetalhe = fracAlvo >= 0.42;
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.16, end: fracAlvo),
                  duration: Duration(milliseconds: 520 + i * 100),
                  curve: Curves.easeOutCubic,
                  builder: (_, frac, _) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        spacing: Espaco.p,
                        runSpacing: Espaco.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(etapa.rotulo, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                          if (!cabeDetalhe && etapa.detalhe != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Cores.fundo,
                                borderRadius: BorderRadius.circular(Raio.total),
                                border: Border.all(color: Cores.borda),
                              ),
                              child: Text(etapa.detalhe!, style: t.bodySmall?.copyWith(fontSize: 11, fontWeight: FontWeight.w600)),
                            ),
                          Text(
                            '${etapa.valor}',
                            style: t.titleMedium?.copyWith(
                              color: etapa.cor,
                              fontWeight: FontWeight.w800,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                          Etiqueta('${((etapa.valor / topo) * 100).round()}%', cor: etapa.cor),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Container(
                        height: 30,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          color: Cores.fundo,
                          borderRadius: BorderRadius.circular(Raio.total),
                          border: Border.all(color: Cores.borda),
                        ),
                        child: Center(
                          child: FractionallySizedBox(
                            widthFactor: frac,
                            child: Container(
                              height: 24,
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(Raio.total),
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [Color.lerp(etapa.cor, Colors.white, 0.28)!, etapa.cor],
                                ),
                                border: Border.all(color: Colors.white.withValues(alpha: 0.4)),
                                boxShadow: [
                                  BoxShadow(
                                    color: etapa.cor.withValues(alpha: 0.24),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: cabeDetalhe && etapa.detalhe != null
                                  ? Text(
                                      etapa.detalhe!,
                                      maxLines: 1,
                                      style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: Colors.white),
                                    )
                                  : null,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

/// Medidor semicircular 3D segmentado em blocos radiais (referência Pinterest Meditrac Gauge).
class MedidorSemicirculo3D extends StatelessWidget {
  const MedidorSemicirculo3D({
    super.key,
    required this.valor,
    required this.rotulo,
    this.valorTexto,
    this.subtitulo,
    this.cor,
    this.largura = 230,
  });

  final double valor;
  final String rotulo;
  final String? valorTexto;
  final String? subtitulo;
  final Color? cor;
  final double largura;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: largura,
          height: largura * 0.56,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: valor.clamp(0.0, 1.0)),
            duration: const Duration(milliseconds: 750),
            curve: Curves.easeOutCubic,
            builder: (_, v, _) => Stack(
              alignment: Alignment.bottomCenter,
              children: [
                CustomPaint(
                  size: Size(largura, largura * 0.54),
                  painter: _PintorSemicirculoBlocos(progresso: v, cor: cor ?? Theme.of(context).colorScheme.primary),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    valorTexto ?? '${(v * 100).toStringAsFixed(1).replaceAll('.', ',')}%',
                    style: t.headlineSmall?.copyWith(
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                      color: Cores.texto,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Espaco.p),
        Text(rotulo, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: Cores.textoSuave), textAlign: TextAlign.center),
        if (subtitulo != null) ...[
          const SizedBox(height: 2),
          Text(subtitulo!, style: t.bodySmall, textAlign: TextAlign.center),
        ],
      ],
    );
  }
}

class _PintorSemicirculoBlocos extends CustomPainter {
  const _PintorSemicirculoBlocos({required this.progresso, required this.cor});
  final double progresso;
  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    const blocos = 22;
    final ativos = (progresso * blocos).round();
    final centro = Offset(size.width / 2, size.height - 8);
    final raioInterno = size.width * 0.34;
    final raioExterno = size.width * 0.47;

    for (var i = 0; i < blocos; i++) {
      final angulo = math.pi + (math.pi * (i + 0.5) / blocos);
      final p1 = Offset(centro.dx + math.cos(angulo) * raioInterno, centro.dy + math.sin(angulo) * raioInterno);
      final p2 = Offset(centro.dx + math.cos(angulo) * raioExterno, centro.dy + math.sin(angulo) * raioExterno);
      final ligado = i < ativos;

      if (ligado) {
        canvas.drawLine(
          p1,
          p2,
          Paint()
            ..color = cor.withValues(alpha: 0.25)
            ..strokeWidth = 10
            ..strokeCap = StrokeCap.round
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
        );
      }

      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = ligado ? Color.lerp(cor, Colors.white, (1 - i / blocos) * 0.28)! : Cores.borda
          ..strokeWidth = 7
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorSemicirculoBlocos old) => old.progresso != progresso || old.cor != cor;
}

/// Item de atalho rápido da tela inicial do módulo (referência Pinterest Docs Shortcuts).
@immutable
class ItemAtalhoRapido {
  const ItemAtalhoRapido({
    required this.titulo,
    required this.subtitulo,
    required this.icone,
    required this.cor,
    required this.onTap,
  });

  final String titulo;
  final String subtitulo;
  final IconData icone;
  final Color cor;
  final VoidCallback onTap;
}

/// Grade responsiva 3x2 / 2x3 de atalhos rápidos com inclinação 3D e ícone lustroso.
class FaixaAtalhosRapidos extends StatelessWidget {
  const FaixaAtalhosRapidos({super.key, required this.itens});
  final List<ItemAtalhoRapido> itens;

  @override
  Widget build(BuildContext context) {
    if (itens.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final colunas = w >= 820 ? 3 : (w >= 500 ? 2 : 1);
        final linhas = <List<ItemAtalhoRapido>>[];
        for (var i = 0; i < itens.length; i += colunas) {
          linhas.add(itens.sublist(i, math.min(i + colunas, itens.length)));
        }
        return Column(
          children: [
            for (final (rIdx, linha) in linhas.indexed) ...[
              if (rIdx > 0) const SizedBox(height: Espaco.m),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var c = 0; c < colunas; c++) ...[
                    if (c > 0) const SizedBox(width: Espaco.m),
                    Expanded(
                      child: c < linha.length ? _CartaoAtalho3D(item: linha[c]) : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

class _CartaoAtalho3D extends StatelessWidget {
  const _CartaoAtalho3D({required this.item});
  final ItemAtalhoRapido item;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Cartao3DInterativo(
      intensidade: 0.7,
      child: Superficie(
        padding: const EdgeInsets.all(Espaco.m + 2),
        onTap: item.onTap,
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color.lerp(item.cor, Colors.white, 0.30)!, item.cor],
                ),
                borderRadius: BorderRadius.circular(Raio.m),
                border: Border.all(color: Colors.white.withValues(alpha: 0.45)),
                boxShadow: Sombras.flutuante(item.cor),
              ),
              child: Icon(item.icone, color: Colors.white, size: 21),
            ),
            const SizedBox(width: Espaco.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.titulo, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                  Text(item.subtitulo, style: t.bodySmall),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 13, color: Cores.textoFraco),
          ],
        ),
      ),
    );
  }
}
