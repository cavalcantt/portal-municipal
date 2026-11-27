import 'package:flutter/material.dart';

import '../tema/tokens.dart';
import 'movimento.dart';

/// Um acontecimento na linha do tempo (ex.: "Saída de 2 luvas para o preparo").
@immutable
class EventoLinha {
  const EventoLinha({required this.chave, required this.icone, required this.cor, required this.titulo, required this.quando, this.subtitulo, this.valor, this.selo});

  final String chave;
  final IconData icone;
  final Color cor;
  final String titulo;
  final String? subtitulo;
  final DateTime quando;

  /// Texto à direita (ex.: "+ R$ 1.380").
  final String? valor;

  /// Selo do tipo antes do título (ex.: "Entrada", "Saída"), na cor do evento.
  final String? selo;
}

/// Linha do tempo "ao vivo": o mais novo em cima. O que chega depois de a
/// tela abrir entra deslizando e fica destacado por alguns segundos.
class LinhaDoTempo extends StatefulWidget {
  const LinhaDoTempo({super.key, required this.eventos, required this.agora, this.limite = 8, this.espaco = Espaco.p});
  final List<EventoLinha> eventos;
  final DateTime agora;
  final int limite;

  /// Respiro de cima e de baixo de cada linha.
  final double espaco;

  @override
  State<LinhaDoTempo> createState() => _LinhaDoTempoState();
}

class _LinhaDoTempoState extends State<LinhaDoTempo> {
  late Set<String> _vistos = {for (final e in widget.eventos) e.chave};
  final _novos = <String>{};

  @override
  void didUpdateWidget(LinhaDoTempo old) {
    super.didUpdateWidget(old);
    for (final e in widget.eventos) {
      if (!_vistos.contains(e.chave)) _novos.add(e.chave);
    }
    _vistos = {..._vistos, for (final e in widget.eventos) e.chave};
  }

  static String relativo(DateTime quando, DateTime agora) {
    final d = agora.difference(quando);
    String hm(DateTime x) => '${x.hour.toString().padLeft(2, '0')}:${x.minute.toString().padLeft(2, '0')}';
    if (d.inSeconds < 60) return 'agora';
    if (d.inMinutes < 60) return 'há ${d.inMinutes} min';
    final mesmoDia = quando.year == agora.year && quando.month == agora.month && quando.day == agora.day;
    if (mesmoDia) return 'hoje, ${hm(quando)}';
    final ontem = agora.subtract(const Duration(days: 1));
    if (quando.year == ontem.year && quando.month == ontem.month && quando.day == ontem.day) return 'ontem, ${hm(quando)}';
    return '${quando.day.toString().padLeft(2, '0')}/${quando.month.toString().padLeft(2, '0')}, ${hm(quando)}';
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final lista = widget.eventos.take(widget.limite).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, e) in lista.indexed)
          Entrada(
            key: ValueKey(e.chave),
            atraso: _novos.contains(e.chave) ? Duration.zero : Duration(milliseconds: 40 * i),
            deslocamento: _novos.contains(e.chave) ? 18 : 10,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: _novos.contains(e.chave) ? 1 : 0, end: 0),
              duration: const Duration(milliseconds: 2600),
              curve: Curves.easeOut,
              builder: (context, brilho, filho) => Container(
                decoration: BoxDecoration(
                  color: e.cor.withValues(alpha: .10 * brilho),
                  borderRadius: BorderRadius.circular(Raio.m),
                ),
                child: filho,
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: 40,
                      child: Column(
                        children: [
                          const SizedBox(height: 8),
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(color: e.cor.withValues(alpha: .12), shape: BoxShape.circle),
                            child: Icon(e.icone, size: 16, color: e.cor),
                          ),
                          if (i < lista.length - 1) Expanded(child: Container(width: 2, color: Cores.borda)),
                        ],
                      ),
                    ),
                    const SizedBox(width: Espaco.p),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: widget.espaco),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (e.selo == null)
                              Text(e.titulo, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600))
                            else
                              Wrap(
                                spacing: Espaco.p,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(color: e.cor.withValues(alpha: .12), borderRadius: BorderRadius.circular(Raio.total)),
                                    child: Text(
                                      e.selo!,
                                      style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800, color: e.cor),
                                    ),
                                  ),
                                  Text(e.titulo, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                                ],
                              ),
                            if (e.subtitulo != null) Text(e.subtitulo!, style: t.bodySmall),
                            Text(relativo(e.quando, widget.agora), style: t.bodySmall?.copyWith(color: Cores.textoFraco, fontSize: 11.5)),
                          ],
                        ),
                      ),
                    ),
                    if (e.valor != null)
                      Padding(
                        padding: const EdgeInsets.only(top: Espaco.p, left: Espaco.p, right: Espaco.p),
                        child: Text(
                          e.valor!,
                          style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: e.cor),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
