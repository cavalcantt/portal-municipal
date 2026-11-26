import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/unidades_demo.dart';
import '../dominio/unidades.dart';

/// 030 · Manutenção predial, TI, telefonia, infraestrutura e agendamento de espaços sem conflito.
class ManutencaoEspacosTela extends ConsumerStatefulWidget {
  const ManutencaoEspacosTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Manutenção, TI, Telefonia e Espaços Físicos',
      texto: 'Registre chamados prediais, de suporte técnico e telefonia com localização no mapa, e agende espaços físicos sem choque de horário.',
    ),
    PassoAjuda(alvo: 'modo', titulo: 'Chamados ou Espaços', texto: 'Alterne na cápsula fluida 3D entre ordens de serviço georreferenciadas e a agenda de espaços.'),
    PassoAjuda(alvo: 'acao', titulo: 'Novo chamado ou reserva', texto: 'Abra uma solicitação ou reserve quadra/auditório com verificação automática de conflito.'),
  ];

  @override
  ConsumerState<ManutencaoEspacosTela> createState() => _ManutencaoEspacosTelaState();
}

class _ManutencaoEspacosTelaState extends ConsumerState<ManutencaoEspacosTela> {
  int _aba = 0;
  String _busca = '';
  String? _chamadoSelId;

  @override
  Widget build(BuildContext context) {
    final dados = ref.watch(manutencaoProvider);
    final hoje = ref.watch(hojeProvider);
    final q = _busca.trim().toLowerCase();

    final chamados = [
      for (final c in dados.chamados)
        if (q.isEmpty || c.titulo.toLowerCase().contains(q) || c.escolaNome.toLowerCase().contains(q)) c,
    ];
    final agendamentos = [
      for (final a in dados.agendamentos)
        if (q.isEmpty || a.espaco.toLowerCase().contains(q) || a.escolaNome.toLowerCase().contains(q)) a,
    ];
    final ativo = chamados.isEmpty
        ? (dados.chamados.isEmpty ? null : dados.chamados.first)
        : chamados.firstWhere((c) => c.id == _chamadoSelId, orElse: () => chamados.first);

    return TelaPadrao(
      titulo: 'Manutenção, infraestrutura e espaços',
      subtitulo: 'Chamados prediais, TI, telefonia e agenda de espaços físicos escolares',
      passos: ManutencaoEspacosTela.passos,
      acoes: [
        AlvoAjuda(
          id: 'acao',
          child: FilledButton.icon(
            onPressed: () => _aba == 0 ? _novoChamado(context, hoje) : _agendarEspaco(context, hoje),
            icon: Icon(_aba == 0 ? Icons.build_outlined : Icons.event_available_outlined, size: 18),
            label: Text(_aba == 0 ? 'Novo chamado' : 'Agendar espaço'),
          ),
        ),
      ],
      filhos: [
        Grade(
          filhos: [
            CartaoIndicador(rotulo: 'Chamados abertos', valor: '${dados.chamados.where((c) => c.status != 'Concluído').length}', detalhe: 'predial, TI e telefonia', icone: Icons.build_circle_outlined, cor: Cores.alerta),
            CartaoIndicador(rotulo: 'Ordens urgentes', valor: '${dados.chamados.where((c) => c.urgente && c.status != 'Concluído').length}', detalhe: 'atenção imediata', icone: Icons.priority_high_rounded, cor: Cores.perigo),
            CartaoIndicador(rotulo: 'Espaços agendados', valor: '${dados.agendamentos.length}', detalhe: 'sem conflito de horário', icone: Icons.stadium_outlined, cor: Cores.primaria),
          ],
        ),
        AlvoAjuda(
          id: 'modo',
          child: SeletorCapsulaFluida<int>(
            valorSelecionado: _aba,
            itens: [
              ItemCapsula(valor: 0, rotulo: 'Manutenção, TI & Telefonia', icone: Icons.engineering_outlined, badge: '${dados.chamados.length}'),
              ItemCapsula(valor: 1, rotulo: 'Agendamento de Espaços', icone: Icons.calendar_today_outlined, badge: '${dados.agendamentos.length}'),
            ],
            aoMudar: (v) => setState(() => _aba = v),
          ),
        ),
        BarraFiltros(
          dica: 'Buscar chamado, escola ou espaço físico',
          aoBuscar: (v) => setState(() => _busca = v),
          aoExportarExcel: () => _exportar(context, chamados),
          aoExportarPdf: () => _exportar(context, chamados),
        ),
        if (_aba == 0)
          SplitDetalhe(
            flexLista: 5,
            flexDetalhe: 5,
            lista: ListaCartoes<ChamadoUnidade>(
              itens: chamados,
              vazio: const EstadoVazio(titulo: 'Sem chamados', texto: 'Nenhuma solicitação encontrada.'),
              cartao: (c) => CartaoItem(
                inicio: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(color: c.categoria.cor.withValues(alpha: .14), borderRadius: BorderRadius.circular(Raio.m)),
                  child: Icon(c.categoria.icone, color: c.categoria.cor),
                ),
                titulo: c.titulo,
                subtitulo: '${c.protocolo} · ${c.escolaNome} · ${Formato.diaMes(c.abertoEm)}',
                alerta: c.urgente && c.status != 'Concluído' ? (texto: 'Urgente', cor: Cores.perigo) : null,
                explicacaoAlerta: 'Ocorrência com impacto direto em aula ou segurança escolar.',
                etiquetas: [
                  Etiqueta(c.categoria.rotulo, cor: c.categoria.cor),
                  Etiqueta(c.status, cor: c.status == 'Concluído' ? Cores.sucesso : Cores.info),
                ],
                onTap: () => setState(() => _chamadoSelId = c.id),
              ),
            ),
            detalhe: ativo == null ? const SizedBox.shrink() : _PainelMapaChamado(chamado: ativo, aoConcluir: () => ref.read(manutencaoProvider.notifier).concluirChamado(ativo.id)),
          )
        else
          ListaCartoes<AgendamentoEspaco>(
            itens: agendamentos,
            vazio: const EstadoVazio(titulo: 'Agenda livre', texto: 'Nenhuma reserva cadastrada neste filtro.'),
            cartao: (a) => CartaoItem(
              inicio: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(color: Cores.primariaSuave, borderRadius: BorderRadius.circular(Raio.m)),
                child: const Icon(Icons.event_available_rounded, color: Cores.primaria),
              ),
              titulo: '${a.espaco} · ${a.escolaNome}',
              subtitulo: '${a.finalidade} · Solicitante: ${a.solicitante}',
              etiquetas: [
                Etiqueta('${Formato.data(a.data)} · ${a.horaInicio}h–${a.horaFim}h', cor: Cores.primaria),
                const Etiqueta('Confirmado sem conflito', cor: Cores.sucesso),
              ],
            ),
          ),
      ],
    );
  }

  Future<void> _novoChamado(BuildContext context, DateTime hoje) async {
    final titCtrl = TextEditingController();
    var cat = CategoriaChamado.predial;
    await mostrarCadastroEmPassos(
      context,
      titulo: 'Abrir chamado de unidade',
      preenchimentoRapido: () => titCtrl.text = 'Revisão elétrica das luminárias da sala 03',
      passos: [
        PassoCadastro(
          titulo: 'Categoria e descrição',
          construir: (ctx) => StatefulBuilder(
            builder: (ctx, setM) => Column(
              children: [
                DropdownButtonFormField<CategoriaChamado>(
                  initialValue: cat,
                  decoration: const InputDecoration(labelText: 'Área de atendimento'),
                  items: [for (final c in CategoriaChamado.values) DropdownMenuItem(value: c, child: Text(c.rotulo))],
                  onChanged: (v) => setM(() => cat = v ?? cat),
                ),
                const SizedBox(height: Espaco.m),
                TextField(controller: titCtrl, decoration: const InputDecoration(labelText: 'O que precisa de manutenção')),
              ],
            ),
          ),
        ),
      ],
      aoConcluir: () async {
        ref.read(manutencaoProvider.notifier).abrirChamado(
              ChamadoUnidade(
                id: 'ch-${DateTime.now().millisecondsSinceEpoch}',
                protocolo: 'OS-${hoje.year}-${200 + ref.read(manutencaoProvider).chamados.length}',
                titulo: titCtrl.text.trim().isEmpty ? 'Vistoria predial solicitada' : titCtrl.text.trim(),
                categoria: cat,
                escolaNome: 'EMEB Dr. Antônio Pinto',
                urgente: true,
                status: 'Aberto',
                coordenada: const LatLng(-21.2541, -50.4718),
                abertoEm: hoje,
                descricao: 'Chamado aberto com geolocalização da escola para equipe técnica.',
              ),
            );
      },
    );
    titCtrl.dispose();
  }

  void _agendarEspaco(BuildContext context, DateTime hoje) {
    var espaco = 'Quadra Poliesportiva Coberta';
    const escola = 'EMEB Adelmo Almeida';
    var horaIni = 9;
    var conflito = false;
    final finCtrl = TextEditingController(text: 'Ensaio formatura 5º ano');

    mostrarModal<void>(
      context,
      titulo: 'Agendar Espaço Físico Escolar',
      subtitulo: 'Verificação automática de choque de horários',
      conteudo: (ctx) => StatefulBuilder(
        builder: (ctx, setM) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              initialValue: espaco,
              decoration: const InputDecoration(labelText: 'Espaço'),
              items: const [
                DropdownMenuItem(value: 'Quadra Poliesportiva Coberta', child: Text('Quadra Poliesportiva Coberta')),
                DropdownMenuItem(value: 'Auditório Paulo Freire', child: Text('Auditório Paulo Freire')),
                DropdownMenuItem(value: 'Laboratório de Informática', child: Text('Laboratório de Informática')),
              ],
              onChanged: (v) => setM(() {
                espaco = v ?? espaco;
                conflito = false;
              }),
            ),
            const SizedBox(height: Espaco.p),
            DropdownButtonFormField<int>(
              initialValue: horaIni,
              decoration: const InputDecoration(labelText: 'Horário (2 horas)'),
              items: const [
                DropdownMenuItem(value: 9, child: Text('09:00 às 11:00')),
                DropdownMenuItem(value: 14, child: Text('14:00 às 16:00')),
                DropdownMenuItem(value: 16, child: Text('16:00 às 18:00')),
              ],
              onChanged: (v) => setM(() {
                horaIni = v ?? horaIni;
                conflito = false;
              }),
            ),
            const SizedBox(height: Espaco.p),
            TextField(controller: finCtrl, decoration: const InputDecoration(labelText: 'Finalidade do uso')),
            if (conflito) ...[
              const SizedBox(height: Espaco.m),
              const DicaSistema(texto: 'Horário já ocupado neste espaço e unidade! Escolha outra faixa ou outro espaço.'),
            ],
          ],
        ),
      ),
      acoes: (ctx) => [
        TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancelar')),
        FilledButton(
          onPressed: () {
            final ok = ref.read(manutencaoProvider.notifier).adicionarAgendamento(
                  AgendamentoEspaco(
                    id: 'ag-${DateTime.now().millisecondsSinceEpoch}',
                    espaco: espaco,
                    escolaNome: escola,
                    solicitante: 'Ana Paula Ribeiro',
                    data: hoje,
                    horaInicio: horaIni,
                    horaFim: horaIni + 2,
                    finalidade: finCtrl.text.trim(),
                  ),
                );
            if (!ok) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Conflito de agenda detectado! Escolha outro horário livre.')),
              );
              return;
            }
            Navigator.of(ctx).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Espaço agendado com sucesso sem conflitos!')),
            );
          },
          child: const Text('Confirmar reserva'),
        ),
      ],
    ).whenComplete(finCtrl.dispose);
  }

  void _exportar(BuildContext context, List<ChamadoUnidade> lista) {
    mostrarPreviaExportacaoModal(
      context,
      titulo: 'Ordens de Serviço e Infraestrutura',
      subtitulo: '${lista.length} chamados',
      colunas: const ['Protocolo', 'Título', 'Área', 'Escola', 'Status'],
      linhas: [
        for (final c in lista) [c.protocolo, c.titulo, c.categoria.rotulo, c.escolaNome, c.status],
      ],
    );
  }
}

class _PainelMapaChamado extends StatelessWidget {
  const _PainelMapaChamado({required this.chamado, required this.aoConcluir});
  final ChamadoUnidade chamado;
  final VoidCallback aoConcluir;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Superficie(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${chamado.protocolo} · ${chamado.escolaNome}', style: t.titleMedium),
          const SizedBox(height: 4),
          Text(chamado.descricao, style: t.bodySmall),
          const SizedBox(height: Espaco.m),
          SizedBox(
            height: 220,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(Raio.m),
              child: FlutterMap(
                options: MapOptions(initialCenter: chamado.coordenada, initialZoom: 14.5),
                children: [
                  TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'br.sp.gov.guararapes.portal'),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: chamado.coordenada,
                        width: 36,
                        height: 36,
                        child: Container(
                          decoration: BoxDecoration(color: chamado.categoria.cor, shape: BoxShape.circle, boxShadow: Sombras.media),
                          child: Icon(chamado.categoria.icone, color: Colors.white, size: 18),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: Espaco.m),
          if (chamado.status != 'Concluído')
            FilledButton.icon(
              onPressed: aoConcluir,
              icon: const Icon(Icons.task_alt_rounded, size: 18),
              label: const Text('Marcar manutenção concluída'),
            )
          else
            const Etiqueta('Ordem de serviço concluída', cor: Cores.sucesso),
        ],
      ),
    );
  }
}
