import 'package:flutter/material.dart';

import '../tema/tokens.dart';
import 'cartoes.dart';
import 'movimento.dart';

/// O cartão simples, a peça padrão das listas: avatar ou ícone, título e
/// apoio à esquerda; status e ação à direita. Usado no lugar de tabela.
///
/// Regras: elevação 1,5 sem borda colorida; texto sempre inteiro (quebra a
/// linha, nunca "..."). Alerta é uma etiqueta que diz o que é e pulsa, no
/// canto superior direito, na mesma linha do título (nunca um ponto sozinho).
class CartaoItem extends StatelessWidget {
  const CartaoItem({super.key, required this.titulo, this.subtitulo, this.inicio, this.etiquetas = const [], this.direita, this.detalhe, this.onTap, this.alerta, this.explicacaoAlerta});

  final String titulo;
  final String? subtitulo;

  /// Avatar ou ícone à esquerda.
  final Widget? inicio;

  /// Etiquetas pequenas embaixo do subtítulo (ex.: "TEA", "Bolsa Família").
  final List<Widget> etiquetas;

  /// Valor ou status à direita (ex.: frequência, botão "Matricular").
  final Widget? direita;

  /// Conteúdo extra embaixo (ex.: barra de progresso).
  final Widget? detalhe;
  final VoidCallback? onTap;

  /// Alerta do cartão: texto curto que diz o que é ("Sem PEI") e a cor.
  /// Aparece como etiqueta pulsando no canto superior direito.
  final ({String texto, Color cor})? alerta;

  /// Explicação do alerta ao passar o mouse ou segurar o dedo.
  final String? explicacaoAlerta;

  @override
  Widget build(BuildContext context) {
    final corpo = _CorpoCartaoItem(
      titulo: titulo,
      subtitulo: subtitulo,
      inicio: inicio,
      etiquetas: etiquetas,
      direita: direita,
      detalhe: detalhe,
      alerta: alerta,
      explicacaoAlerta: explicacaoAlerta,
      temTap: onTap != null,
    );
    return Superficie(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: Espaco.g + 2, vertical: Espaco.g),
      child: corpo,
    );
  }
}

class _CorpoCartaoItem extends StatefulWidget {
  const _CorpoCartaoItem({
    required this.titulo,
    required this.subtitulo,
    required this.inicio,
    required this.etiquetas,
    required this.direita,
    required this.detalhe,
    required this.alerta,
    required this.explicacaoAlerta,
    required this.temTap,
  });

  final String titulo;
  final String? subtitulo;
  final Widget? inicio;
  final List<Widget> etiquetas;
  final Widget? direita;
  final Widget? detalhe;
  final ({String texto, Color cor})? alerta;
  final String? explicacaoAlerta;
  final bool temTap;

  @override
  State<_CorpoCartaoItem> createState() => _CorpoCartaoItemState();
}

class _CorpoCartaoItemState extends State<_CorpoCartaoItem> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return MouseRegion(
      onEnter: widget.temTap ? (_) => setState(() => _hover = true) : null,
      onExit: widget.temTap ? (_) => setState(() => _hover = false) : null,
      child: LayoutBuilder(
        builder: (context, c) {
          // celular: com alerta e valor à direita o título fica espremido, então
          // o valor desce para baixo do texto; e no máximo 2 etiquetas
          final estreito = c.maxWidth < 420;
          final direitaEmbaixo = estreito && widget.alerta != null && widget.direita != null;
          final etiquetas = estreito ? widget.etiquetas.take(2).toList() : widget.etiquetas;
          return ConstrainedBox(
            // todos os cartões da lista com a mesma altura mínima
            constraints: const BoxConstraints(minHeight: Medidas.cartaoLista - 2 * Espaco.g),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (widget.inicio != null) ...[widget.inicio!, const SizedBox(width: Espaco.m)],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(widget.titulo, style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                              ),
                              if (widget.alerta != null) ...[
                                const SizedBox(width: Espaco.m),
                                Flexible(
                                  child: EtiquetaAlerta(widget.alerta!.texto, cor: widget.alerta!.cor, explicacao: widget.explicacaoAlerta),
                                ),
                              ],
                            ],
                          ),
                          if (widget.subtitulo != null) ...[const SizedBox(height: 2), Text(widget.subtitulo!, style: t.bodySmall)],
                          if (etiquetas.isNotEmpty) ...[const SizedBox(height: Espaco.p), Wrap(spacing: 6, runSpacing: 6, children: etiquetas)],
                          if (direitaEmbaixo) ...[const SizedBox(height: Espaco.p), widget.direita!],
                        ],
                      ),
                    ),
                    if (widget.direita != null && !direitaEmbaixo) ...[const SizedBox(width: Espaco.m), widget.direita!],
                    if (widget.temTap && widget.direita == null)
                      AnimatedSlide(
                        offset: Offset(_hover ? 0.18 : 0, 0),
                        duration: const Duration(milliseconds: 160),
                        curve: Curves.easeOutCubic,
                        child: Icon(Icons.chevron_right_rounded, color: _hover ? Theme.of(context).colorScheme.primary : Cores.textoFraco),
                      ),
                  ],
                ),
                if (widget.detalhe != null) ...[const SizedBox(height: Espaco.m), widget.detalhe!],
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Lista de [CartaoItem] com entrada em sequência, estado vazio e
/// "Mostrar mais" para listas longas. Espaço fixo entre os cartões.
class ListaCartoes<T> extends StatefulWidget {
  const ListaCartoes({super.key, required this.itens, required this.cartao, this.vazio, this.porPagina = 30});

  final List<T> itens;
  final Widget Function(T item) cartao;
  final Widget? vazio;
  final int porPagina;

  @override
  State<ListaCartoes<T>> createState() => _ListaCartoesState<T>();
}

class _ListaCartoesState<T> extends State<ListaCartoes<T>> {
  late int _limite = widget.porPagina;

  @override
  void didUpdateWidget(ListaCartoes<T> old) {
    super.didUpdateWidget(old);
    if (old.itens.length != widget.itens.length) _limite = widget.porPagina;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.itens.isEmpty) return widget.vazio ?? const SizedBox.shrink();
    final visiveis = widget.itens.take(_limite).toList();
    final resto = widget.itens.length - visiveis.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EntradaEmSequencia(espaco: Espaco.m, filhos: [for (final i in visiveis) widget.cartao(i)]),
        if (resto > 0)
          Padding(
            padding: const EdgeInsets.only(top: Espaco.g),
            child: Center(
              child: OutlinedButton(onPressed: () => setState(() => _limite += widget.porPagina), child: Text('Mostrar mais ($resto)')),
            ),
          ),
      ],
    );
  }
}

/// Dica do sistema: aparece quando há algo a melhorar, com uma ação.
class DicaSistema extends StatelessWidget {
  const DicaSistema({super.key, required this.texto, this.acao, this.aoAgir});
  final String texto;
  final String? acao;
  final VoidCallback? aoAgir;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;
    return Superficie(
      padding: const EdgeInsets.symmetric(horizontal: Espaco.g + 2, vertical: Espaco.m),
      child: Row(
        children: [
          Icon(Icons.tips_and_updates_outlined, color: cor, size: 20),
          const SizedBox(width: Espaco.m),
          Expanded(child: Text(texto, style: Theme.of(context).textTheme.bodyMedium)),
          if (acao != null && aoAgir != null) TextButton(onPressed: aoAgir, child: Text(acao!)),
        ],
      ),
    );
  }
}

/// Etiqueta de alerta: diz o que é e pulsa de leve (o fundo "respira").
/// Com [explicacao], mostra o porquê ao passar o mouse.
class EtiquetaAlerta extends StatefulWidget {
  const EtiquetaAlerta(this.texto, {super.key, required this.cor, this.explicacao});
  final String texto;
  final Color cor;
  final String? explicacao;

  @override
  State<EtiquetaAlerta> createState() => _EtiquetaAlertaState();
}

class _EtiquetaAlertaState extends State<EtiquetaAlerta> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final parado = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (parado) {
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
  Widget build(BuildContext context) {
    final etiqueta = AnimatedBuilder(
      animation: _c,
      builder: (_, _) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: widget.cor.withValues(alpha: .10 + .10 * _c.value),
          borderRadius: BorderRadius.circular(Raio.total),
          boxShadow: [
            BoxShadow(
              color: widget.cor.withValues(alpha: .22 * _c.value),
              blurRadius: 10 * _c.value,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: widget.cor, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                widget.texto,
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: widget.cor),
              ),
            ),
          ],
        ),
      ),
    );
    if (widget.explicacao == null) return etiqueta;
    return Tooltip(message: widget.explicacao!, waitDuration: const Duration(milliseconds: 300), child: etiqueta);
  }
}
