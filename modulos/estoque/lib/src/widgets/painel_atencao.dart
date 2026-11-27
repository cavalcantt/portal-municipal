import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/motor.dart';
import '../dominio/servicos.dart';
import 'apoio.dart';
import 'ficha_item.dart';
import 'formularios.dart';

/// Uma pendência do painel: o que é, por que importa e o que fazer.
typedef Pendencia = ({String grupo, String selo, int peso, Color cor, IconData icone, String titulo, String texto, List<Widget> Function(BuildContext) acoes});

/// "Precisa de atenção": o topo do painel. Junta o que está sem saldo,
/// abaixo do mínimo, vencido ou vencendo e os serviços sem baixa, do mais
/// grave para o mais leve, cada um com a ação ali mesmo.
class PainelAtencao extends ConsumerStatefulWidget {
  const PainelAtencao({super.key});

  @override
  ConsumerState<PainelAtencao> createState() => _PainelAtencaoState();
}

class _PainelAtencaoState extends ConsumerState<PainelAtencao> {
  String? _grupo;
  bool _todas = false;

  List<Pendencia> _pendencias(BuildContext context) {
    final cad = ref.watch(cadastrosProvider);
    final motor = ref.watch(motorProvider);
    final hoje = ref.watch(hojeProvider);
    final config = ref.watch(configuracaoProvider);
    final alertas = ref.watch(alertasProvider);
    final r = <Pendencia>[];
    for (final a in alertas) {
      final i = cad.item(a.item);
      if (i == null) continue;
      final compra = motor.sugestaoCompra(a.item, hoje: hoje);
      switch (a.tipo) {
        case TipoAlerta.semSaldo || TipoAlerta.abaixoMinimo:
          r.add((
            grupo: a.tipo == TipoAlerta.semSaldo ? 'Sem saldo' : 'Abaixo do mínimo',
            selo: a.tipo == TipoAlerta.semSaldo ? 'Acabou' : 'Repor',
            peso: a.tipo == TipoAlerta.semSaldo ? 0 : 2,
            cor: a.tipo == TipoAlerta.semSaldo ? Cores.perigo : Cores.alerta,
            icone: a.tipo == TipoAlerta.semSaldo ? Icons.remove_shopping_cart_outlined : Icons.trending_down_rounded,
            titulo: i.rotulo,
            texto: '${a.explicacao}${compra > 0 ? ' Comprar ${Formato.quantidade(compra)} ${i.unidade}.' : ''}',
            acoes: (ctx) => [
              TextButton(
                onPressed: () => abrirEntrada(ctx, ref, item: i.codigo),
                child: const Text('Entrada'),
              ),
              FilledButton.tonal(onPressed: () => ctx.go('/compras?itens=${i.codigo}'), child: const Text('Cotar')),
            ],
          ));
        case TipoAlerta.vencido || TipoAlerta.vencendo:
          r.add((
            grupo: 'Validade',
            selo: a.tipo == TipoAlerta.vencido ? 'Vencido' : 'Vence logo',
            peso: a.tipo == TipoAlerta.vencido ? 1 : 3,
            cor: a.tipo == TipoAlerta.vencido ? Cores.perigo : Cores.alerta,
            icone: Icons.event_busy_outlined,
            titulo: i.rotulo,
            texto: a.explicacao,
            acoes: (ctx) => [
              if (a.tipo == TipoAlerta.vencido && a.lote != null && a.local != null)
                FilledButton.tonal(
                  onPressed: () {
                    ref.read(acoesEstoqueProvider).descartar(item: i.codigo, local: a.local!, lote: a.lote!, motivo: config.motivosDescarte.first);
                    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text('Lote ${a.lote} descartado.')));
                  },
                  child: const Text('Descartar'),
                )
              else
                TextButton(onPressed: () => abrirFichaItem(ctx, ref, i.codigo), child: const Text('Ver lotes')),
            ],
          ));
        case TipoAlerta.parado || TipoAlerta.acimaMaximo:
          break;
      }
    }
    if (config.usaServicos) {
      for (final at in ref.watch(atendimentosProvider).where((a) => !a.kitBaixado && a.etapa != EtapaAtendimento.concluido)) {
        r.add((
          grupo: '${config.servicos} sem baixa',
          selo: 'Sem baixa',
          peso: 1,
          cor: Cores.info,
          icone: Icons.assignment_late_outlined,
          titulo: '${at.codigo} · ${at.familia}',
          texto: 'O ${config.kit.toLowerCase()} ainda não saiu do estoque. Aberto ${Formato.dataHora(at.abertura)} · ${nomeLocal(cad, at.sala)}.',
          acoes: (ctx) => [FilledButton.tonal(onPressed: () => ctx.go('/estoque/atendimentos'), child: const Text('Baixar kit'))],
        ));
      }
    }
    r.sort((a, b) => a.peso.compareTo(b.peso));
    return r;
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final todas = _pendencias(context);
    final grupos = <String, ({int n, Color cor})>{};
    for (final p in todas) {
      final g = grupos[p.grupo];
      grupos[p.grupo] = (n: (g?.n ?? 0) + 1, cor: g?.cor ?? p.cor);
    }
    final filtradas = [
      for (final p in todas)
        if (_grupo == null || p.grupo == _grupo) p,
    ];
    final visiveis = _todas ? filtradas : filtradas.take(5).toList();
    final graves = todas.where((p) => p.cor == Cores.perigo).length;

    return Superficie(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: Espaco.m,
            runSpacing: Espaco.p,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(todas.isEmpty ? Icons.verified_outlined : Icons.priority_high_rounded, color: todas.isEmpty ? Cores.sucesso : (graves > 0 ? Cores.perigo : Cores.alerta)),
                  const SizedBox(width: Espaco.p),
                  Text('Precisa de atenção', style: t.titleLarge),
                  const SizedBox(width: Espaco.p),
                  Text(todas.isEmpty ? 'tudo em ordem' : Formato.plural(todas.length, 'pendência', 'pendências'), style: t.bodySmall),
                ],
              ),
              Wrap(
                spacing: Espaco.p,
                runSpacing: Espaco.p,
                children: [
                  _Filtro(rotulo: 'Todas', n: todas.length, cor: Cores.texto, ativo: _grupo == null, aoTocar: () => setState(() => _grupo = null)),
                  for (final g in grupos.entries)
                    _Filtro(rotulo: g.key, n: g.value.n, cor: g.value.cor, ativo: _grupo == g.key, aoTocar: () => setState(() => _grupo = _grupo == g.key ? null : g.key)),
                ],
              ),
            ],
          ),
          const SizedBox(height: Espaco.m),
          if (visiveis.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Espaco.m),
              child: Text('Nenhum item sem saldo, abaixo do mínimo ou vencendo.', style: t.bodyMedium),
            )
          else
            for (final (i, p) in visiveis.indexed) ...[if (i > 0) const Divider(height: 1), _LinhaPendencia(p: p)],
          if (filtradas.length > 5)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(onPressed: () => setState(() => _todas = !_todas), child: Text(_todas ? 'Mostrar só as 5 mais graves' : 'Ver todas (${filtradas.length})')),
            ),
        ],
      ),
    );
  }
}

class _Filtro extends StatelessWidget {
  const _Filtro({required this.rotulo, required this.n, required this.cor, required this.ativo, required this.aoTocar});
  final String rotulo;
  final int n;
  final Color cor;
  final bool ativo;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => Toque(
    onTap: aoTocar,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      padding: const EdgeInsets.symmetric(horizontal: Espaco.m, vertical: 6),
      decoration: BoxDecoration(color: ativo ? cor : Cores.fundo, borderRadius: BorderRadius.circular(Raio.total)),
      child: Text(
        '$rotulo  $n',
        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5, color: ativo ? Colors.white : cor),
      ),
    ),
  );
}

/// Uma pendência numa linha: ícone, o que é, por quê, o selo e a ação.
class _LinhaPendencia extends StatelessWidget {
  const _LinhaPendencia({required this.p});
  final Pendencia p;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final texto = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(p.titulo, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
        Text(p.texto, style: t.bodySmall),
      ],
    );
    final acoes = Wrap(spacing: Espaco.p, runSpacing: Espaco.p, children: p.acoes(context));
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Espaco.m),
      child: LayoutBuilder(
        builder: (context, c) => c.maxWidth < 720
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(p.icone, color: p.cor, size: 22),
                      const SizedBox(width: Espaco.m),
                      Expanded(child: texto),
                      const SizedBox(width: Espaco.p),
                      EtiquetaAlerta(p.selo, cor: p.cor, explicacao: p.texto),
                    ],
                  ),
                  const SizedBox(height: Espaco.p),
                  Align(alignment: Alignment.centerRight, child: acoes),
                ],
              )
            : Row(
                children: [
                  Icon(p.icone, color: p.cor, size: 22),
                  const SizedBox(width: Espaco.m),
                  Expanded(child: texto),
                  const SizedBox(width: Espaco.m),
                  EtiquetaAlerta(p.selo, cor: p.cor, explicacao: p.texto),
                  const SizedBox(width: Espaco.m),
                  acoes,
                ],
              ),
      ),
    );
  }
}
