import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/unidades_demo.dart';
import '../dominio/unidades.dart';
import '../widgets/mapa_componentes.dart';

/// 030 · Manutenção predial, TI, telefonia e agenda de espaços com mapa HUD e tela cheia.
class ManutencaoEspacosTela extends ConsumerStatefulWidget {
  const ManutencaoEspacosTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Manutenção, TI, Telefonia e Espaços Físicos',
      texto: 'Registre chamados prediais e de TI sobre o mapa com expansão em tela cheia, e agende espaços físicos sem choque de horário.',
    ),
    PassoAjuda(alvo: 'modo', titulo: 'Chamados ou Espaços', texto: 'Alterne na cápsula fluida 3D entre ordens de serviço georreferenciadas e agenda de reservas.'),
    PassoAjuda(alvo: 'acao', titulo: 'Novo chamado ou reserva', texto: 'Abra uma solicitação ou reserve um espaço com bloqueio automático de conflitos.'),
  ];

  @override
  ConsumerState<ManutencaoEspacosTela> createState() => _ManutencaoEspacosTelaState();
}

class _ManutencaoEspacosTelaState extends ConsumerState<ManutencaoEspacosTela> {
  final ControladorMapaDuplo _mapa = ControladorMapaDuplo();
  int _aba = 0;
  String _busca = '';
  String? _chamadoSelId;
  bool _estiloLimpo = true;

  @override
  void dispose() {
    _mapa.dispose();
    super.dispose();
  }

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
      subtitulo: 'Chamados sobre o mapa com expansão em tela cheia e agenda escolar sem conflito',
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
          MapaHudFlutuante(
            altura: 560,
            larguraPainelEsquerdo: 332,
            rotuloListaEsquerda: 'Chamados (${chamados.length})',
            estiloLimpo: _estiloLimpo,
            aoAlternarEstilo: () => setState(() => _estiloLimpo = !_estiloLimpo),
            aoAlterarTelaCheia: _mapa.aoAlterarTelaCheia,
            aoZoomMais: _mapa.zoomMais,
            aoZoomMenos: _mapa.zoomMenos,
            aoCentralizar: ativo == null ? null : () => _mapa.mover(ativo.coordenada, 14.5),
            painelEsquerdo: chamados.isEmpty
                ? const Center(child: Text('Nenhum chamado'))
                : ListView.separated(
                    itemCount: chamados.length,
                    separatorBuilder: (_, _) => const SizedBox(height: Espaco.p),
                    itemBuilder: (_, i) => _cartaoChamadoHud(chamados[i], ativo?.id == chamados[i].id),
                  ),
            painelInferior: ativo == null
                ? null
                : VidroFlutuante(
                    padding: const EdgeInsets.all(Espaco.m),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(color: ativo.categoria.cor.withValues(alpha: .15), borderRadius: BorderRadius.circular(Raio.m)),
                          child: Icon(ativo.categoria.icone, color: ativo.categoria.cor, size: 20),
                        ),
                        const SizedBox(width: Espaco.m),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('${ativo.protocolo} · ${ativo.escolaNome}', style: const TextStyle(fontWeight: FontWeight.w700)),
                              Text('${ativo.titulo} — ${ativo.descricao}', style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                        const SizedBox(width: Espaco.m),
                        if (ativo.status != 'Concluído')
                          FilledButton.icon(
                            onPressed: () => ref.read(manutencaoProvider.notifier).concluirChamado(ativo.id),
                            icon: const Icon(Icons.task_alt_rounded, size: 17),
                            label: const Text('Concluir'),
                          )
                        else
                          const Etiqueta('Concluído', cor: Cores.sucesso),
                      ],
                    ),
                  ),
            construirMapa: (_, expandido) => FlutterMap(
              mapController: _mapa.controllerPara(expandido),
              options: MapOptions(
                initialCenter: expandido
                    ? _mapa.centroAtual(ativo?.coordenada ?? const LatLng(-21.258, -50.474))
                    : (ativo?.coordenada ?? const LatLng(-21.258, -50.474)),
                initialZoom: expandido ? 14.8 : 14.3,
              ),
              children: [
                TileLayer(
                  urlTemplate: _estiloLimpo
                      ? 'https://basemaps.cartocdn.com/light_all/{z}/{x}/{y}.png'
                      : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'br.sp.gov.guararapes.portal',
                  maxZoom: 19,
                ),
                MarkerLayer(
                  markers: [
                    for (final c in chamados)
                      Marker(
                        point: c.coordenada,
                        width: ativo?.id == c.id ? 44 : 34,
                        height: ativo?.id == c.id ? 44 : 34,
                        child: GestureDetector(
                          onTap: () {
                            setState(() => _chamadoSelId = c.id);
                            _mapa.mover(c.coordenada, 15.0);
                          },
                          child: Container(
                            decoration: BoxDecoration(
                              color: c.categoria.cor,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: ativo?.id == c.id ? 3 : 2),
                              boxShadow: Sombras.media,
                            ),
                            child: Icon(c.categoria.icone, color: Colors.white, size: ativo?.id == c.id ? 20 : 16),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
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

  Widget _cartaoChamadoHud(ChamadoUnidade c, bool sel) {
    return Toque(
      onTap: () {
        setState(() => _chamadoSelId = c.id);
        _mapa.mover(c.coordenada, 15.0);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(Espaco.m),
        decoration: BoxDecoration(
          color: sel ? Cores.primariaSuave : Cores.superficie,
          borderRadius: BorderRadius.circular(Raio.m),
          border: Border.all(color: sel ? Cores.primaria : Cores.borda, width: sel ? 1.5 : 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 6,
              runSpacing: 4,
              alignment: WrapAlignment.spaceBetween,
              children: [
                Etiqueta(c.categoria.rotulo, cor: c.categoria.cor),
                if (c.urgente && c.status != 'Concluído') const Etiqueta('Urgente', cor: Cores.perigo),
              ],
            ),
            const SizedBox(height: 6),
            Text(c.titulo, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
            Text('${c.protocolo} · ${c.escolaNome}', style: const TextStyle(fontSize: 11.5, color: Cores.textoSuave)),
          ],
        ),
      ),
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
              onChanged: (v) => setM(() => espaco = v ?? espaco),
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
              onChanged: (v) => setM(() => horaIni = v ?? horaIni),
            ),
            const SizedBox(height: Espaco.p),
            TextField(controller: finCtrl, decoration: const InputDecoration(labelText: 'Finalidade do uso')),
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
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Espaço agendado com sucesso!')));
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
