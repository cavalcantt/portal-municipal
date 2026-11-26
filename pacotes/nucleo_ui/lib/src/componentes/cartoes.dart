import 'package:flutter/material.dart';

import '../tema/tokens.dart';

/// Superfície branca padrão (cartão), com borda fina em vez de sombra pesada.
class Superficie extends StatelessWidget {
  const Superficie({super.key, required this.child, this.padding = const EdgeInsets.all(Espaco.gg), this.onTap});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final conteudo = Padding(padding: padding, child: child);
    return Material(
      color: Cores.superficie,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Raio.g),
        side: const BorderSide(color: Cores.borda),
      ),
      clipBehavior: Clip.antiAlias,
      child: onTap == null ? conteudo : InkWell(onTap: onTap, child: conteudo),
    );
  }
}

/// Número grande do painel (ex.: "1.842 alunos").
class CartaoIndicador extends StatelessWidget {
  const CartaoIndicador({
    super.key,
    required this.rotulo,
    required this.valor,
    required this.icone,
    this.detalhe,
    this.cor = Cores.primaria,
    this.onTap,
  });

  final String rotulo;
  final String valor;
  final String? detalhe;
  final IconData icone;
  final Color cor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Superficie(
      onTap: onTap,
      padding: const EdgeInsets.all(Espaco.g + 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: cor.withValues(alpha: .1), borderRadius: BorderRadius.circular(Raio.m)),
            child: Icon(icone, color: cor, size: 22),
          ),
          const SizedBox(width: Espaco.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(rotulo, style: t.bodySmall),
                const SizedBox(height: 2),
                Text(valor, style: t.headlineSmall?.copyWith(fontSize: 26)),
                if (detalhe != null) ...[
                  const SizedBox(height: 2),
                  Text(detalhe!, style: t.bodySmall),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bloco com título (e uma ação opcional à direita) e o conteúdo embaixo.
class Secao extends StatelessWidget {
  const Secao({super.key, required this.titulo, required this.child, this.subtitulo, this.acao});
  final String titulo;
  final String? subtitulo;
  final Widget? acao;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Superficie(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titulo, style: t.titleMedium),
                    if (subtitulo != null) Text(subtitulo!, style: t.bodySmall),
                  ],
                ),
              ),
              ?acao,
            ],
          ),
          const SizedBox(height: Espaco.g),
          child,
        ],
      ),
    );
  }
}

/// Etiqueta de status (ex.: "Infrequente", "Com PEI").
class Etiqueta extends StatelessWidget {
  const Etiqueta(this.texto, {super.key, this.cor = Cores.primaria, this.icone});
  final String texto;
  final Color cor;
  final IconData? icone;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: cor.withValues(alpha: .1), borderRadius: BorderRadius.circular(Raio.total)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icone != null) ...[Icon(icone, size: 14, color: cor), const SizedBox(width: 4)],
        Text(texto, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: cor)),
      ],
    ),
  );
}

/// Aviso em destaque dentro de uma tela (ex.: alerta de infrequência).
class Aviso extends StatelessWidget {
  const Aviso({super.key, required this.titulo, required this.texto, this.cor = Cores.alerta, this.icone = Icons.info_outline_rounded, this.acao});
  final String titulo;
  final String texto;
  final Color cor;
  final IconData icone;
  final Widget? acao;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(Espaco.g),
      decoration: BoxDecoration(
        color: cor.withValues(alpha: .07),
        borderRadius: BorderRadius.circular(Raio.m),
        border: Border.all(color: cor.withValues(alpha: .25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, color: cor, size: 20),
          const SizedBox(width: Espaco.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: t.titleMedium?.copyWith(fontSize: 14)),
                const SizedBox(height: 2),
                Text(texto, style: t.bodySmall?.copyWith(color: Cores.texto)),
              ],
            ),
          ),
          if (acao != null) ...[const SizedBox(width: Espaco.m), acao!],
        ],
      ),
    );
  }
}

/// Quando uma lista não tem nada para mostrar.
class EstadoVazio extends StatelessWidget {
  const EstadoVazio({super.key, required this.titulo, required this.texto, this.icone = Icons.inbox_outlined});
  final String titulo;
  final String texto;
  final IconData icone;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Espaco.xg),
      child: Column(
        children: [
          Icon(icone, size: 40, color: Cores.textoFraco),
          const SizedBox(height: Espaco.m),
          Text(titulo, style: t.titleMedium),
          const SizedBox(height: Espaco.xs),
          Text(texto, style: t.bodySmall, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
