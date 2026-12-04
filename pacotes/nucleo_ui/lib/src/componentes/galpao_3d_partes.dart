import 'package:flutter/material.dart';

import '../tema/tokens.dart';
import 'mapa_calor.dart';

/// Barra de cima do galpão: câmera (geral e corredores), o que precisa de
/// atenção, busca e os modos (raio-x, rota, tour, escuro, tela cheia).
/// São botões de visão: só mudam o que se vê.
class BarraGalpao extends StatelessWidget {
  const BarraGalpao({
    super.key,
    required this.corredores,
    required this.foco,
    required this.aoFocar,
    required this.atencao,
    required this.posicaoAtencao,
    required this.aoAtencao,
    required this.opcoesBusca,
    required this.aoBuscar,
    required this.raiox,
    required this.aoRaiox,
    required this.rota,
    required this.aoRota,
    required this.emTour,
    required this.aoTour,
    required this.escuro,
    required this.aoEscuro,
    required this.telaCheia,
    required this.aoTelaCheia,
  });

  final List<String> corredores;
  final String foco;
  final ValueChanged<String> aoFocar;
  final int atencao;
  final int posicaoAtencao;
  final VoidCallback? aoAtencao;
  final List<({String chave, String texto})> opcoesBusca;
  final ValueChanged<String> aoBuscar;
  final bool raiox;
  final VoidCallback aoRaiox;
  final bool rota;
  final VoidCallback aoRota;
  final bool emTour;
  final VoidCallback aoTour;
  final bool escuro;
  final VoidCallback aoEscuro;
  final bool telaCheia;
  final VoidCallback? aoTelaCheia;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: Espaco.p,
    runSpacing: Espaco.p,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      ChoiceChip(avatar: const Icon(Icons.zoom_out_map_rounded, size: 16), label: const Text('Visão geral'), selected: foco == 'geral', onSelected: (_) => aoFocar('geral')),
      if (corredores.length <= 8)
        for (var i = 0; i < corredores.length; i++) ChoiceChip(label: Text('Corredor ${corredores[i]}'), selected: foco == 'corredor:$i', onSelected: (_) => aoFocar('corredor:$i'))
      else
        // muitos corredores: uma lista em vez de um botão para cada
        SizedBox(
          width: 200,
          child: DropdownButtonFormField<int>(
            isExpanded: true,
            initialValue: foco.startsWith('corredor:') ? int.tryParse(foco.split(':').last) : null,
            decoration: const InputDecoration(isDense: true, labelText: 'Ir ao corredor'),
            items: [for (var i = 0; i < corredores.length; i++) DropdownMenuItem(value: i, child: Text('Corredor ${corredores[i]}'))],
            onChanged: (i) => i == null ? null : aoFocar('corredor:$i'),
          ),
        ),
      if (aoAtencao != null)
        FilledButton.tonalIcon(
          onPressed: aoAtencao,
          icon: const Icon(Icons.priority_high_rounded, size: 18),
          label: Text(posicaoAtencao < 0 || posicaoAtencao >= atencao ? 'Precisa de atenção ($atencao)' : 'Precisa de atenção · ${posicaoAtencao + 1} de $atencao'),
        ),
      SizedBox(
        width: 240,
        child: Autocomplete<({String chave, String texto})>(
          displayStringForOption: (o) => o.texto,
          optionsBuilder: (v) {
            final q = v.text.trim().toLowerCase();
            if (q.isEmpty) return const Iterable.empty();
            return opcoesBusca.where((o) => o.texto.toLowerCase().contains(q)).take(8);
          },
          onSelected: (o) {
            aoBuscar(o.chave);
            FocusManager.instance.primaryFocus?.unfocus();
          },
          fieldViewBuilder: (context, controle, foco, enviar) => TextField(
            controller: controle,
            focusNode: foco,
            onSubmitted: (_) => enviar(),
            decoration: const InputDecoration(isDense: true, prefixIcon: Icon(Icons.search_rounded, size: 18), hintText: 'Localizar item no galpão'),
          ),
        ),
      ),
      FilterChip(avatar: const Icon(Icons.visibility_outlined, size: 16), label: const Text('Raio-x'), selected: raiox, onSelected: (_) => aoRaiox()),
      FilterChip(avatar: const Icon(Icons.route_outlined, size: 16), label: const Text('Rota'), selected: rota, onSelected: (_) => aoRota()),
      FilterChip(avatar: Icon(emTour ? Icons.stop_rounded : Icons.play_arrow_rounded, size: 16), label: Text(emTour ? 'Parar tour' : 'Tour'), selected: emTour, onSelected: (_) => aoTour()),
      IconButton(tooltip: escuro ? 'Galpão claro' : 'Galpão escuro', onPressed: aoEscuro, icon: Icon(escuro ? Icons.light_mode_outlined : Icons.dark_mode_outlined, size: 20)),
      if (aoTelaCheia != null)
        IconButton(tooltip: telaCheia ? 'Sair da tela cheia' : 'Tela cheia', onPressed: aoTelaCheia, icon: Icon(telaCheia ? Icons.fullscreen_exit_rounded : Icons.fullscreen_rounded, size: 22)),
    ],
  );
}

/// Dica em vidro claro no canto de cima da cena.
class DicaCena extends StatelessWidget {
  const DicaCena({super.key, required this.texto});
  final String texto;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(color: Colors.white.withValues(alpha: .92), borderRadius: BorderRadius.circular(Raio.m), boxShadow: Sombras.leve),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.circle, size: 8, color: Cores.sucesso),
        const SizedBox(width: 8),
        Text(
          texto,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Cores.texto, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}

/// Os três números do galpão, em vidro escuro no canto da cena.
class PainelNumeros extends StatelessWidget {
  const PainelNumeros({super.key, required this.ocupacao, required this.saudaveis, required this.ocupadas, required this.alertas});
  final double ocupacao;
  final int saudaveis;
  final int ocupadas;
  final int alertas;

  @override
  Widget build(BuildContext context) {
    Widget numero(String rotulo, String valor, Color cor) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          rotulo.toUpperCase(),
          style: const TextStyle(fontSize: 9, letterSpacing: .8, fontWeight: FontWeight.w700, color: Color(0xFF94A3B8)),
        ),
        Text(
          valor,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: cor),
        ),
      ],
    );
    final divisor = Container(width: 1, height: 22, margin: const EdgeInsets.symmetric(horizontal: 14), color: const Color(0xFF334155));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: BoxDecoration(color: const Color(0xD60F172A), borderRadius: BorderRadius.circular(Raio.m), boxShadow: Sombras.media),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          numero('Ocupação', '${(ocupacao * 100).round()}%', const Color(0xFF34D399)),
          divisor,
          numero('Tudo certo', '$saudaveis de $ocupadas', Colors.white),
          divisor,
          numero('Pedem atenção', alertas == 0 ? 'nenhuma' : '$alertas ${alertas == 1 ? 'posição' : 'posições'}', alertas == 0 ? const Color(0xFF34D399) : const Color(0xFFFBBF24)),
        ],
      ),
    );
  }
}

/// Faixa da apresentação guiada.
class FaixaTour extends StatelessWidget {
  const FaixaTour({super.key, required this.titulo, required this.texto, required this.passo, required this.total});
  final String titulo;
  final String texto;
  final int passo;
  final int total;

  @override
  Widget build(BuildContext context) => Container(
    width: 340,
    padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
    decoration: BoxDecoration(color: const Color(0xD60F172A), borderRadius: BorderRadius.circular(Raio.g), boxShadow: Sombras.media),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'APRESENTAÇÃO',
                style: TextStyle(fontSize: 10, letterSpacing: 1.4, fontWeight: FontWeight.w800, color: Color(0xFF60A5FA)),
              ),
            ),
            Text(
              '$passo / $total',
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Color(0xFF94A3B8)),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          titulo,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Colors.white),
        ),
        const SizedBox(height: 2),
        Text(texto, style: const TextStyle(fontSize: 12, color: Color(0xFFCBD5E1))),
      ],
    ),
  );
}

/// Cartão da posição escolhida: o resumo do item e as operações. Sem borda
/// colorida: a situação aparece no ícone e no texto do próprio resumo.
class CartaoPosicao extends StatelessWidget {
  const CartaoPosicao({super.key, required this.celula, required this.aoFechar});
  final CelulaMapa celula;
  final VoidCallback aoFechar;

  @override
  Widget build(BuildContext context) {
    final acoes = celula.acoes;
    return Material(
      color: Colors.white,
      elevation: 6,
      shadowColor: const Color(0x330F172A),
      borderRadius: BorderRadius.circular(Raio.g),
      child: SizedBox(
        width: 320,
        child: Padding(
          padding: const EdgeInsets.all(Espaco.m),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Stack(
                children: [
                  celula.cartao ?? Text(celula.dica),
                  Positioned(
                    top: -8,
                    right: -8,
                    child: IconButton(tooltip: 'Fechar', onPressed: aoFechar, icon: const Icon(Icons.close_rounded, size: 18)),
                  ),
                ],
              ),
              if (acoes.isNotEmpty) ...[
                const SizedBox(height: Espaco.m),
                Wrap(
                  spacing: Espaco.p,
                  runSpacing: Espaco.p,
                  children: [
                    for (final a in acoes)
                      a.principal
                          ? FilledButton.icon(onPressed: a.aoTocar, icon: Icon(a.icone, size: 18), label: Text(a.rotulo))
                          : OutlinedButton.icon(onPressed: a.aoTocar, icon: Icon(a.icone, size: 18), label: Text(a.rotulo)),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Como ler a prateleira: a quantidade de volumes é um padrão visual.
class LegendaVolumes extends StatelessWidget {
  const LegendaVolumes({super.key, this.vidro = false});

  /// Em vidro claro, por cima da cena.
  final bool vidro;

  static const _itens = [(5, 'Tudo certo', Cores.sucesso), (3, 'Diminuindo', Cores.sucesso), (2, 'Atenção', Cores.alerta), (1, 'Acabando', Cores.perigo), (0, 'Acabou', Cores.perigo)];

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final conteudo = Wrap(
      spacing: vidro ? Espaco.m : Espaco.g,
      runSpacing: Espaco.p,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('Como ler a prateleira:', style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
        for (final (n, rotulo, cor) in _itens)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 72,
                height: 22,
                padding: const EdgeInsets.fromLTRB(3, 3, 3, 0),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: cor, width: 3)),
                  color: Cores.fundo,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var k = 0; k < n; k++)
                      Container(
                        width: 10,
                        height: 13,
                        margin: const EdgeInsets.only(right: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFC99D6A),
                          borderRadius: BorderRadius.circular(1.5),
                          border: Border.all(color: const Color(0xFF9E7343), width: .6),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Text(n == 0 ? 'vazia · $rotulo' : '$n · $rotulo', style: t.bodySmall?.copyWith(color: Cores.texto)),
            ],
          ),
      ],
    );
    if (!vidro) return conteudo;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: Colors.white.withValues(alpha: .92), borderRadius: BorderRadius.circular(Raio.m), boxShadow: Sombras.leve),
      child: conteudo,
    );
  }
}
