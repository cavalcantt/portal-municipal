import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/pedagogico_demo.dart';
import '../dados/plano_aula_demo.dart';
import '../dominio/pedagogico.dart';
import '../dominio/plano_aula.dart';

/// 032 · Supervisão escolar e planejamento: visitas com roteiro, checklist e termo oficial.
class SupervisaoTela extends ConsumerStatefulWidget {
  const SupervisaoTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Supervisão escolar e planejamento',
      texto: 'Acompanhe visitas técnicas às unidades escolares com roteiro de conferência, pendências e termo oficial de visita.',
    ),
    PassoAjuda(alvo: 'modo', titulo: 'Visitas, Planejamento ou Pendências', texto: 'Alterne na cápsula fluida 3D e marque cada item do roteiro ao lado.'),
  ];

  @override
  ConsumerState<SupervisaoTela> createState() => _SupervisaoTelaState();
}

class _SupervisaoTelaState extends ConsumerState<SupervisaoTela> {
  int _aba = 0;
  String _busca = '';
  String? _selecionadaId;

  @override
  Widget build(BuildContext context) {
    final visitas = ref.watch(supervisaoProvider);
    final q = _busca.trim().toLowerCase();

    final filtradas = [
      for (final v in visitas)
        if ((_aba != 2 || v.pendencias > 0) &&
            (q.isEmpty || v.escolaNome.toLowerCase().contains(q) || v.objetivo.toLowerCase().contains(q)))
          v,
    ];
    final ativa = filtradas.isEmpty
        ? visitas.first
        : filtradas.firstWhere((v) => v.id == _selecionadaId, orElse: () => filtradas.first);

    return TelaPadrao(
      titulo: 'Supervisão escolar e planejamento',
      subtitulo: 'Roteiros de acompanhamento pedagógico, pendências e termos de visita',
      passos: SupervisaoTela.passos,
      acoes: [
        OutlinedButton.icon(
          onPressed: () => context.go('/educacao/planos-aula'),
          icon: const Icon(Icons.edit_calendar_outlined, size: 18),
          label: const Text('Planos de aula'),
        ),
      ],
      filhos: [
        Grade(
          filhos: [
            CartaoIndicador(rotulo: 'Visitas no bimestre', valor: '${visitas.length}', detalhe: 'com roteiro técnico', icone: Icons.fact_check_outlined, cor: Cores.primaria),
            CartaoIndicador(rotulo: 'Pendências abertas', valor: '${visitas.fold(0, (a, v) => a + v.pendencias)}', detalhe: 'itens em acompanhamento', icone: Icons.pending_actions_outlined, cor: Cores.alerta),
            CartaoIndicador(rotulo: 'Termos emitidos', valor: '${visitas.where((v) => v.termoEmitido).length}', detalhe: 'validados com QR Code', icone: Icons.verified_outlined, cor: Cores.sucesso),
            Builder(
              builder: (_) {
                final aguardando = ref.watch(planosAulaProvider).where((p) => p.status == StatusPlanoAula.aguardandoAprovacao).length;
                return CartaoIndicador(
                  rotulo: 'Planos p/ aprovar',
                  valor: '$aguardando',
                  detalhe: 'planos de aula enviados',
                  icone: Icons.edit_calendar_outlined,
                  cor: aguardando > 0 ? Cores.alerta : Cores.sucesso,
                  onTap: () => context.go('/educacao/planos-aula'),
                );
              },
            ),
          ],
        ),
        AlvoAjuda(
          id: 'modo',
          child: SeletorCapsulaFluida<int>(
            valorSelecionado: _aba,
            itens: const [
              ItemCapsula(valor: 0, rotulo: 'Visitas & Roteiros', icone: Icons.checklist_rounded),
              ItemCapsula(valor: 1, rotulo: 'Planejamento Anual', icone: Icons.edit_calendar_outlined),
              ItemCapsula(valor: 2, rotulo: 'Com Pendências', icone: Icons.warning_amber_outlined),
            ],
            aoMudar: (v) => setState(() => _aba = v),
          ),
        ),
        BarraFiltros(
          dica: 'Buscar escola, supervisor ou objetivo',
          aoBuscar: (v) => setState(() => _busca = v),
          aoExportarExcel: () => _exportar(context, filtradas),
          aoExportarPdf: () => _exportar(context, filtradas),
        ),
        SplitDetalhe(
          flexLista: 5,
          flexDetalhe: 5,
          lista: ListaCartoes<VisitaSupervisao>(
            itens: filtradas,
            vazio: const EstadoVazio(titulo: 'Sem pendências', texto: 'Todas as unidades estão em conformidade neste filtro.'),
            cartao: (v) => CartaoItem(
              inicio: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(color: Cores.primariaSuave, borderRadius: BorderRadius.circular(Raio.m)),
                child: const Icon(Icons.assignment_turned_in_outlined, color: Cores.primaria),
              ),
              titulo: v.escolaNome,
              subtitulo: '${v.protocolo} · ${v.supervisor} · ${Formato.diaMes(v.data)}\n${v.objetivo}',
              alerta: v.pendencias > 0 ? (texto: Formato.plural(v.pendencias, 'pendência'), cor: Cores.alerta) : null,
              explicacaoAlerta: 'Há itens no roteiro de supervisão ainda não concluídos pela unidade.',
              etiquetas: [Etiqueta(v.termoEmitido ? 'Termo emitido' : 'Em visita', cor: v.termoEmitido ? Cores.sucesso : Cores.info)],
              onTap: () => setState(() => _selecionadaId = v.id),
            ),
          ),
          detalhe: Superficie(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Roteiro da Visita · ${ativa.escolaNome}', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(ativa.objetivo, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: Espaco.m),
                for (final (idx, item) in ativa.itensChecklist.indexed)
                  Material(
                    color: Colors.transparent,
                    child: CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      value: item.concluido,
                      title: Text(item.descricao),
                      onChanged: (_) => ref.read(supervisaoProvider.notifier).alternarItemChecklist(ativa.id, idx),
                    ),
                  ),
                const SizedBox(height: Espaco.m),
                FilledButton.icon(
                  onPressed: () {
                    ref.read(supervisaoProvider.notifier).marcarTermoEmitido(ativa.id);
                    mostrarComprovanteOficialModal(
                      context,
                      titulo: 'Termo de Visita de Supervisão Escolar',
                      subtitulo: '${ativa.protocolo} · ${ativa.escolaNome}',
                      codigoValidacao: ativa.protocolo,
                      campos: [
                        (rotulo: 'Unidade visitada', valor: ativa.escolaNome),
                        (rotulo: 'Supervisor(a)', valor: ativa.supervisor),
                        (rotulo: 'Pendências restantes', valor: Formato.plural(ativa.pendencias, 'item')),
                        (rotulo: 'Data da vistoria', valor: Formato.data(ativa.data)),
                      ],
                    );
                  },
                  icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                  label: const Text('Emitir Termo de Visita'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _exportar(BuildContext context, List<VisitaSupervisao> lista) {
    mostrarPreviaExportacaoModal(
      context,
      titulo: 'Relatório de Supervisão Escolar',
      subtitulo: '${lista.length} visitas',
      colunas: const ['Protocolo', 'Escola', 'Supervisor', 'Pendências', 'Termo'],
      linhas: [
        for (final v in lista) [v.protocolo, v.escolaNome, v.supervisor, '${v.pendencias}', v.termoEmitido ? 'Emitido' : 'Em aberto'],
      ],
    );
  }
}
