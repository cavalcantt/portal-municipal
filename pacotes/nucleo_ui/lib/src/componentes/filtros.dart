import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tema/tokens.dart';
import 'cartoes.dart';
import 'modal.dart';
import 'selecao.dart';
import 'textos.dart';

part 'filtros_botoes.dart';

/// Período escolhido no filtro.
@immutable
class Periodo {
  const Periodo(this.inicio, this.fim, this.rotulo);
  final DateTime inicio;
  final DateTime fim;
  final String rotulo;

  bool contem(DateTime d) => !d.isBefore(inicio) && !d.isAfter(fim);

  /// Atalhos prontos a partir de hoje.
  static List<Periodo> atalhos(DateTime hoje) {
    final dia = DateTime(hoje.year, hoje.month, hoje.day);
    final fimDoDia = dia.add(const Duration(hours: 23, minutes: 59));
    return [
      Periodo(dia.subtract(const Duration(days: 6)), fimDoDia, 'Últimos 7 dias'),
      Periodo(dia.subtract(const Duration(days: 29)), fimDoDia, 'Últimos 30 dias'),
      Periodo(DateTime(hoje.year, hoje.month), fimDoDia, 'Este mês'),
      Periodo(DateTime(hoje.year, ((hoje.month - 1) ~/ 3) * 3 + 1), fimDoDia, 'Este trimestre'),
      Periodo(DateTime(hoje.year), fimDoDia, 'Ano letivo ${hoje.year}'),
    ];
  }
}

/// Um campo do multifiltro (ex.: "Escola", com as escolas como opções).
@immutable
class GrupoFiltro {
  const GrupoFiltro(this.titulo, this.opcoes);
  final String titulo;
  final List<String> opcoes;
}

/// Filtro rápido (no máximo 4 por tela; o resto vai no multifiltro).
@immutable
class FiltroRapido {
  const FiltroRapido(this.rotulo, {this.contagem});
  final String rotulo;
  final int? contagem;
}

/// Barra de filtros padrão de toda tela com informação: busca (atalho Ctrl+K
/// ou "/"), período, até 4 filtros rápidos e o multifiltro.
///
/// O multifiltro abre na modal padrão com um campo por grupo (seleção
/// múltipla com pesquisa, como uma LOV) e o período. Nada de nuvem de tags.
class BarraFiltros extends StatefulWidget {
  const BarraFiltros({
    super.key,
    required this.aoBuscar,
    this.dica = 'Buscar',
    this.periodo,
    this.aoMudarPeriodo,
    this.hoje,
    this.rapidos = const [],
    this.rapidoAtual,
    this.aoMudarRapido,
    this.grupos = const [],
    this.selecionados = const {},
    this.aoMudarSelecionados,
    this.opcoesOrdenacao = const [],
    this.ordenacaoAtual,
    this.aoMudarOrdenacao,
    this.aoExportarExcel,
    this.aoExportarPdf,
    this.direita,
  }) : assert(rapidos.length <= 4, 'No máximo 4 filtros rápidos: o resto vai no multifiltro');

  final ValueChanged<String> aoBuscar;
  final String dica;

  final Periodo? periodo;
  final ValueChanged<Periodo>? aoMudarPeriodo;
  final DateTime? hoje;

  final List<FiltroRapido> rapidos;
  final int? rapidoAtual;
  final ValueChanged<int>? aoMudarRapido;

  final List<GrupoFiltro> grupos;

  /// Seleção do multifiltro: título do grupo → opções marcadas.
  final Map<String, Set<String>> selecionados;
  final ValueChanged<Map<String, Set<String>>>? aoMudarSelecionados;

  /// Opções de ordenação customizáveis (ex.: 'Nome (A-Z)', 'Data recente', 'Código').
  final List<String> opcoesOrdenacao;
  final String? ordenacaoAtual;
  final ValueChanged<String>? aoMudarOrdenacao;

  /// Callbacks para exportação de dados.
  final VoidCallback? aoExportarExcel;
  final VoidCallback? aoExportarPdf;

  /// Peça no canto direito da barra (ex.: o seletor Cartões / Grade).
  final Widget? direita;

  @override
  State<BarraFiltros> createState() => _BarraFiltrosState();
}

class _BarraFiltrosState extends State<BarraFiltros> {
  final _foco = FocusNode();
  final _texto = TextEditingController();

  @override
  void dispose() {
    _foco.dispose();
    _texto.dispose();
    super.dispose();
  }

  int get _marcados => widget.selecionados.values.fold(0, (s, v) => s + v.length);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    final busca = TextField(
      focusNode: _foco,
      controller: _texto,
      onChanged: widget.aoBuscar,
      decoration: InputDecoration(
        prefixIcon: const Icon(Icons.search_rounded),
        hintText: widget.dica,
        suffixIcon: Padding(
          padding: const EdgeInsets.only(right: Espaco.p),
          child: Center(
            widthFactor: 1,
            child: Tooltip(
              message: 'Atalho para buscar: Ctrl K ou /. Esc limpa.',
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: Cores.fundo, borderRadius: BorderRadius.circular(Raio.p)),
                child: Text('Ctrl K', style: t.bodySmall?.copyWith(fontSize: 11.5, fontWeight: FontWeight.w600)),
              ),
            ),
          ),
        ),
      ),
    );
    if (MediaQuery.sizeOf(context).width < Quebra.celular) return _celular(context);
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): _foco.requestFocus,
        const SingleActivator(LogicalKeyboardKey.keyK, meta: true): _foco.requestFocus,
        const SingleActivator(LogicalKeyboardKey.slash): () {
          if (!_foco.hasFocus) _foco.requestFocus();
        },
        const SingleActivator(LogicalKeyboardKey.escape): () {
          _texto.clear();
          widget.aoBuscar('');
          _foco.unfocus();
        },
      },
      child: Focus(
        autofocus: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Superficie(
              padding: const EdgeInsets.symmetric(horizontal: Espaco.m, vertical: Espaco.p),
              child: Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: Espaco.m,
                      runSpacing: Espaco.m,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        ConstrainedBox(constraints: const BoxConstraints(minWidth: 280, maxWidth: 460), child: busca),
                        if (widget.periodo != null && widget.aoMudarPeriodo != null)
                          BotaoFiltro(icone: Icons.calendar_month_outlined, rotulo: widget.periodo!.rotulo, onTap: () => _escolherPeriodo(context)),
                        if (widget.grupos.isNotEmpty)
                          BotaoFiltro(icone: Icons.tune_rounded, rotulo: _marcados == 0 ? 'Filtros' : 'Filtros ($_marcados)', ativo: _marcados > 0, onTap: () => _abrirMultifiltro(context)),
                        if (widget.opcoesOrdenacao.isNotEmpty)
                          BotaoFiltro(
                            icone: Icons.sort_rounded,
                            rotulo: widget.ordenacaoAtual == null ? 'Ordenar' : 'Ordem: ${widget.ordenacaoAtual}',
                            ativo: widget.ordenacaoAtual != null,
                            onTap: () => _escolherOrdenacao(context),
                          ),
                        if (widget.aoExportarExcel != null || widget.aoExportarPdf != null)
                          BotaoFiltro(icone: Icons.file_download_outlined, rotulo: 'Exportar', onTap: () => _mostrarMenuExportar(context)),
                      ],
                    ),
                  ),
                  if (widget.direita != null) ...[const SizedBox(width: Espaco.m), widget.direita!],
                ],
              ),
            ),
            if (widget.rapidos.isNotEmpty) ...[
              const SizedBox(height: Espaco.m),
              Wrap(
                spacing: Espaco.p,
                runSpacing: Espaco.p,
                children: [
                  for (final (i, r) in widget.rapidos.indexed)
                    _Pilula(
                      rotulo: r.contagem == null ? r.rotulo : '${r.rotulo}  ${Formato.inteiro(r.contagem!)}',
                      ativo: widget.rapidoAtual == i,
                      cor: cor,
                      onTap: () => widget.aoMudarRapido?.call(i),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Celular: a busca com o botão de filtros ao lado; período, ordem e
  /// exportar numa fileira que desliza; as pílulas numa linha só. Sem o
  /// "Ctrl K" (não há teclado) e sem o seletor de grade.
  Widget _celular(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;
    final extras = <Widget>[
      if (widget.periodo != null && widget.aoMudarPeriodo != null) BotaoFiltro(icone: Icons.calendar_month_outlined, rotulo: widget.periodo!.rotulo, onTap: () => _escolherPeriodo(context)),
      if (widget.opcoesOrdenacao.isNotEmpty)
        BotaoFiltro(icone: Icons.sort_rounded, rotulo: widget.ordenacaoAtual ?? 'Ordenar', ativo: widget.ordenacaoAtual != null, onTap: () => _escolherOrdenacao(context)),
      if (widget.aoExportarExcel != null || widget.aoExportarPdf != null) BotaoFiltro(icone: Icons.file_download_outlined, rotulo: 'Exportar', onTap: () => _mostrarMenuExportar(context)),
    ];
    Widget fileira(List<Widget> filhos) => SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          for (final (i, f) in filhos.indexed) ...[if (i > 0) const SizedBox(width: Espaco.p), f],
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                focusNode: _foco,
                controller: _texto,
                onChanged: (v) {
                  setState(() {});
                  widget.aoBuscar(v);
                },
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search_rounded),
                  hintText: widget.dica,
                  filled: true,
                  fillColor: Cores.superficie,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(Raio.total), borderSide: BorderSide.none),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(Raio.total), borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(Raio.total),
                    borderSide: BorderSide(color: cor, width: 1.4),
                  ),
                  suffixIcon: _texto.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Limpar a busca',
                          onPressed: () {
                            _texto.clear();
                            setState(() {});
                            widget.aoBuscar('');
                          },
                          icon: const Icon(Icons.close_rounded, size: 18),
                        ),
                ),
              ),
            ),
            if (widget.grupos.isNotEmpty) ...[
              const SizedBox(width: Espaco.p),
              Badge(
                isLabelVisible: _marcados > 0,
                label: Text('$_marcados'),
                child: IconButton(
                  tooltip: _marcados == 0 ? 'Filtros' : 'Filtros ($_marcados)',
                  onPressed: () => _abrirMultifiltro(context),
                  style: IconButton.styleFrom(minimumSize: const Size(48, 48), backgroundColor: _marcados > 0 ? cor : Cores.superficie, foregroundColor: _marcados > 0 ? Colors.white : cor),
                  icon: const Icon(Icons.tune_rounded),
                ),
              ),
            ],
          ],
        ),
        if (extras.isNotEmpty) ...[const SizedBox(height: Espaco.m), fileira(extras)],
        if (widget.rapidos.isNotEmpty) ...[
          const SizedBox(height: Espaco.m),
          fileira([
            for (final (i, r) in widget.rapidos.indexed)
              _Pilula(rotulo: r.contagem == null ? r.rotulo : '${r.rotulo}  ${Formato.inteiro(r.contagem!)}', ativo: widget.rapidoAtual == i, cor: cor, onTap: () => widget.aoMudarRapido?.call(i)),
          ]),
        ],
      ],
    );
  }

  Future<void> _escolherPeriodo(BuildContext context) async {
    final escolhido = await escolherPeriodo(context, hoje: widget.hoje ?? DateTime.now(), atual: widget.periodo);
    if (escolhido != null) widget.aoMudarPeriodo?.call(escolhido);
  }

  Future<void> _abrirMultifiltro(BuildContext context) async {
    final selecao = {
      for (final e in widget.selecionados.entries) e.key: {...e.value},
    };
    var periodo = widget.periodo;
    await mostrarModal<void>(
      context,
      titulo: 'Filtros',
      subtitulo: 'Escolha o que quer ver. Cada campo tem pesquisa.',
      conteudo: (context) => StatefulBuilder(
        builder: (context, atualizar) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (periodo != null && widget.aoMudarPeriodo != null) ...[
              CampoResumo(
                rotulo: 'Período',
                valor: periodo!.rotulo,
                icone: Icons.calendar_month_outlined,
                onTap: () async {
                  final p = await escolherPeriodo(context, hoje: widget.hoje ?? DateTime.now(), atual: periodo);
                  if (p != null) atualizar(() => periodo = p);
                },
              ),
              const SizedBox(height: Espaco.g),
            ],
            for (final g in widget.grupos) ...[
              CampoMultiSelecao(rotulo: g.titulo, opcoes: g.opcoes, selecionadas: selecao[g.titulo] ?? <String>{}, aoMudar: (s) => atualizar(() => selecao[g.titulo] = s)),
              const SizedBox(height: Espaco.g),
            ],
          ],
        ),
      ),
      acoes: (context) => [
        TextButton(
          onPressed: () {
            widget.aoMudarSelecionados?.call({});
            Navigator.pop(context);
          },
          child: const Text('Limpar tudo'),
        ),
        FilledButton(
          onPressed: () {
            widget.aoMudarSelecionados?.call(selecao);
            if (periodo != null && periodo != widget.periodo) widget.aoMudarPeriodo?.call(periodo!);
            Navigator.pop(context);
          },
          child: const Text('Aplicar'),
        ),
      ],
    );
  }

  Future<void> _escolherOrdenacao(BuildContext context) async {
    await mostrarModal<void>(
      context,
      titulo: 'Ordenar dados',
      subtitulo: 'Escolha a ordem desejada para os registros exibidos.',
      conteudo: (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final opc in widget.opcoesOrdenacao)
            ListTile(
              title: Text(opc),
              trailing: widget.ordenacaoAtual == opc ? Icon(Icons.check_rounded, color: Theme.of(context).colorScheme.primary) : null,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Raio.m)),
              onTap: () {
                widget.aoMudarOrdenacao?.call(opc);
                Navigator.of(ctx).pop();
              },
            ),
        ],
      ),
    );
  }

  Future<void> _mostrarMenuExportar(BuildContext context) async {
    await mostrarModal<void>(
      context,
      titulo: 'Exportar dados',
      subtitulo: 'Selecione o formato desejado para transporte ou impressão.',
      conteudo: (ctx) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.aoExportarExcel != null)
            ListTile(
              leading: const Icon(Icons.table_view_outlined, color: Cores.sucesso),
              title: const Text('Exportar para Excel (CSV)'),
              subtitle: const Text('Planilha com todos os registros filtrados'),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Raio.m)),
              onTap: () {
                Navigator.of(ctx).pop();
                widget.aoExportarExcel!();
              },
            ),
          if (widget.aoExportarPdf != null) ...[
            const SizedBox(height: Espaco.p),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf_outlined, color: Cores.perigo),
              title: const Text('Exportar para PDF / Imprimir'),
              subtitle: const Text('Documento oficial formatado com prévia'),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Raio.m)),
              onTap: () {
                Navigator.of(ctx).pop();
                widget.aoExportarPdf!();
              },
            ),
          ],
        ],
      ),
    );
  }
}
