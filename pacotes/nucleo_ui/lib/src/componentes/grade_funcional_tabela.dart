import 'package:flutter/material.dart';

import '../tema/tokens.dart';
import 'cartoes.dart';
import 'grade_funcional_modelos.dart';
import 'grade_funcional_motor.dart';
import 'textos.dart';

/// Corpo tabular da [GradeFuncional] com cabeçalho ordenável, filtros por palavra e grupos recolhíveis.
class TabelaGradeFuncional<T> extends StatelessWidget {
  const TabelaGradeFuncional({
    super.key,
    required this.visiveis,
    required this.calculadas,
    required this.mapa,
    required this.ordenados,
    required this.paginaItens,
    required this.colGrupo,
    required this.densidade,
    required this.exibirFiltros,
    required this.colunaOrdenacao,
    required this.direcao,
    required this.selecionados,
    required this.gruposRecolhidos,
    required this.chaveDe,
    required this.ctrlPara,
    required this.aoAlternarOrdenacao,
    required this.aoMudarFiltro,
    required this.aoAlternarTodos,
    required this.aoAlternarItem,
    required this.aoAlternarGrupo,
    required this.aoTocarItem,
    required this.aoLimparFiltros,
  });

  final List<ColunaGrade<T>> visiveis;
  final List<ColunaCalculada<T>> calculadas;
  final Map<String, ColunaGrade<T>> mapa;
  final List<T> ordenados;
  final List<T> paginaItens;
  final ColunaGrade<T>? colGrupo;
  final DensidadeGrade densidade;
  final bool exibirFiltros;
  final String? colunaOrdenacao;
  final DirecaoOrdenacaoGrade direcao;
  final Set<Object> selecionados;
  final Set<String> gruposRecolhidos;
  final Object Function(T item) chaveDe;
  final TextEditingController Function(String chave) ctrlPara;
  final void Function(String chave) aoAlternarOrdenacao;
  final void Function(String chave, String texto) aoMudarFiltro;
  final void Function(bool marcar) aoAlternarTodos;
  final void Function(Object chave, bool marcar) aoAlternarItem;
  final void Function(String grupo) aoAlternarGrupo;
  final void Function(T item)? aoTocarItem;
  final VoidCallback aoLimparFiltros;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _cabecalho(context, cor),
        if (exibirFiltros) _linhaFiltros(),
        if (ordenados.isEmpty)
          _vazio()
        else if (colGrupo != null)
          ..._linhasAgrupadas(context, colGrupo!, cor)
        else
          for (var i = 0; i < paginaItens.length; i++) _linhaRegistro(context, paginaItens[i], i, cor),
      ],
    );
  }

  Widget _cabecalho(BuildContext context, Color cor) {
    final t = Theme.of(context).textTheme;
    final todos = ordenados.isNotEmpty && ordenados.every((i) => selecionados.contains(chaveDe(i)));
    return Container(
      color: Color.lerp(Cores.superficie, cor, 0.055),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: Checkbox(value: todos, onChanged: ordenados.isEmpty ? null : (v) => aoAlternarTodos(v == true)),
          ),
          for (final col in visiveis) _celulaCabecalho(t, col.chave, col.titulo, col.largura, col.ehNumerica, cor),
          for (final calc in calculadas) _celulaCabecalho(t, calc.chave, 'fx ${calc.titulo}', 140, true, cor),
        ],
      ),
    );
  }

  Widget _celulaCabecalho(TextTheme t, String chave, String titulo, double largura, bool numerica, Color cor) {
    final ordenada = colunaOrdenacao == chave && direcao != DirecaoOrdenacaoGrade.nenhuma;
    return InkWell(
      onTap: () => aoAlternarOrdenacao(chave),
      child: Container(
        width: largura,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
        child: Row(
          mainAxisAlignment: numerica ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            Flexible(
              child: Text(
                titulo,
                textAlign: numerica ? TextAlign.right : TextAlign.left,
                style: t.bodySmall?.copyWith(fontWeight: FontWeight.w800, color: ordenada ? cor : Cores.texto),
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              ordenada
                  ? (direcao == DirecaoOrdenacaoGrade.crescente ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded)
                  : Icons.unfold_more_rounded,
              size: 15,
              color: ordenada ? cor : Cores.textoFraco,
            ),
          ],
        ),
      ),
    );
  }

  Widget _linhaFiltros() => Container(
        color: Cores.fundo,
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            const SizedBox(width: 44, child: Icon(Icons.search_rounded, size: 16, color: Cores.textoFraco)),
            for (final col in visiveis) _campoFiltro(col.chave, col.largura, col.ehNumerica ? 'Ex: >=80' : 'Palavra...'),
            for (final calc in calculadas) _campoFiltro(calc.chave, 140, 'Ex: >10'),
          ],
        ),
      );

  Widget _campoFiltro(String chave, double largura, String dica) {
    final ctrl = ctrlPara(chave);
    return Container(
      width: largura,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: TextField(
        controller: ctrl,
        onChanged: (v) => aoMudarFiltro(chave, v),
        style: const TextStyle(fontSize: 12.5),
        decoration: InputDecoration(
          isDense: true,
          hintText: dica,
          contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          suffixIcon: ctrl.text.isEmpty
              ? null
              : IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(maxWidth: 26, maxHeight: 26),
                  onPressed: () {
                    ctrl.clear();
                    aoMudarFiltro(chave, '');
                  },
                  icon: const Icon(Icons.close_rounded, size: 14),
                ),
        ),
      ),
    );
  }

  List<Widget> _linhasAgrupadas(BuildContext context, ColunaGrade<T> grupoCol, Color cor) {
    final t = Theme.of(context).textTheme;
    final grupos = <String, List<T>>{};
    for (final item in paginaItens) {
      final rotulo = grupoCol.texto(item).isEmpty ? 'Sem informação' : grupoCol.texto(item);
      grupos.putIfAbsent(rotulo, () => []).add(item);
    }
    final primeiraNum = visiveis.where((c) => c.ehNumerica).firstOrNull;
    final out = <Widget>[];
    for (final entry in grupos.entries) {
      final recolhido = gruposRecolhidos.contains(entry.key);
      final agg = primeiraNum == null
          ? null
          : MotorGradeFuncional.calcularAgregacao([for (final i in entry.value) primeiraNum.numero?.call(i)]);
      final resumo = agg == null
          ? Formato.plural(entry.value.length, 'item', 'itens')
          : '${Formato.plural(entry.value.length, 'item', 'itens')} · Soma ${primeiraNum!.titulo}: '
              '${MotorGradeFuncional.formatarAgregacao(TipoAgregacao.soma, agg, formatador: primeiraNum.formatarNumero)}';

      out.add(
        InkWell(
          onTap: () => aoAlternarGrupo(entry.key),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: Espaco.m, vertical: 9),
            decoration: BoxDecoration(
              color: Color.lerp(Cores.superficie, cor, 0.08),
              border: const Border(top: BorderSide(color: Cores.borda), bottom: BorderSide(color: Cores.borda)),
            ),
            child: Row(
              children: [
                Icon(recolhido ? Icons.chevron_right_rounded : Icons.expand_more_rounded, size: 18, color: cor),
                const SizedBox(width: 6),
                Expanded(child: Text('${grupoCol.titulo}: ${entry.key}', style: t.titleSmall?.copyWith(color: cor))),
                Text(resumo, style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: Cores.textoSuave)),
              ],
            ),
          ),
        ),
      );
      if (!recolhido) {
        for (var i = 0; i < entry.value.length; i++) {
          out.add(_linhaRegistro(context, entry.value[i], i, cor));
        }
      }
    }
    return out;
  }

  Widget _linhaRegistro(BuildContext context, T item, int indice, Color cor) {
    final t = Theme.of(context).textTheme;
    final chave = chaveDe(item);
    final marcada = selecionados.contains(chave);
    final corLinha = marcada ? Color.lerp(Cores.superficie, cor, 0.07)! : (indice.isEven ? Cores.superficie : Cores.fundo);

    return Material(
      color: corLinha,
      child: InkWell(
        onTap: aoTocarItem == null ? null : () => aoTocarItem!(item),
        child: Container(
          constraints: BoxConstraints(minHeight: densidade.alturaLinha),
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: Cores.borda))),
          child: Row(
            children: [
              SizedBox(
                width: 44,
                child: Checkbox(value: marcada, onChanged: (v) => aoAlternarItem(chave, v == true)),
              ),
              for (final col in visiveis)
                Container(
                  width: col.largura,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  alignment: col.ehNumerica ? Alignment.centerRight : Alignment.centerLeft,
                  child: col.celula != null
                      ? col.celula!(context, item)
                      : Text(
                          col.texto(item),
                          textAlign: col.ehNumerica ? TextAlign.right : TextAlign.left,
                          style: col.ehNumerica
                              ? t.bodyMedium?.copyWith(fontFeatures: const [FontFeature.tabularFigures()])
                              : t.bodyMedium,
                        ),
                ),
              for (final calc in calculadas)
                Container(
                  width: 140,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  alignment: Alignment.centerRight,
                  child: Text(
                    calc.formatar(calc.calcular(item, mapa)),
                    textAlign: TextAlign.right,
                    style: t.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: cor,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _vazio() => Padding(
        padding: const EdgeInsets.all(Espaco.g),
        child: Column(
          children: [
            const EstadoVazio(
              titulo: 'Nenhum registro na grade',
              texto: 'Limpe os filtros por palavra ou importe novos registros em CSV.',
              icone: Icons.filter_alt_off_rounded,
            ),
            const SizedBox(height: Espaco.m),
            OutlinedButton(onPressed: aoLimparFiltros, child: const Text('Limpar filtros')),
          ],
        ),
      );
}
