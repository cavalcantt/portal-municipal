import 'package:flutter/material.dart';

import '../tema/tokens.dart';
import 'caixa_3d.dart';
import 'cartao_acao.dart';
import 'galpao_3d_partes.dart';
import 'mapa_calor.dart';

/// Galpão 3D no celular: a [cena] ocupa tudo e nada fica empilhado em cima
/// dela. Só dois elementos flutuam: o botão do painel, embaixo à direita, e
/// o cartão da posição quando se toca numa.
///
/// Tudo o que antes disputava espaço na tela — corredores, tour, o que pede
/// atenção, legenda e os números — mora dentro do painel, que abre em folha
/// e vai desdobrando conforme a pessoa toca.
class Galpao3DCompacto extends StatelessWidget {
  const Galpao3DCompacto({
    super.key,
    required this.altura,
    required this.siglas,
    required this.foco,
    required this.aoFocar,
    required this.atencao,
    required this.aoAtencao,
    required this.selecionada,
    required this.aoFecharSelecionada,
    required this.cena,
    this.emTour = false,
    this.aoTour,
    this.faixaTour,
    this.titulo,
    this.extras,
  });

  final double altura;

  /// Sigla de cada corredor (leva a câmera até ele).
  final List<String> siglas;

  /// 'geral' ou 'corredor:N'.
  final String foco;
  final ValueChanged<String> aoFocar;

  /// Quantas posições precisam de atenção.
  final int atencao;
  final VoidCallback aoAtencao;

  final CelulaMapa? selecionada;
  final VoidCallback aoFecharSelecionada;
  final Widget cena;

  /// O tour passa pelo galpão sozinho, corredor por corredor.
  final bool emTour;
  final VoidCallback? aoTour;
  final ({String titulo, String texto})? faixaTour;

  /// Nome do local, mostrado no painel.
  final String? titulo;

  /// O que a tela quiser acrescentar ao painel (números, locais, legenda).
  final Widget? extras;

  @override
  Widget build(BuildContext context) {
    final sel = selecionada;
    return SizedBox(
      height: altura,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Raio.g),
        child: Stack(
          children: [
            Positioned.fill(child: cena),

            // o tour se anuncia sozinho enquanto roda
            if (faixaTour != null)
              Positioned(
                top: Espaco.m,
                left: Espaco.m,
                right: Espaco.m,
                child: IgnorePointer(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: FaixaTour(titulo: faixaTour!.titulo, texto: faixaTour!.texto, passo: 0, total: 0),
                    ),
                  ),
                ),
              ),

            // um botão só: o painel abre e vai desdobrando
            if (sel == null)
              Positioned(
                right: Espaco.m,
                bottom: Espaco.m,
                child: _BotaoPainel(atencao: atencao, emTour: emTour, aoTocar: () => _abrirPainel(context)),
              ),

            if (sel != null)
              Positioned(
                left: Espaco.p,
                right: Espaco.p,
                bottom: Espaco.p,
                child: Center(
                  child: CartaoPosicao(celula: sel, aoFechar: aoFecharSelecionada),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// O painel do galpão: para onde olhar, o que pede atenção e o resto.
  void _abrirPainel(BuildContext context) {
    mostrarCartaoAcao<void>(
      context,
      construir: (ctx) {
        final t = Theme.of(ctx).textTheme;
        final cor = Theme.of(ctx).colorScheme.primary;
        return ConteudoCartaoAcao(
          ilustracao: const Caixa3D(forma: FormaCaixa3D.palete, tamanho: 72),
          titulo: titulo ?? 'Painel do galpão',
          texto: 'Escolha para onde olhar ou deixe o tour passar por tudo.',
          miolo: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (atencao > 0) ...[
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: Cores.perigo, minimumSize: const Size.fromHeight(Medidas.botao)),
                  onPressed: () {
                    Navigator.pop(ctx);
                    aoAtencao();
                  },
                  icon: const Icon(Icons.priority_high_rounded, size: 18),
                  label: Text('Precisa de atenção · $atencao'),
                ),
                const SizedBox(height: Espaco.m),
              ],
              if (aoTour != null) ...[
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(Medidas.botao)),
                  onPressed: () {
                    Navigator.pop(ctx);
                    aoTour!();
                  },
                  icon: Icon(emTour ? Icons.stop_rounded : Icons.slideshow_rounded, size: 18),
                  label: Text(emTour ? 'Parar o tour' : 'Tour pelo galpão'),
                ),
                const SizedBox(height: Espaco.m),
              ],
              Text('Para onde olhar', style: t.titleSmall),
              const SizedBox(height: Espaco.p),
              Wrap(
                spacing: Espaco.p,
                runSpacing: Espaco.p,
                children: [
                  _Chip(
                    rotulo: 'Geral',
                    ativo: foco == 'geral',
                    cor: cor,
                    aoTocar: () {
                      Navigator.pop(ctx);
                      aoFocar('geral');
                    },
                  ),
                  for (var i = 0; i < siglas.length; i++)
                    _Chip(
                      rotulo: siglas[i],
                      ativo: foco == 'corredor:$i',
                      cor: cor,
                      aoTocar: () {
                        Navigator.pop(ctx);
                        aoFocar('corredor:$i');
                      },
                    ),
                ],
              ),
              ?extras,
            ],
          ),
          principal: 'Fechar',
          aoPrincipal: () => Navigator.pop(ctx),
        );
      },
    );
  }
}

/// O botão único que flutua sobre o galpão.
class _BotaoPainel extends StatelessWidget {
  const _BotaoPainel({required this.atencao, required this.emTour, required this.aoTocar});
  final int atencao;
  final bool emTour;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;
    return Semantics(
      button: true,
      label: atencao > 0 ? 'Painel do galpão, $atencao posições pedem atenção' : 'Painel do galpão',
      child: Badge(
        isLabelVisible: atencao > 0,
        label: Text('$atencao'),
        backgroundColor: Cores.perigo,
        offset: const Offset(-6, 4),
        child: Material(
          color: emTour ? Cores.perigo : cor,
          shape: const StadiumBorder(),
          elevation: 3,
          shadowColor: Colors.black38,
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: aoTocar,
            child: Container(
              constraints: const BoxConstraints(minHeight: 52),
              padding: const EdgeInsets.symmetric(horizontal: Espaco.g + 2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(emTour ? Icons.stop_rounded : Icons.menu_rounded, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    emTour ? 'Parar' : 'Painel',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14),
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

class _Chip extends StatelessWidget {
  const _Chip({required this.rotulo, required this.ativo, required this.cor, required this.aoTocar});
  final String rotulo;
  final bool ativo;
  final Color cor;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => Material(
    color: ativo ? cor : Cores.fundo,
    shape: const StadiumBorder(),
    child: InkWell(
      customBorder: const StadiumBorder(),
      onTap: aoTocar,
      child: Container(
        constraints: const BoxConstraints(minWidth: 52, minHeight: Medidas.botao),
        padding: const EdgeInsets.symmetric(horizontal: Espaco.g),
        alignment: Alignment.center,
        child: Text(
          rotulo,
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: ativo ? Colors.white : Cores.texto),
        ),
      ),
    ),
  );
}
