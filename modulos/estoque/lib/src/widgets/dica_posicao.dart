import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dominio/configuracao.dart';
import 'apoio.dart';

/// Situação de uma posição do mapa, em palavras de quem está no galpão.
/// No mapa, cada situação vira um número fixo de volumes na prateleira
/// (padrão visual, não a quantidade): 5, 3, 2, 1 ou vazia.
enum SituacaoPosicao {
  acabou('Acabou', Icons.error_rounded, Cores.perigo, 0),
  acabando('Acabando', Icons.priority_high_rounded, Cores.perigo, 1),
  atencao('Atenção', Icons.trending_down_rounded, Cores.alerta, 2),
  diminuindo('Diminuindo', Icons.check_circle_outline_rounded, Cores.sucesso, 3),
  ok('Tudo certo', Icons.check_circle_rounded, Cores.sucesso, 5);

  const SituacaoPosicao(this.rotulo, this.icone, this.cor, this.volumes);
  final String rotulo;
  final IconData icone;
  final Color cor;
  final int volumes;

  /// Sem saldo: acabou. Menos da metade do mínimo: acabando. Abaixo do
  /// mínimo: atenção. Até o meio do caminho para o máximo: diminuindo.
  static SituacaoPosicao de(double saldo, ItemCadastro item, [RegraVolumes regra = const RegraVolumes()]) {
    final l = regra.limites(item.minimo, item.maximo);
    if (saldo <= 0) return acabou;
    if (saldo < l.atencao) return acabando;
    if (saldo < l.minimo) return atencao;
    if (saldo < l.cheio) return diminuindo;
    return ok;
  }
}

/// Cartão que aparece ao passar o mouse numa posição: o item, a situação
/// explicada, a barra do saldo entre o mínimo e o máximo e o que fazer.
class DicaPosicao extends StatelessWidget {
  const DicaPosicao({
    super.key,
    required this.item,
    required this.endereco,
    required this.saldo,
    required this.situacao,
    this.dias,
    this.vencimento,
    this.embutido = false,
    this.regra = const RegraVolumes(),
  });

  final ItemCadastro item;
  final String endereco;
  final double saldo;
  final SituacaoPosicao situacao;

  /// Para quantos dias dá o saldo (nulo = sem saída recente).
  final double? dias;

  /// Texto do lote vencendo ou vencido, quando houver.
  final String? vencimento;

  /// Dentro de outro cartão (sem fundo e sombra próprios).
  final bool embutido;

  /// A regra das prateleiras (para mostrar as faixas deste item).
  final RegraVolumes regra;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final un = item.unidade;
    final explicacao = switch (situacao) {
      SituacaoPosicao.acabou => 'Não tem nenhum aqui. Quem precisar vai ficar sem. Peça a compra agora.',
      SituacaoPosicao.acabando =>
        'Tem só ${Formato.quantidade(saldo)} $un, menos da metade do mínimo (${Formato.quantidade(item.minimo)}).${dias == null ? '' : ' Dá para uns ${dias!.floor()} dias.'} Repor já.',
      SituacaoPosicao.diminuindo => 'Tem ${Formato.quantidade(saldo)} $un. Ainda está certo, mas já está baixando.${dias == null ? '' : ' Dá para uns ${dias!.floor()} dias.'}',
      SituacaoPosicao.atencao => 'Tem ${Formato.quantidade(saldo)} $un e o mínimo é ${Formato.quantidade(item.minimo)}.${dias == null ? '' : ' Dá para uns ${dias!.floor()} dias.'} Hora de repor.',
      SituacaoPosicao.ok => 'Tem ${Formato.quantidade(saldo)} $un.${dias == null ? ' Sem saída nos últimos dias.' : ' Dá para uns ${dias!.floor()} dias.'}',
    };
    final teto = item.maximo > 0 ? item.maximo : (item.minimo * 2).clamp(1, double.infinity).toDouble();
    return Container(
      width: embutido ? null : 290,
      padding: embutido ? EdgeInsets.zero : const EdgeInsets.all(Espaco.m),
      decoration: embutido ? null : BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(Raio.m), boxShadow: Sombras.hover),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              ImagemCategoria(item.categoria, tamanho: 40),
              const SizedBox(width: Espaco.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Nº ${item.codigo} · posição $endereco', style: t.bodySmall),
                    Text(item.descricao, style: t.titleSmall),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Espaco.m),
          Row(
            children: [
              Icon(situacao.icone, color: situacao.cor, size: 22),
              const SizedBox(width: Espaco.p),
              Text(
                situacao.rotulo,
                style: t.titleMedium?.copyWith(color: situacao.cor, fontWeight: FontWeight.w800),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(explicacao, style: t.bodySmall?.copyWith(color: Cores.texto)),
          const SizedBox(height: Espaco.m),
          _BarraSaldo(saldo: saldo, minimo: item.minimo, teto: teto, cor: situacao.cor),
          const SizedBox(height: 4),
          Row(
            children: [
              Text('mínimo ${Formato.quantidade(item.minimo)}', style: t.labelSmall),
              const Spacer(),
              Text(item.maximo > 0 ? 'máximo ${Formato.quantidade(item.maximo)}' : '', style: t.labelSmall),
            ],
          ),
          if (vencimento != null) ...[
            const SizedBox(height: Espaco.m),
            Row(
              children: [
                const Icon(Icons.schedule_rounded, size: 18, color: Cores.perigo),
                const SizedBox(width: Espaco.p),
                Expanded(
                  child: Text(
                    vencimento!,
                    style: t.bodySmall?.copyWith(color: Cores.perigo, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ],
          const Divider(height: Espaco.g),
          Text(
            '${situacao.volumes == 0 ? 'Prateleira vazia' : '${situacao.volumes} ${situacao.volumes == 1 ? 'volume' : 'volumes'} na prateleira'} = ${situacao.rotulo.toLowerCase()}',
            style: t.labelSmall?.copyWith(color: Cores.textoSuave),
          ),
          const SizedBox(height: 4),
          FaixasDoItem(minimo: item.minimo, maximo: item.maximo, unidade: item.unidade, regra: regra, atual: situacao),
        ],
      ),
    );
  }
}

class _BarraSaldo extends StatelessWidget {
  const _BarraSaldo({required this.saldo, required this.minimo, required this.teto, required this.cor});
  final double saldo;
  final double minimo;
  final double teto;
  final Color cor;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final w = c.maxWidth;
      final marca = (minimo / teto).clamp(0, 1) * w;
      return SizedBox(
        height: 10,
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(color: Cores.fundo, borderRadius: BorderRadius.circular(5)),
            ),
            Container(
              width: (saldo / teto).clamp(0, 1) * w,
              decoration: BoxDecoration(color: cor, borderRadius: BorderRadius.circular(5)),
            ),
            Positioned(
              left: marca - 1,
              top: 0,
              bottom: 0,
              child: Container(width: 2, color: Cores.texto),
            ),
          ],
        ),
      );
    },
  );
}

/// As faixas de saldo deste item: a partir de quanto mostra 5, 3, 2 e 1.
class FaixasDoItem extends StatelessWidget {
  const FaixasDoItem({super.key, required this.minimo, required this.maximo, required this.unidade, required this.regra, this.atual});
  final double minimo;
  final double maximo;
  final String unidade;
  final RegraVolumes regra;
  final SituacaoPosicao? atual;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final l = regra.limites(minimo, maximo);
    String q(double v) => Formato.quantidade(v.ceilToDouble());
    final faixas = [
      (SituacaoPosicao.ok, 'a partir de ${q(l.cheio)} $unidade'),
      (SituacaoPosicao.diminuindo, l.cheio <= l.minimo ? 'não se aplica' : 'de ${q(l.minimo)} a ${Formato.quantidade(l.cheio.ceilToDouble() - 1)}'),
      (SituacaoPosicao.atencao, 'de ${q(l.atencao)} a ${Formato.quantidade(l.minimo.ceilToDouble() - 1)}'),
      (SituacaoPosicao.acabando, 'de 1 a ${Formato.quantidade(l.atencao.ceilToDouble() - 1)}'),
      (SituacaoPosicao.acabou, 'zero'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (s, texto) in faixas)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 1),
            child: Row(
              children: [
                SizedBox(
                  width: 88,
                  child: Text(
                    '${s.volumes == 0 ? 'vazia' : '${s.volumes} vol.'} · ${s.rotulo}',
                    style: t.labelSmall?.copyWith(fontWeight: s == atual ? FontWeight.w800 : FontWeight.w500, color: s == atual ? s.cor : Cores.textoSuave),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    texto,
                    style: t.labelSmall?.copyWith(fontWeight: s == atual ? FontWeight.w800 : FontWeight.w500, color: s == atual ? Cores.texto : Cores.textoSuave),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
