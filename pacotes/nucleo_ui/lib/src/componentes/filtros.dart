import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../tema/tokens.dart';
import 'modal.dart';
import 'textos.dart';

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

/// Um grupo do multifiltro (ex.: "Escola", com as escolas como opções).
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
/// ou "/"), período, até 4 filtros rápidos e o multifiltro com pesquisa.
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
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: Cores.fundo, borderRadius: BorderRadius.circular(Raio.p)),
              child: Text('Ctrl K', style: t.bodySmall?.copyWith(fontSize: 11.5, fontWeight: FontWeight.w600)),
            ),
          ),
        ),
      ),
    );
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
            Wrap(
              spacing: Espaco.m,
              runSpacing: Espaco.m,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                ConstrainedBox(constraints: const BoxConstraints(minWidth: 280, maxWidth: 460), child: busca),
                if (widget.periodo != null && widget.aoMudarPeriodo != null)
                  _BotaoFiltro(
                    icone: Icons.calendar_month_outlined,
                    rotulo: widget.periodo!.rotulo,
                    onTap: () => _escolherPeriodo(context),
                  ),
                if (widget.grupos.isNotEmpty)
                  _BotaoFiltro(
                    icone: Icons.tune_rounded,
                    rotulo: _marcados == 0 ? 'Filtros' : 'Filtros ($_marcados)',
                    ativo: _marcados > 0,
                    onTap: () => _abrirMultifiltro(context),
                  ),
              ],
            ),
            if (widget.rapidos.isNotEmpty) ...[
              const SizedBox(height: Espaco.m),
              Wrap(
                spacing: Espaco.p,
                runSpacing: Espaco.p,
                children: [
                  for (final (i, r) in widget.rapidos.indexed)
                    _Rapido(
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

  Future<void> _escolherPeriodo(BuildContext context) async {
    final hoje = widget.hoje ?? DateTime.now();
    final escolhido = await showModalBottomSheet<Periodo>(
      context: context,
      showDragHandle: true,
      backgroundColor: Cores.superficie,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Espaco.gg, 0, Espaco.gg, Espaco.gg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Período', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: Espaco.m),
              for (final p in Periodo.atalhos(hoje))
                ListTile(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Raio.m)),
                  selected: p.rotulo == widget.periodo?.rotulo,
                  leading: const Icon(Icons.event_outlined),
                  title: Text(p.rotulo),
                  subtitle: Text('${Formato.data(p.inicio)} a ${Formato.data(p.fim)}'),
                  onTap: () => Navigator.pop(context, p),
                ),
              ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Raio.m)),
                leading: const Icon(Icons.date_range_outlined),
                title: const Text('Escolher datas'),
                onTap: () async {
                  final r = await showDateRangePicker(
                    context: context,
                    firstDate: DateTime(hoje.year - 5),
                    lastDate: DateTime(hoje.year + 1, 12, 31),
                    initialDateRange: widget.periodo == null ? null : DateTimeRange(start: widget.periodo!.inicio, end: widget.periodo!.fim),
                  );
                  if (r != null && context.mounted) {
                    Navigator.pop(context, Periodo(r.start, r.end, '${Formato.data(r.start)} a ${Formato.data(r.end)}'));
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
    if (escolhido != null) widget.aoMudarPeriodo?.call(escolhido);
  }

  Future<void> _abrirMultifiltro(BuildContext context) async {
    final selecao = {for (final e in widget.selecionados.entries) e.key: {...e.value}};
    await mostrarModal<void>(
      context,
      titulo: 'Filtros',
      subtitulo: 'Marque o que quer ver. Use a busca para achar rápido.',
      conteudo: (context) => _Multifiltro(grupos: widget.grupos, selecao: selecao),
      acoes: (context) => [
        TextButton(
          onPressed: () {
            selecao.clear();
            widget.aoMudarSelecionados?.call({});
            Navigator.pop(context);
          },
          child: const Text('Limpar tudo'),
        ),
        FilledButton(
          onPressed: () {
            widget.aoMudarSelecionados?.call(selecao);
            Navigator.pop(context);
          },
          child: const Text('Aplicar'),
        ),
      ],
    );
  }
}

class _Multifiltro extends StatefulWidget {
  const _Multifiltro({required this.grupos, required this.selecao});
  final List<GrupoFiltro> grupos;
  final Map<String, Set<String>> selecao;

  @override
  State<_Multifiltro> createState() => _MultifiltroState();
}

class _MultifiltroState extends State<_Multifiltro> {
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    final b = _busca.toLowerCase();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          autofocus: true,
          decoration: const InputDecoration(prefixIcon: Icon(Icons.search_rounded), hintText: 'Pesquisar nos filtros'),
          onChanged: (v) => setState(() => _busca = v),
        ),
        const SizedBox(height: Espaco.gg),
        for (final g in widget.grupos) ...[
          Builder(builder: (context) {
            final opcoes = [for (final o in g.opcoes) if (b.isEmpty || o.toLowerCase().contains(b)) o];
            if (opcoes.isEmpty) return const SizedBox.shrink();
            final marcadas = widget.selecao[g.titulo] ?? <String>{};
            return Padding(
              padding: const EdgeInsets.only(bottom: Espaco.gg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(g.titulo, style: t.titleMedium),
                  const SizedBox(height: Espaco.p),
                  Wrap(
                    spacing: Espaco.p,
                    runSpacing: Espaco.p,
                    children: [
                      for (final o in opcoes)
                        _Rapido(
                          rotulo: o,
                          ativo: marcadas.contains(o),
                          cor: cor,
                          comMarca: true,
                          onTap: () => setState(() {
                            final s = widget.selecao.putIfAbsent(g.titulo, () => <String>{});
                            s.contains(o) ? s.remove(o) : s.add(o);
                          }),
                        ),
                    ],
                  ),
                ],
              ),
            );
          }),
        ],
      ],
    );
  }
}

/// Botão de filtro (período, multifiltro): leve, arredondado, com ícone.
class _BotaoFiltro extends StatelessWidget {
  const _BotaoFiltro({required this.icone, required this.rotulo, required this.onTap, this.ativo = false});
  final IconData icone;
  final String rotulo;
  final VoidCallback onTap;
  final bool ativo;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;
    // sombra POR FORA (dentro do Material ela escurece o botão)
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ativo ? cor.withValues(alpha: .08) : Cores.superficie,
        borderRadius: BorderRadius.circular(Raio.m),
        boxShadow: ativo ? null : Sombras.leve,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(Raio.m),
          onTap: onTap,
          child: SizedBox(
            height: Medidas.botao,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Espaco.g),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icone, size: 18, color: ativo ? cor : Cores.textoSuave),
                  const SizedBox(width: Espaco.p),
                  Text(rotulo, style: TextStyle(fontWeight: FontWeight.w600, color: ativo ? cor : Cores.texto)),
                  const SizedBox(width: Espaco.xs),
                  Icon(Icons.expand_more_rounded, size: 18, color: ativo ? cor : Cores.textoSuave),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pílula selecionável (filtro rápido e opção do multifiltro).
class _Rapido extends StatelessWidget {
  const _Rapido({required this.rotulo, required this.ativo, required this.cor, required this.onTap, this.comMarca = false});
  final String rotulo;
  final bool ativo;
  final Color cor;
  final VoidCallback onTap;
  final bool comMarca;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 180),
    decoration: BoxDecoration(
      color: ativo ? cor : Cores.superficie,
      borderRadius: BorderRadius.circular(Raio.total),
      boxShadow: ativo ? null : Sombras.leve,
    ),
    child: Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: BorderRadius.circular(Raio.total),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (comMarca) ...[
                Icon(ativo ? Icons.check_circle_rounded : Icons.add_circle_outline_rounded, size: 16, color: ativo ? Colors.white : Cores.textoSuave),
                const SizedBox(width: 6),
              ],
              Text(rotulo, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: ativo ? Colors.white : Cores.texto)),
            ],
          ),
        ),
      ),
    ),
  );
}
