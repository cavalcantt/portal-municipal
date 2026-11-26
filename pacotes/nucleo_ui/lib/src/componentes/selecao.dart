import 'package:flutter/material.dart';

import '../tema/tokens.dart';
import 'filtros.dart';
import 'modal.dart';
import 'textos.dart';

/// Escolha de período na modal padrão (na web não usamos painel de baixo).
Future<Periodo?> escolherPeriodo(BuildContext context, {required DateTime hoje, Periodo? atual}) {
  return mostrarModal<Periodo>(
    context,
    titulo: 'Período',
    subtitulo: 'Escolha um atalho ou as datas de início e fim.',
    conteudo: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final p in Periodo.atalhos(hoje)) ...[
          OpcaoLista(
            titulo: p.rotulo,
            subtitulo: '${Formato.data(p.inicio)} a ${Formato.data(p.fim)}',
            marcada: p.rotulo == atual?.rotulo,
            onTap: () => Navigator.pop(context, p),
          ),
          const SizedBox(height: Espaco.p),
        ],
        OpcaoLista(
          titulo: 'Escolher as datas',
          subtitulo: 'Início e fim no calendário',
          icone: Icons.date_range_outlined,
          onTap: () async {
            final r = await showDateRangePicker(
              context: context,
              firstDate: DateTime(hoje.year - 5),
              lastDate: DateTime(hoje.year + 1, 12, 31),
              initialDateRange: atual == null ? null : DateTimeRange(start: atual.inicio, end: atual.fim),
            );
            if (r != null && context.mounted) {
              Navigator.pop(context, Periodo(r.start, r.end, '${Formato.data(r.start)} a ${Formato.data(r.end)}'));
            }
          },
        ),
      ],
    ),
  );
}

/// Seleção múltipla com pesquisa (LOV): mostra o que está marcado e, ao
/// tocar, abre a lista com busca e caixas de marcar, dentro da própria modal.
class CampoMultiSelecao extends StatefulWidget {
  const CampoMultiSelecao({super.key, required this.rotulo, required this.opcoes, required this.selecionadas, required this.aoMudar});
  final String rotulo;
  final List<String> opcoes;
  final Set<String> selecionadas;
  final ValueChanged<Set<String>> aoMudar;

  @override
  State<CampoMultiSelecao> createState() => _CampoMultiSelecaoState();
}

class _CampoMultiSelecaoState extends State<CampoMultiSelecao> {
  bool _aberto = false;
  String _busca = '';

  String get _resumo {
    final s = widget.selecionadas;
    if (s.isEmpty) return 'Todos';
    if (s.length <= 2) return s.join(', ');
    return '${s.length} selecionados';
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final cor = Theme.of(context).colorScheme.primary;
    final b = _busca.toLowerCase();
    final visiveis = [for (final o in widget.opcoes) if (b.isEmpty || o.toLowerCase().contains(b)) o];
    return DecoratedBox(
      decoration: BoxDecoration(color: Cores.superficie, borderRadius: BorderRadius.circular(Raio.m), boxShadow: Sombras.leve),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CampoResumo(
            rotulo: widget.rotulo,
            valor: _resumo,
            icone: _aberto ? Icons.expand_less_rounded : Icons.expand_more_rounded,
            semFundo: true,
            onTap: () => setState(() => _aberto = !_aberto),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: !_aberto
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.fromLTRB(Espaco.g, 0, Espaco.g, Espaco.g),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          autofocus: true,
                          decoration: InputDecoration(prefixIcon: const Icon(Icons.search_rounded), hintText: 'Pesquisar ${widget.rotulo.toLowerCase()}'),
                          onChanged: (v) => setState(() => _busca = v),
                        ),
                        const SizedBox(height: Espaco.p),
                        Row(
                          children: [
                            TextButton(onPressed: () => widget.aoMudar({...widget.selecionadas, ...visiveis}), child: const Text('Marcar todos')),
                            TextButton(onPressed: () => widget.aoMudar({}), child: const Text('Limpar')),
                            const Spacer(),
                            Text('${widget.selecionadas.length} de ${widget.opcoes.length}', style: t.bodySmall),
                          ],
                        ),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 260),
                          child: ListView(
                            shrinkWrap: true,
                            children: [
                              for (final o in visiveis)
                                CheckboxListTile(
                                  dense: true,
                                  value: widget.selecionadas.contains(o),
                                  activeColor: cor,
                                  controlAffinity: ListTileControlAffinity.leading,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Raio.p)),
                                  title: Text(o, style: t.bodyMedium),
                                  onChanged: (v) {
                                    final s = {...widget.selecionadas};
                                    v == true ? s.add(o) : s.remove(o);
                                    widget.aoMudar(s);
                                  },
                                ),
                              if (visiveis.isEmpty) Padding(padding: const EdgeInsets.all(Espaco.g), child: Text('Nada com esse nome.', style: t.bodySmall)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Linha de campo: rótulo pequeno em cima, valor embaixo, ícone à direita.
class CampoResumo extends StatelessWidget {
  const CampoResumo({super.key, required this.rotulo, required this.valor, required this.icone, required this.onTap, this.semFundo = false});
  final String rotulo;
  final String valor;
  final IconData icone;
  final VoidCallback onTap;
  final bool semFundo;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final conteudo = InkWell(
      borderRadius: BorderRadius.circular(Raio.m),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Espaco.g, vertical: Espaco.m),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(rotulo, style: t.bodySmall),
                  const SizedBox(height: 2),
                  Text(valor, style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            Icon(icone, color: Theme.of(context).colorScheme.primary),
          ],
        ),
      ),
    );
    if (semFundo) return Material(type: MaterialType.transparency, child: conteudo);
    return DecoratedBox(
      decoration: BoxDecoration(color: Cores.superficie, borderRadius: BorderRadius.circular(Raio.m), boxShadow: Sombras.leve),
      child: Material(type: MaterialType.transparency, child: conteudo),
    );
  }
}

/// Opção de uma lista de escolha dentro da modal (ex.: atalho de período).
class OpcaoLista extends StatelessWidget {
  const OpcaoLista({super.key, required this.titulo, required this.subtitulo, required this.onTap, this.marcada = false, this.icone = Icons.event_outlined});
  final String titulo;
  final String subtitulo;
  final VoidCallback onTap;
  final bool marcada;
  final IconData icone;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;
    final t = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: marcada ? cor.withValues(alpha: .08) : Cores.superficie,
        borderRadius: BorderRadius.circular(Raio.m),
        boxShadow: marcada ? null : Sombras.leve,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(Raio.m),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Espaco.g, vertical: Espaco.m),
            child: Row(
              children: [
                Icon(icone, color: cor),
                const SizedBox(width: Espaco.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(titulo, style: t.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                      Text(subtitulo, style: t.bodySmall),
                    ],
                  ),
                ),
                if (marcada) Icon(Icons.check_circle_rounded, color: cor),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

