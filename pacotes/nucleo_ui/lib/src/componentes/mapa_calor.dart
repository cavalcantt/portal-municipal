import 'package:flutter/material.dart';

import '../tema/tokens.dart';
import 'estantes_3d.dart';
import 'movimento.dart';

/// Um botão do cartão da posição.
typedef AcaoCelula = ({String rotulo, IconData icone, VoidCallback aoTocar, bool principal});

/// Uma célula do mapa de calor (ex.: uma posição de prateleira).
@immutable
class CelulaMapa {
  const CelulaMapa({
    required this.cor,
    required this.dica,
    this.sigla,
    this.alerta = false,
    this.vazia = false,
    this.volumes = 5,
    this.titulo,
    this.acoes = const [],
    this.forma = FormaVolume.caixa,
    this.icone,
    this.chave,
    this.cartao,
    this.selo,
    this.aoTocar,
  });
  final Color cor;

  /// Posição livre (no 3D vira prateleira vazia).
  final bool vazia;

  /// Quantos volumes o 3D mostra, de 0 a 5. É um padrão visual, não a quantidade:
  /// 5 tudo certo, 3 diminuindo, 2 atenção, 1 acabando, 0 acabou.
  final int volumes;

  /// Nome do que fica na posição (vai na etiqueta do 3D).
  final String? titulo;

  /// O que dá para fazer com a posição escolhida (botões do cartão no 3D).
  final List<AcaoCelula> acoes;

  /// Como os volumes aparecem no 3D e o ícone carimbado neles.
  final FormaVolume forma;
  final IconData? icone;

  /// O que a posição guarda (vai no arrastar e soltar).
  final String? chave;

  /// Cartão mostrado ao passar o mouse (no lugar da dica em texto).
  final Widget? cartao;

  /// Selo que flutua em cima da posição quando algo pede atenção.
  final IconData? selo;

  /// Texto ao passar o mouse (o que tem ali e quanto).
  final String dica;

  /// Letra curta dentro da célula (ex.: "U" de urna).
  final String? sigla;

  /// Pulsa de leve: algo precisa de atenção nessa posição.
  final bool alerta;
  final VoidCallback? aoTocar;
}

/// Grade de células coloridas por situação: linhas × colunas, com legenda.
/// Usado no mapa das prateleiras do almoxarifado.
class MapaCalor extends StatelessWidget {
  const MapaCalor({super.key, required this.linhas, required this.colunas, required this.celula, required this.legenda, this.alturaCelula = 46});

  final List<String> linhas;
  final List<String> colunas;

  /// Célula da linha e coluna (nulo = posição vazia).
  final CelulaMapa? Function(int linha, int coluna) celula;
  final List<({Color cor, String texto})> legenda;
  final double alturaCelula;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const SizedBox(width: 72),
            for (final c in colunas)
              Expanded(
                child: Text(
                  c,
                  textAlign: TextAlign.center,
                  style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
          ],
        ),
        const SizedBox(height: Espaco.p),
        for (final (r, l) in linhas.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: Espaco.p),
            child: Row(
              children: [
                SizedBox(width: 72, child: Text(l, style: t.bodySmall)),
                for (var c = 0; c < colunas.length; c++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Entrada(
                        atraso: Duration(milliseconds: 25 * (r + c)),
                        child: _Celula(dados: celula(r, c), altura: alturaCelula),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: Espaco.p),
        Wrap(
          spacing: Espaco.g,
          runSpacing: Espaco.p,
          children: [
            for (final e in legenda)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(color: e.cor, borderRadius: BorderRadius.circular(4)),
                  ),
                  const SizedBox(width: 6),
                  Text(e.texto, style: t.bodySmall),
                ],
              ),
          ],
        ),
      ],
    );
  }
}

class _Celula extends StatefulWidget {
  const _Celula({required this.dados, required this.altura});
  final CelulaMapa? dados;
  final double altura;

  @override
  State<_Celula> createState() => _CelulaState();
}

class _CelulaState extends State<_Celula> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final d = widget.dados;
    if (d == null) {
      return Container(
        height: widget.altura,
        decoration: BoxDecoration(color: Cores.fundo, borderRadius: BorderRadius.circular(Raio.p)),
      );
    }
    final claro = d.cor.computeLuminance() > .45;
    final conteudo = AnimatedScale(
      scale: _hover ? 1.06 : 1,
      duration: const Duration(milliseconds: 150),
      child: Container(
        height: widget.altura,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: d.cor, borderRadius: BorderRadius.circular(Raio.p), boxShadow: _hover ? Sombras.flutuante(d.cor) : null),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (d.sigla != null)
              Text(
                d.sigla!,
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: claro ? Cores.texto : Colors.white),
              ),
            if (d.alerta) Positioned(top: 5, right: 5, child: Pulso(cor: claro ? Cores.perigo : Colors.white, tamanho: 6)),
          ],
        ),
      ),
    );
    return Tooltip(
      message: d.dica,
      waitDuration: const Duration(milliseconds: 250),
      child: MouseRegion(
        cursor: d.aoTocar == null ? MouseCursor.defer : SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: Semantics(
          button: d.aoTocar != null,
          label: d.dica,
          child: Toque(onTap: d.aoTocar, child: conteudo),
        ),
      ),
    );
  }
}
