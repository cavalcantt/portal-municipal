import 'package:flutter/material.dart';

import '../tema/tokens.dart';
import 'capsula_fluida.dart';
import 'cartoes.dart';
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
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    final contagem = widget.rotuloContagem ?? Formato.plural(widget.itens.length, 'registro');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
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
                Etiqueta(contagem, cor: cor, icone: Icons.list_alt_rounded),
                if (widget.dicaTopo != null)
                  Text(widget.dicaTopo!, style: t.bodySmall),
              ],
            ),
            SeletorCapsulaFluida<ModoVisaoDados>(
              altura: 38,
              valorSelecionado: _modo,
              aoMudar: (m) => setState(() => _modo = m),
              itens: [
                ItemCapsula(
                  valor: ModoVisaoDados.cartoes,
                  rotulo: ModoVisaoDados.cartoes.rotulo,
                  icone: ModoVisaoDados.cartoes.icone,
                ),
                ItemCapsula(
                  valor: ModoVisaoDados.grade,
                  rotulo: ModoVisaoDados.grade.rotulo,
                  icone: ModoVisaoDados.grade.icone,
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: Espaco.m),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 240),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: _modo == ModoVisaoDados.cartoes
              ? KeyedSubtree(
                  key: const ValueKey('visao_cartoes'),
                  child: widget.construtorCartoes(context, widget.itens),
                )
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
