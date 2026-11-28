import 'package:flutter/material.dart';

import '../tema/tokens.dart';
import 'acoes_lista.dart';
import 'grade_funcional.dart';
import 'grade_funcional_modelos.dart';
import 'textos.dart';

/// Alternador fluido entre visualização em Cards e Grade Funcional tabular
/// com importação CSV, ordenação, filtros por palavra, cálculos e agregações.
class VisaoDados<T> extends StatefulWidget {
  const VisaoDados({
    super.key,
    required this.titulo,
    required this.itens,
    required this.colunas,
    required this.construtorCartoes,
    this.modoInicial = ModoVisaoDados.cartoes,
    this.chaveItem,
    this.subtituloExportacao,
    this.aoTocarItem,
    this.exemploCsvImportacao,
    this.aoImportarLinhas,
    this.calculadasIniciais = const [],
    this.rotuloContagem,
    this.dicaTopo,
    this.filtros,
    this.acoes = const [],
  });

  final String titulo;
  final List<T> itens;
  final List<ColunaGrade<T>> colunas;
  final Widget Function(BuildContext context, List<T> itens) construtorCartoes;
  final ModoVisaoDados modoInicial;
  final Object Function(T item)? chaveItem;
  final String? subtituloExportacao;
  final void Function(T item)? aoTocarItem;
  final String? exemploCsvImportacao;
  final int Function(List<List<String>> linhas, List<String> cabecalhos)? aoImportarLinhas;
  final List<ColunaCalculada<T>> calculadasIniciais;
  final String? rotuloContagem;
  final String? dicaTopo;

  /// Barra de filtros da lista. Recebe o seletor Cartões / Grade para pôr no
  /// canto direito: `filtros: (seletor) => BarraFiltros(..., direita: seletor)`.
  final Widget Function(Widget seletor)? filtros;

  /// Botões de ação da lista (Novo, Entrada...), logo acima dos cartões.
  final List<Widget> acoes;

  @override
  State<VisaoDados<T>> createState() => _VisaoDadosState<T>();
}

class _VisaoDadosState<T> extends State<VisaoDados<T>> {
  late ModoVisaoDados _modo;

  @override
  void initState() {
    super.initState();
    _modo = widget.modoInicial;
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.rotuloContagem;
    final contagem = r == null ? Formato.plural(widget.itens.length, 'registro') : (RegExp(r'\d').hasMatch(r) ? r : '${Formato.inteiro(widget.itens.length)} $r');
    // celular: sempre em cartões (a grade é para o computador), sem o seletor
    final celular = MediaQuery.sizeOf(context).width < Quebra.celular;
    final modo = celular ? ModoVisaoDados.cartoes : _modo;
    final Widget seletor = celular ? const SizedBox.shrink() : SeletorVisao(modo: _modo, aoMudar: (m) => setState(() => _modo = m));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.filtros != null) ...[widget.filtros!(seletor), const SizedBox(height: Espaco.m)],
        BarraAcoesLista(contagem: contagem, dica: widget.dicaTopo, acoes: [...widget.acoes, if (widget.filtros == null && !celular) seletor]),
        const SizedBox(height: Espaco.m),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: modo == ModoVisaoDados.cartoes
              ? KeyedSubtree(key: const ValueKey('visao_cartoes'), child: widget.construtorCartoes(context, widget.itens))
              : KeyedSubtree(
                  key: const ValueKey('visao_grade'),
                  child: GradeFuncional<T>(
                    titulo: widget.titulo,
                    itens: widget.itens,
                    colunas: widget.colunas,
                    chaveItem: widget.chaveItem,
                    subtituloExportacao: widget.subtituloExportacao,
                    aoTocarItem: widget.aoTocarItem,
                    exemploCsvImportacao: widget.exemploCsvImportacao,
                    aoImportarLinhas: widget.aoImportarLinhas,
                    calculadasIniciais: widget.calculadasIniciais,
                  ),
                ),
        ),
      ],
    );
  }
}
