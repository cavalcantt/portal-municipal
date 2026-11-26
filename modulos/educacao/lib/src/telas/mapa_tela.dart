import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/mapa.dart';
import '../dominio/modelos.dart';
import '../widgets/mapa_componentes.dart';

/// Tela de Mapa Territorial da Rede Escolar Municipal de Guararapes (SP).
class MapaRedeTela extends ConsumerStatefulWidget {
  const MapaRedeTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Mapa Territorial da Rede',
      texto: 'Visualize todas as escolas municipais de Guararapes georreferenciadas, '
          'analisando a distribuição de vagas, alunos e risco de evasão por bairro.',
    ),
    PassoAjuda(
      alvo: 'camadas',
      titulo: 'Camadas Temáticas',
      texto: 'Alterne entre visão geral de unidades, pontos de alerta de evasão escolar, '
          'demanda reprimida da creche por bairro e cobertura do transporte escolar.',
    ),
    PassoAjuda(
      alvo: 'mapa',
      titulo: 'Navegação no Mapa',
      texto: 'Arraste para mover, use a rolagem do mouse ou os botões de zoom para aproximar. '
          'Clique em qualquer marcador para inspecionar os indicadores daquela escola.',
    ),
    PassoAjuda(
      alvo: 'inspecao',
      titulo: 'Ficha da Escola no Mapa',
      texto: 'Veja o total de alunos, taxa de presença, fila do bairro e acesse '
          'diretamente a lista de alunos daquela unidade.',
    ),
  ];

  @override
  ConsumerState<MapaRedeTela> createState() => _MapaRedeTelaState();
}

class _MapaRedeTelaState extends ConsumerState<MapaRedeTela> {
  final MapController _mapController = MapController();
  CamadaMapaRede _camadaAtiva = CamadaMapaRede.todas;
  PontoEscolaMapa? _escolaSelecionada;
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final rede = ref.watch(redeProvider);
    final fila = ref.watch(filaVagasProvider);
    final pontos = MapaGuararapes.extrairPontos(rede, fila);

    final pontosFiltrados = pontos.where((p) {
      if (_busca.isEmpty) return true;
      final q = _busca.toLowerCase();
      return p.escola.nome.toLowerCase().contains(q) || p.escola.bairro.toLowerCase().contains(q);
    }).toList();

    final selecionada = _escolaSelecionada ?? (pontosFiltrados.isNotEmpty ? pontosFiltrados.first : null);

    return TelaPadrao(
      titulo: 'Mapa Territorial da Rede',
      subtitulo: 'Georreferenciamento de unidades escolares, demanda por bairro e cobertura de transporte',
      passos: MapaRedeTela.passos,
      acoes: [
        OutlinedButton.icon(
          onPressed: () {
            _mapController.move(MapaGuararapes.centro, 14.5);
          },
          icon: const Icon(Icons.my_location_rounded, size: 18),
          label: const Text('Recentralizar'),
        ),
      ],
      filhos: [
        // Seletor de Camadas com Cápsula Fluida 3D
        AlvoAjuda(
          id: 'camadas',
          child: Row(
            children: [
              Expanded(
                child: SeletorCapsulaFluida<CamadaMapaRede>(
                  valorSelecionado: _camadaAtiva,
                  itens: CamadaMapaRede.values.map((c) {
                    return ItemCapsula(
                      valor: c,
                      rotulo: c.rotulo,
                      icone: c.icone,
                    );
                  }).toList(),
                  aoMudar: (camada) => setState(() => _camadaAtiva = camada),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Espaco.m),

        // Barra de Busca e Filtro de Bairros
        Row(
          children: [
            Expanded(
              child: TextFormField(
                initialValue: _busca,
                decoration: const InputDecoration(
                  isDense: true,
                  hintText: 'Buscar escola ou bairro no mapa...',
                  prefixIcon: Icon(Icons.search_rounded, size: 20),
                  border: OutlineInputBorder(),
                ),
                onChanged: (v) => setState(() => _busca = v),
              ),
            ),
          ],
        ),
        const SizedBox(height: Espaco.m),

        // Área do Mapa e Painel de Inspeção
        AlvoAjuda(
          id: 'mapa',
          child: Container(
            height: 480,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(Raio.m),
              border: Border.all(color: Cores.borda),
              boxShadow: const [
                BoxShadow(color: Color(0x0D0F172A), blurRadius: 10, offset: Offset(0, 4)),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                // Mapa OpenStreetMap via flutter_map
                FlutterMap(
                  mapController: _mapController,
                  options: const MapOptions(
                    initialCenter: MapaGuararapes.centro,
                    initialZoom: 14.3,
                    minZoom: 12.0,
                    maxZoom: 18.0,
                    interactionOptions: InteractionOptions(
                      flags: InteractiveFlag.all,
                    ),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'br.sp.gov.guararapes.portal',
                      maxZoom: 19,
                    ),
                    // Círculos de calor / zona de alerta
                    if (_camadaAtiva == CamadaMapaRede.evasao)
                      CircleLayer(
                        circles: pontosFiltrados.where((p) => p.riscoEvasaoQtd > 0).map((p) {
                          return CircleMarker(
                            point: p.coordenada,
                            radius: 35.0 + (p.riscoEvasaoQtd * 8.0),
                            color: const Color(0xFFDC2626).withValues(alpha: 0.22),
                            borderColor: const Color(0xFFDC2626),
                            borderStrokeWidth: 1.5,
                          );
                        }).toList(),
                      ),
                    if (_camadaAtiva == CamadaMapaRede.vagas)
                      CircleLayer(
                        circles: pontosFiltrados.where((p) => p.pedidosVagaQtd > 0).map((p) {
                          return CircleMarker(
                            point: p.coordenada,
                            radius: 30.0 + (p.pedidosVagaQtd * 4.0),
                            color: const Color(0xFFD97706).withValues(alpha: 0.22),
                            borderColor: const Color(0xFFD97706),
                            borderStrokeWidth: 1.5,
                          );
                        }).toList(),
                      ),
                    // Marcadores das Escolas
                    MarkerLayer(
                      markers: pontosFiltrados.map((p) {
                        final ativa = selecionada?.escola.id == p.escola.id;
                        return Marker(
                          point: p.coordenada,
                          width: ativa ? 140 : 120,
                          height: ativa ? 52 : 46,
                          child: GestureDetector(
                            onTap: () {
                              setState(() => _escolaSelecionada = p);
                              _mapController.move(p.coordenada, 15.5);
                            },
                            child: MarcadorEscolaMapa(
                              ponto: p,
                              ativa: ativa,
                              camada: _camadaAtiva,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),

                // Controles de Zoom Flutuantes no Mapa
                Positioned(
                  top: Espaco.m,
                  right: Espaco.m,
                  child: Column(
                    children: [
                      BotaoZoomMapa(
                        icone: Icons.add,
                        aoClicar: () {
                          final z = _mapController.camera.zoom;
                          _mapController.move(_mapController.camera.center, z + 1);
                        },
                      ),
                      const SizedBox(height: 4),
                      BotaoZoomMapa(
                        icone: Icons.remove,
                        aoClicar: () {
                          final z = _mapController.camera.zoom;
                          _mapController.move(_mapController.camera.center, z - 1);
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: Espaco.m),

        // Cartão de Inspeção Territorial da Escola Selecionada
        if (selecionada != null)
          AlvoAjuda(
            id: 'inspecao',
            child: Container(
              padding: const EdgeInsets.all(Espaco.m),
              decoration: BoxDecoration(
                color: Cores.superficie,
                borderRadius: BorderRadius.circular(Raio.m),
                border: Border.all(color: Cores.borda),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: Cores.primaria.withValues(alpha: 0.12),
                        child: Icon(
                          selecionada.escola.tipo == TipoEscola.creche ? Icons.child_friendly_rounded : Icons.school_rounded,
                          color: Cores.primaria,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: Espaco.m),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(selecionada.escola.nome, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                                const SizedBox(width: Espaco.p),
                                Etiqueta(selecionada.escola.tipo.sigla, cor: Cores.primaria),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text('Bairro ${selecionada.escola.bairro} · Direção: ${selecionada.escola.diretor}',
                                style: t.bodySmall?.copyWith(color: Cores.textoSuave)),
                          ],
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () => context.go('/educacao/alunos?escola=${selecionada.escola.id}'),
                        icon: const Icon(Icons.groups_outlined, size: 16),
                        label: const Text('Ver Alunos'),
                      ),
                    ],
                  ),
                  const Divider(height: Espaco.g),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      MetricaEscolaMapa(
                        rotulo: 'Matriculados',
                        valor: '${selecionada.totalAlunos}',
                        icone: Icons.people_outline,
                      ),
                      MetricaEscolaMapa(
                        rotulo: 'Presença Média',
                        valor: Formato.porcento(selecionada.frequencia),
                        icone: Icons.fact_check_outlined,
                        cor: selecionada.frequencia < 0.75 ? Cores.perigo : Cores.sucesso,
                      ),
                      MetricaEscolaMapa(
                        rotulo: 'Risco de Evasão',
                        valor: '${selecionada.riscoEvasaoQtd}',
                        icone: Icons.warning_amber_rounded,
                        cor: selecionada.riscoEvasaoQtd > 0 ? Cores.alerta : Cores.sucesso,
                      ),
                      MetricaEscolaMapa(
                        rotulo: 'Fila do Bairro',
                        valor: '${selecionada.pedidosVagaQtd}',
                        icone: Icons.child_care_outlined,
                        cor: selecionada.pedidosVagaQtd > 0 ? Cores.alerta : Cores.sucesso,
                      ),
                      MetricaEscolaMapa(
                        rotulo: 'No Transporte',
                        valor: '${selecionada.transporteQtd}',
                        icone: Icons.directions_bus_outlined,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
