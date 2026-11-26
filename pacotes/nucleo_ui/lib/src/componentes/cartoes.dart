import 'package:flutter/material.dart';

import '../tema/tokens.dart';
import 'movimento.dart';

/// Superfície branca padrão (cartão): elevação 1,5, sem borda.
class Superficie extends StatelessWidget {
  const Superficie({super.key, required this.child, this.padding = const EdgeInsets.all(Espaco.gg), this.onTap});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final caixa = DecoratedBox(
      decoration: BoxDecoration(
        color: Cores.superficie,
        borderRadius: BorderRadius.circular(Raio.g),
        boxShadow: Sombras.leve,
      ),
      child: Padding(padding: padding, child: child),
    );
    return onTap == null ? caixa : Toque(onTap: onTap, child: caixa);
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
    this.variacao,
    this.variacaoPositiva = true,
    this.emblema3d,
    this.cor = Cores.primaria,
    this.onTap,
  });

  final String rotulo;
  final String valor;
  final String? detalhe;
  final String? variacao;
  final bool variacaoPositiva;
  final Widget? emblema3d;
  final IconData icone;
  final Color cor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final corVar = variacaoPositiva ? Cores.sucesso : Cores.perigo;
    return Superficie(
      onTap: onTap,
      padding: const EdgeInsets.all(Espaco.g + 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          emblema3d ??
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
                Wrap(
                  spacing: Espaco.p,
                  runSpacing: Espaco.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(valor, style: t.headlineSmall?.copyWith(fontSize: 26)),
                    if (variacao != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: corVar.withValues(alpha: .12),
                          borderRadius: BorderRadius.circular(Raio.total),
                        ),
                        child: Text(
                          variacao!,
                          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: corVar),
                        ),
                      ),
                  ],
                ),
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

/// Aviso de algo que precisa de atenção: cartão claro com um ponto pulsando
/// (sem fundo nem borda colorida).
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
    return Superficie(
      padding: const EdgeInsets.symmetric(horizontal: Espaco.g + 2, vertical: Espaco.g),
      child: Row(
        children: [
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: cor.withValues(alpha: .1), borderRadius: BorderRadius.circular(Raio.m)),
                child: Icon(icone, color: cor, size: 20),
              ),
              Positioned(right: -4, top: -4, child: Pulso(cor: cor, tamanho: 8)),
            ],
          ),
          const SizedBox(width: Espaco.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: t.titleMedium?.copyWith(fontSize: 14.5)),
                const SizedBox(height: 2),
                Text(texto, style: t.bodySmall),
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
  const EstadoVazio({
    super.key,
    required this.titulo,
    required this.texto,
    this.icone = Icons.inbox_outlined,
    this.ilustracao3d,
  });
  final String titulo;
  final String texto;
  final IconData icone;
  final Widget? ilustracao3d;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Espaco.xg),
      child: Column(
        children: [
          ilustracao3d ?? Icon(icone, size: 40, color: Cores.textoFraco),
          const SizedBox(height: Espaco.m),
          Text(titulo, style: t.titleMedium),
          const SizedBox(height: Espaco.xs),
          Text(texto, style: t.bodySmall, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
