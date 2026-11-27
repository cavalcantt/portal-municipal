import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../tema/tokens.dart';
import 'exportacao.dart';
import 'grade_funcional_barras.dart';
import 'grade_funcional_importacao.dart';
import 'grade_funcional_modais.dart';
import 'grade_funcional_modelos.dart';
import 'grade_funcional_motor.dart';
import 'grade_funcional_tabela.dart';

/// Grade tabular interativa com ordenação por coluna, filtros por palavra/operadores,
/// colunas calculadas (fx), agrupamento, importação CSV/Excel e agregações ao vivo.
class GradeFuncional<T> extends StatefulWidget {
  const GradeFuncional({
    super.key,
    required this.titulo,
    required this.itens,
    required this.colunas,
    this.chaveItem,
    this.subtituloExportacao,
    this.aoTocarItem,
    this.exemploCsvImportacao,
    this.aoImportarLinhas,
    this.calculadasIniciais = const [],
    this.porPagina = 25,
    this.exibirFiltrosInicialmente = true,
  });

  final String titulo;
  final List<T> itens;
  final List<ColunaGrade<T>> colunas;
  final Object Function(T item)? chaveItem;
  final String? subtituloExportacao;
  final void Function(T item)? aoTocarItem;
  final String? exemploCsvImportacao;
  final int Function(List<List<String>> linhas, List<String> cabecalhos)? aoImportarLinhas;
  final List<ColunaCalculada<T>> calculadasIniciais;
  final int porPagina;
  final bool exibirFiltrosInicialmente;

  @override
  State<GradeFuncional<T>> createState() => _GradeFuncionalState<T>();
}

class _GradeFuncionalState<T> extends State<GradeFuncional<T>> {
  final _scrollHorizontal = ScrollController();
  final Map<String, TextEditingController> _ctrlFiltros = {};
  final Map<String, String> _filtrosColuna = {};
  final Map<String, TipoAgregacao> _agregacoes = {};
  final Set<Object> _selecionados = {};
  final Set<String> _gruposRecolhidos = {};

  late List<ColunaGrade<T>> _ordemColunas;
  late Set<String> _visiveis;
  late List<ColunaCalculada<T>> _calculadas;

  String? _colunaOrdenacao;
  DirecaoOrdenacaoGrade _direcao = DirecaoOrdenacaoGrade.nenhuma;
  DensidadeGrade _densidade = DensidadeGrade.confortavel;
  String? _colunaAgrupamento;
  String? _colunaResumoAtiva;
  late bool _exibirFiltros;
  int _pagina = 0;

  @override
  void initState() {
    super.initState();
    _exibirFiltros = widget.exibirFiltrosInicialmente;
    _sincronizarColunas(inicial: true);
    _calculadas = [...widget.calculadasIniciais];
  }

  @override
  void didUpdateWidget(covariant GradeFuncional<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.colunas.length != widget.colunas.length || !_mesmasChaves(oldWidget.colunas, widget.colunas)) {
      _sincronizarColunas(inicial: false);
    }
    final validas = {for (final i in widget.itens) _chaveDe(i)};
    _selecionados.removeWhere((k) => !validas.contains(k));
  }

  @override
  void dispose() {
    _scrollHorizontal.dispose();
    for (final c in _ctrlFiltros.values) {
      c.dispose();
    }
    super.dispose();
  }

  bool _mesmasChaves(List<ColunaGrade<T>> a, List<ColunaGrade<T>> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].chave != b[i].chave) return false;
    }
    return true;
  }

  void _sincronizarColunas({required bool inicial}) {
    _ordemColunas = [...widget.colunas];
    _visiveis = {for (final c in widget.colunas) if (c.visivelInicial) c.chave};
    if (_visiveis.isEmpty && widget.colunas.isNotEmpty) _visiveis.add(widget.colunas.first.chave);
    for (final c in widget.colunas) {
      _agregacoes.putIfAbsent(c.chave, () => c.agregacaoEfetiva);
    }
    final numericas = [for (final c in widget.colunas) if (c.ehNumerica) c];
    if (inicial && numericas.isNotEmpty) _colunaResumoAtiva = numericas.first.chave;
  }

  Object _chaveDe(T item) => widget.chaveItem?.call(item) ?? (item as Object);
  Map<String, ColunaGrade<T>> get _mapa => {for (final c in _ordemColunas) c.chave: c};
  List<ColunaGrade<T>> get _visiveisCols => [for (final c in _ordemColunas) if (_visiveis.contains(c.chave)) c];

  TextEditingController _ctrlPara(String chave) =>
      _ctrlFiltros.putIfAbsent(chave, () => TextEditingController(text: _filtrosColuna[chave] ?? ''));

  void _limparFiltros() {
    for (final c in _ctrlFiltros.values) {
      c.clear();
    }
    setState(() {
      _filtrosColuna.clear();
      _pagina = 0;
    });
  }

  List<T> _aplicarFiltros(List<T> base, Map<String, ColunaGrade<T>> mapa) {
    final ativos = _filtrosColuna.entries.where((e) => e.value.trim().isNotEmpty).toList();
    if (ativos.isEmpty) return base;
    return [for (final item in base) if (_atendeFiltros(item, ativos, mapa)) item];
  }

  bool _atendeFiltros(T item, List<MapEntry<String, String>> ativos, Map<String, ColunaGrade<T>> mapa) {
    for (final f in ativos) {
      final col = mapa[f.key];
      if (col != null) {
        if (!MotorGradeFuncional.correspondeFiltroPalavra(col.texto(item), col.numero?.call(item), f.value)) {
          return false;
        }
      } else {
        final calc = _calculadas.where((c) => c.chave == f.key).firstOrNull;
        if (calc != null) {
          final v = calc.calcular(item, mapa);
          if (!MotorGradeFuncional.correspondeFiltroPalavra(calc.formatar(v), v, f.value)) return false;
        }
      }
    }
    return true;
  }

  List<T> _aplicarOrdenacao(List<T> base, Map<String, ColunaGrade<T>> mapa) {
    if (_colunaOrdenacao == null || _direcao == DirecaoOrdenacaoGrade.nenhuma) return base;
    final copia = [...base];
    final mult = _direcao == DirecaoOrdenacaoGrade.crescente ? 1 : -1;
    final col = mapa[_colunaOrdenacao!];
    if (col != null) {
      copia.sort((a, b) => col.comparar(a, b) * mult);
      return copia;
    }
    final calc = _calculadas.where((c) => c.chave == _colunaOrdenacao!).firstOrNull;
    if (calc != null) {
      copia.sort((a, b) {
        final va = calc.calcular(a, mapa);
        final vb = calc.calcular(b, mapa);
        if (va == null && vb == null) return 0;
        if (va == null) return 1;
        if (vb == null) return -1;
        return va.compareTo(vb) * mult;
      });
    }
    return copia;
  }

  void _alternarOrdenacao(String chave) => setState(() {
        if (_colunaOrdenacao != chave) {
          _colunaOrdenacao = chave;
          _direcao = DirecaoOrdenacaoGrade.crescente;
        } else if (_direcao == DirecaoOrdenacaoGrade.crescente) {
          _direcao = DirecaoOrdenacaoGrade.decrescente;
        } else {
          _colunaOrdenacao = null;
          _direcao = DirecaoOrdenacaoGrade.nenhuma;
        }
        _pagina = 0;
      });

  @override
  Widget build(BuildContext context) {
    final mapa = _mapa;
    final visiveis = _visiveisCols;
    final filtrados = _aplicarFiltros(widget.itens, mapa);
    final ordenados = _aplicarOrdenacao(filtrados, mapa);

    final totalPaginas = (ordenados.length / widget.porPagina).ceil().clamp(1, 999);
    final pagAtual = _pagina.clamp(0, totalPaginas - 1);
    final ini = pagAtual * widget.porPagina;
    final fim = math.min(ini + widget.porPagina, ordenados.length);
    final paginaItens = ordenados.sublist(ini, fim);

    final numericas = [for (final c in visiveis) if (c.ehNumerica) c];
    final todosNum = [for (final c in _ordemColunas) if (c.ehNumerica) c];
    final baseResumo = _selecionados.isNotEmpty
        ? [for (final i in ordenados) if (_selecionados.contains(_chaveDe(i))) i]
        : ordenados;
    final colResumo = (_colunaResumoAtiva != null && numericas.any((c) => c.chave == _colunaResumoAtiva))
        ? mapa[_colunaResumoAtiva!]
        : numericas.firstOrNull;

    return Container(
      decoration: BoxDecoration(
        color: Cores.superficie,
        borderRadius: BorderRadius.circular(Raio.g),
        border: Border.all(color: Cores.borda),
        boxShadow: Sombras.media,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BarraFerramentasGrade(
            filtrados: ordenados.length,
            total: widget.itens.length,
            filtrosAtivos: _filtrosColuna.values.where((v) => v.trim().isNotEmpty).length,
            calculadasAtivas: _calculadas.length,
            exibirFiltros: _exibirFiltros,
            temNumericas: todosNum.isNotEmpty,
            temImportacao: widget.aoImportarLinhas != null,
            temDados: ordenados.isNotEmpty,
            aoImportar: () => mostrarImportacaoGradeModal(
              context,
              titulo: widget.titulo,
              colunasEsperadas: [for (final c in _ordemColunas) c.titulo],
              exemploCsv: widget.exemploCsvImportacao ?? '${[for (final c in _ordemColunas) c.titulo].join(';')}\n',
              aoConfirmarImportacao: widget.aoImportarLinhas!,
            ),
            aoAbrirCalculadora: () => mostrarCalculadoraGradeModal<T>(
              context,
              colunasNumericas: todosNum,
              calculadasAtuais: _calculadas,
              exemploItem: ordenados.firstOrNull ?? widget.itens.firstOrNull,
              mapaColunas: mapa,
              aoAdicionar: (nova) => setState(() {
                _calculadas.add(nova);
                _agregacoes[nova.chave] = nova.agregacao;
              }),
              aoRemover: (chave) => setState(() {
                _calculadas.removeWhere((c) => c.chave == chave);
                if (_colunaOrdenacao == chave) _colunaOrdenacao = null;
              }),
            ),
            aoAbrirColunas: () => mostrarColunasGradeModal<T>(
              context,
              colunasOrdenadas: _ordemColunas,
              chavesVisiveis: _visiveis,
              densidade: _densidade,
              colunaAgrupamento: _colunaAgrupamento,
              aoAplicar: (ordem, vis, dens, agr) => setState(() {
                _ordemColunas = ordem;
                _visiveis = vis;
                _densidade = dens;
                _colunaAgrupamento = agr;
              }),
            ),
            aoAlternarFiltros: () => setState(() => _exibirFiltros = !_exibirFiltros),
            aoExportar: () => _abrirExportacao(context, ordenados, visiveis, mapa),
          ),
          ChipsFiltrosGrade<T>(
            filtros: _filtrosColuna,
            mapa: mapa,
            colunaOrdenacao: _colunaOrdenacao,
            direcao: _direcao,
            colunaAgrupamento: _colunaAgrupamento,
            aoRemoverFiltro: (k) {
              _ctrlPara(k).clear();
              setState(() {
                _filtrosColuna.remove(k);
                _pagina = 0;
              });
            },
            aoLimparOrdenacao: () => setState(() {
              _colunaOrdenacao = null;
              _direcao = DirecaoOrdenacaoGrade.nenhuma;
            }),
            aoLimparAgrupamento: () => setState(() => _colunaAgrupamento = null),
            aoLimparTudo: _limparFiltros,
          ),
          LayoutBuilder(
            builder: (ctx, c) {
              final soma = 44.0 + visiveis.fold<double>(0, (s, col) => s + col.largura) + (_calculadas.length * 140.0);
              return Scrollbar(
                controller: _scrollHorizontal,
                thumbVisibility: soma > c.maxWidth,
                child: SingleChildScrollView(
                  controller: _scrollHorizontal,
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: math.max(c.maxWidth, soma),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TabelaGradeFuncional<T>(
                          visiveis: visiveis,
                          calculadas: _calculadas,
                          mapa: mapa,
                          ordenados: ordenados,
                          paginaItens: paginaItens,
                          colGrupo: _colunaAgrupamento != null ? mapa[_colunaAgrupamento!] : null,
                          densidade: _densidade,
                          exibirFiltros: _exibirFiltros,
                          colunaOrdenacao: _colunaOrdenacao,
                          direcao: _direcao,
                          selecionados: _selecionados,
                          gruposRecolhidos: _gruposRecolhidos,
                          chaveDe: _chaveDe,
                          ctrlPara: _ctrlPara,
                          aoAlternarOrdenacao: _alternarOrdenacao,
                          aoMudarFiltro: (k, v) => setState(() {
                            v.trim().isEmpty ? _filtrosColuna.remove(k) : _filtrosColuna[k] = v;
                            _pagina = 0;
                          }),
                          aoAlternarTodos: (marcar) => setState(() {
                            final chaves = [for (final i in ordenados) _chaveDe(i)];
                            marcar ? _selecionados.addAll(chaves) : _selecionados.removeAll(chaves);
                          }),
                          aoAlternarItem: (k, marcar) => setState(() => marcar ? _selecionados.add(k) : _selecionados.remove(k)),
                          aoAlternarGrupo: (g) => setState(
                            () => _gruposRecolhidos.contains(g) ? _gruposRecolhidos.remove(g) : _gruposRecolhidos.add(g),
                          ),
                          aoTocarItem: widget.aoTocarItem,
                          aoLimparFiltros: _limparFiltros,
                        ),
                        if (ordenados.isNotEmpty)
                          RodapeAgregacoesGrade<T>(
                            ordenados: ordenados,
                            visiveis: visiveis,
                            calculadas: _calculadas,
                            mapa: mapa,
                            agregacoes: _agregacoes,
                            aoCiclarAgregacao: (k, tipo) =>
                                setState(() => _agregacoes[k] = tipo.proximo(permitirMatematicas: true)),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          if (totalPaginas > 1)
            PaginacaoGrade(atual: pagAtual, total: totalPaginas, de: ini + 1, ate: fim, registros: ordenados.length, aoMudar: (p) => setState(() => _pagina = p)),
          BarraResumoGrade<T>(
            baseResumo: baseResumo,
            selecaoAtiva: _selecionados.isNotEmpty,
            numericas: numericas,
            colResumo: colResumo,
            aoSelecionarColuna: (k) => setState(() => _colunaResumoAtiva = k),
          ),
        ],
      ),
    );
  }

  void _abrirExportacao(BuildContext context, List<T> ordenados, List<ColunaGrade<T>> visiveis, Map<String, ColunaGrade<T>> mapa) {
    mostrarPreviaExportacaoModal(
      context,
      titulo: widget.titulo,
      subtitulo: widget.subtituloExportacao ?? '${ordenados.length} registros visíveis na grade',
      colunas: [for (final c in visiveis) c.titulo, for (final calc in _calculadas) calc.titulo],
      linhas: [
        for (final item in ordenados)
          [for (final c in visiveis) c.textoExportacao(item), for (final calc in _calculadas) calc.formatar(calc.calcular(item, mapa))],
      ],
      aoBaixarExcel: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Planilha CSV/Excel da grade gerada com sucesso.'))),
      aoBaixarPdf: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Documento PDF da grade preparado para impressão.'))),
    );
  }
}
