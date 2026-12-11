import 'package:flutter/material.dart';

import '../tema/tokens.dart';
import 'cartoes.dart';
import 'grade_funcional_modelos.dart';

/// Seletor pequeno de Cartões ou Grade (dois ícones numa pílula). Fica no
/// canto direito da barra de filtros.
class SeletorVisao extends StatelessWidget {
  const SeletorVisao({super.key, required this.modo, required this.aoMudar});
  final ModoVisaoDados modo;
  final ValueChanged<ModoVisaoDados> aoMudar;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;
    Widget botao(ModoVisaoDados m, String dica) {
      final ativo = m == modo;
      return Tooltip(
        message: dica,
        child: Semantics(
          button: true,
          selected: ativo,
          label: dica,
          child: InkWell(
            borderRadius: BorderRadius.circular(Raio.p),
            onTap: () => aoMudar(m),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 34,
              height: 30,
              decoration: BoxDecoration(color: ativo ? cor : Colors.transparent, borderRadius: BorderRadius.circular(Raio.p)),
              child: Icon(m.icone, size: 17, color: ativo ? Colors.white : Cores.textoSuave),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: Cores.fundo, borderRadius: BorderRadius.circular(Raio.m)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [botao(ModoVisaoDados.cartoes, 'Ver em cartões'), const SizedBox(width: 2), botao(ModoVisaoDados.grade, 'Ver em grade (planilha)')]),
    );
  }
}

/// Linha logo acima da lista: a contagem à esquerda e os botões de ação à
/// direita (Novo, Entrada, Saída...). Os botões ficam perto do que eles mudam,
/// não no topo da tela.
class BarraAcoesLista extends StatelessWidget {
  const BarraAcoesLista({super.key, required this.acoes, this.contagem, this.dica});
  final List<Widget> acoes;
  final String? contagem;
  final String? dica;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    if (MediaQuery.sizeOf(context).width < Quebra.celular) {
      // celular: a contagem em texto à esquerda e os botões numa fileira que
      // desliza, alinhada à direita (nada de botões soltos em várias linhas)
      return Row(
        children: [
          if (contagem != null) Text(contagem!, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(width: Espaco.m),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                reverse: true,
                child: Row(
                  children: [
                    for (final (i, a) in acoes.indexed) ...[if (i > 0) const SizedBox(width: Espaco.p), a],
                  ],
                ),
              ),
            ),
          ),
        ],
      );
    }
    return Wrap(
      spacing: Espaco.m,
      runSpacing: Espaco.p,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Wrap(
          spacing: Espaco.p,
          runSpacing: Espaco.p,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (contagem != null) Etiqueta(contagem!, cor: cor, icone: Icons.list_alt_rounded),
            if (dica != null) Text(dica!, style: t.bodySmall),
          ],
        ),
        Wrap(spacing: Espaco.p, runSpacing: Espaco.p, children: acoes),
      ],
    );
  }
}
