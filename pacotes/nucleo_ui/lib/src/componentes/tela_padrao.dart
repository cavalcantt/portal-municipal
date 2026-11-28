import 'package:flutter/material.dart';

import '../ajuda/ajuda.dart';
import '../tema/tokens.dart';
import 'cartoes.dart';
import 'movimento.dart';

/// Esqueleto de toda tela de módulo: título, ações, botão "Como funciona" e o
/// conteúdo rolando, com largura máxima para não esticar em telas grandes.
class TelaPadrao extends StatelessWidget {
  const TelaPadrao({super.key, required this.titulo, required this.passos, required this.filhos, this.subtitulo, this.acoes = const []});

  final String titulo;
  final String? subtitulo;

  /// Passo a passo do botão "Como funciona". Toda tela precisa ter.
  final List<PassoAjuda> passos;
  final List<Widget> acoes;
  final List<Widget> filhos;

  @override
  Widget build(BuildContext context) {
    return FundoAmbiente(
      child: EscopoAjudaEstavel(
        child: Builder(
          builder: (context) {
            final largura = MediaQuery.sizeOf(context).width;
            final margem = largura < Quebra.celular ? Espaco.g : Espaco.xg;
            return ListView(
              padding: EdgeInsets.fromLTRB(margem, Espaco.gg, margem, Espaco.xg * 2),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1320),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Entrada(
                          child: _Cabecalho(titulo: titulo, subtitulo: subtitulo, acoes: acoes, passos: passos),
                        ),
                        const SizedBox(height: Espaco.g),
                        // cada bloco entra suavemente sem deixar a tela vazia na abertura
                        for (final (i, f) in filhos.indexed) ...[
                          if (i > 0) const SizedBox(height: Espaco.m + 2),
                          Entrada(
                            atraso: Duration(milliseconds: 25 * (i < 5 ? i + 1 : 5)),
                            child: f,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Cabecalho extends StatelessWidget {
  const _Cabecalho({required this.titulo, required this.subtitulo, required this.acoes, required this.passos});
  final String titulo;
  final String? subtitulo;
  final List<Widget> acoes;
  final List<PassoAjuda> passos;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    if (MediaQuery.sizeOf(context).width < Quebra.celular) {
      // celular: título grande, como nos apps, e o "Como funciona" num botão
      // redondo ao lado (o texto da ajuda é o mesmo)
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(titulo, style: t.headlineSmall?.copyWith(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -.5, height: 1.15)),
              ),
              const SizedBox(width: Espaco.p),
              IconButton(
                tooltip: 'Como funciona',
                onPressed: () => mostrarPassoAPasso(context, passos),
                style: IconButton.styleFrom(backgroundColor: Cores.superficie, foregroundColor: Cores.textoSuave, minimumSize: const Size(44, 44)),
                icon: const Icon(Icons.help_outline_rounded, size: 20),
              ),
            ],
          ),
          if (subtitulo != null) ...[const SizedBox(height: Espaco.xs), Text(subtitulo!, style: t.bodyMedium?.copyWith(color: Cores.textoSuave))],
          if (acoes.isNotEmpty) ...[const SizedBox(height: Espaco.m), Wrap(spacing: Espaco.p, runSpacing: Espaco.p, children: acoes)],
        ],
      );
    }
    final ajuda = OutlinedButton.icon(onPressed: () => mostrarPassoAPasso(context, passos), icon: const Icon(Icons.help_outline_rounded, size: 18), label: const Text('Como funciona'));
    return Wrap(
      spacing: Espaco.m,
      runSpacing: Espaco.m,
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.spaceBetween,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(titulo, style: t.headlineSmall),
              if (subtitulo != null) ...[const SizedBox(height: Espaco.xs), Text(subtitulo!, style: t.bodyMedium?.copyWith(color: Cores.textoSuave))],
            ],
          ),
        ),
        Wrap(spacing: Espaco.p, runSpacing: Espaco.p, children: [...acoes, ajuda]),
      ],
    );
  }
}

/// Grade que se ajusta à largura: 1 coluna no celular até [maxColunas] no
/// largo. Os cartões de uma mesma fileira ficam sempre com a mesma altura
/// (a do maior), para nenhum ficar maior ou menor que o vizinho.
class Grade extends StatelessWidget {
  const Grade({super.key, required this.filhos, this.maxColunas = 4, this.larguraMinima = 240});
  final List<Widget> filhos;
  final int maxColunas;
  final double larguraMinima;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      // celular: os números do topo deslizam para o lado numa fileira só, todos
      // do mesmo tamanho, em vez de um embaixo do outro ocupando a tela
      if (c.maxWidth < Quebra.celular && filhos.length > 1 && filhos.every((f) => f is CartaoIndicador)) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, f) in filhos.indexed) ...[if (i > 0) const SizedBox(width: Espaco.m), SizedBox(width: 158, child: f)],
              ],
            ),
          ),
        );
      }
      final colunas = (c.maxWidth / larguraMinima).floor().clamp(1, maxColunas);
      const gap = Espaco.g;
      final linhas = <Widget>[];
      for (var i = 0; i < filhos.length; i += colunas) {
        final fileira = filhos.sublist(i, (i + colunas).clamp(0, filhos.length));
        linhas.add(
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var k = 0; k < colunas; k++) ...[if (k > 0) const SizedBox(width: gap), Expanded(child: k < fileira.length ? fileira[k] : const SizedBox())],
              ],
            ),
          ),
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, l) in linhas.indexed) ...[if (i > 0) const SizedBox(height: gap), l],
        ],
      );
    },
  );
}
