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
