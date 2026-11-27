import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tema/tokens.dart';
import 'cartoes.dart';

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
            if (i > 0) const SizedBox(height: Espaco.p),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: (etapa.valor / topo).clamp(0.18, 1.0)),
              duration: Duration(milliseconds: 550 + i * 110),
              curve: Curves.easeOutCubic,
              builder: (_, frac, _) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(etapa.rotulo, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600))),
                      Text('${etapa.valor}', style: t.titleMedium?.copyWith(color: etapa.cor, fontWeight: FontWeight.w800)),
                      const SizedBox(width: Espaco.p),
                      Etiqueta('${((etapa.valor / topo) * 100).round()}%', cor: etapa.cor),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Center(
                    child: FractionallySizedBox(
                      widthFactor: frac,
                      child: Container(
                        height: 22,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(Raio.total),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color.lerp(etapa.cor, Colors.white, 0.22)!, etapa.cor],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: etapa.cor.withValues(alpha: 0.24),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        alignment: Alignment.center,
                        child: etapa.detalhe != null
                            ? Text(
                                etapa.detalhe!,
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
                              )
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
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
    this.cor = Cores.primaria,
    this.largura = 210,
  });

  final double valor;
  final String rotulo;
  final String? valorTexto;
  final String? subtitulo;
  final Color cor;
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
                  painter: _PintorSemicirculoBlocos(progresso: v, cor: cor),
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        valorTexto ?? '${(v * 100).toStringAsFixed(1).replaceAll('.', ',')}%',
                        style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800, color: Cores.texto),
                      ),
                      Text(rotulo, style: t.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (subtitulo != null) ...[
          const SizedBox(height: 4),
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
    const blocos = 18;
    final ativos = (progresso * blocos).round();
    final centro = Offset(size.width / 2, size.height - 6);
    final raioInterno = size.width * 0.34;
    final raioExterno = size.width * 0.47;

    for (var i = 0; i < blocos; i++) {
      final angulo = math.pi + (math.pi * (i + 0.5) / blocos);
      final p1 = Offset(centro.dx + math.cos(angulo) * raioInterno, centro.dy + math.sin(angulo) * raioInterno);
      final p2 = Offset(centro.dx + math.cos(angulo) * raioExterno, centro.dy + math.sin(angulo) * raioExterno);
      final ligado = i < ativos;

      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = ligado ? Color.lerp(cor, Colors.white, (1 - i / blocos) * 0.25)! : Cores.borda
          ..strokeWidth = 7.5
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

/// Fileira responsiva de atalhos visuais rápidos com elevação ao passar o mouse.
class FaixaAtalhosRapidos extends StatelessWidget {
  const FaixaAtalhosRapidos({super.key, required this.itens});
  final List<ItemAtalhoRapido> itens;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Wrap(
      spacing: Espaco.m,
      runSpacing: Espaco.m,
      children: [
        for (final item in itens)
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 196, maxWidth: 224),
            child: Superficie(
              padding: const EdgeInsets.all(Espaco.m),
              onTap: item.onTap,
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color.lerp(item.cor, Colors.white, 0.24)!, item.cor],
                      ),
                      borderRadius: BorderRadius.circular(Raio.m),
                    ),
                    child: Icon(item.icone, color: Colors.white, size: 20),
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
                ],
              ),
            ),
          ),
      ],
    );
  }
}
