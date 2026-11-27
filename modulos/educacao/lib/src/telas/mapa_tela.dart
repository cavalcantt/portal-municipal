import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/mapa.dart';
import '../widgets/mapa_componentes.dart';

/// 010 · Mapa Territorial da Rede com camadas e painéis em vidro fosco flutuando sobre o mapa
/// e expansão em tela cheia.
class MapaRedeTela extends ConsumerStatefulWidget {
  const MapaRedeTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Mapa Territorial da Rede',
      texto: 'Visualize todas as escolas municipais de Guararapes georreferenciadas, analisando distribuição de vagas, alunos e risco de evasão.',
    ),
    PassoAjuda(
      alvo: 'camadas',
      titulo: 'Camadas Flutuantes sobre o Mapa',
      texto: 'Alterne em tempo real por cima do mapa entre unidades escolares, zonas de risco de evasão, fila da creche e cobertura de ônibus.',
    ),
    PassoAjuda(
      alvo: 'mapa',
      titulo: 'Expandir Mapa e Navegar',
      texto: 'Use o botão "Expandir mapa" para abrir em tela cheia, alterne entre Mapa Clean e Ruas OSM ou recolha a lista lateral.',
    ),
    PassoAjuda(
      alvo: 'inspecao',
      titulo: 'Ficha da Escola no Mapa',
      texto: 'Veja o resumo vivo de matriculados, frequência, busca ativa, creche e transporte e abra a lista de alunos.',
    ),
  ];

  @override
  ConsumerState<MapaRedeTela> createState() => _MapaRedeTelaState();
}

class _MapaRedeTelaState extends ConsumerState<MapaRedeTela> {
  final ControladorMapaDuplo _mapa = ControladorMapaDuplo();
  CamadaMapaRede _camadaAtiva = CamadaMapaRede.todas;
  PontoEscolaMapa? _escolaSelecionada;
  String _busca = '';
  bool _estiloLimpo = true;

  @override
  void dispose() {
    _mapa.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rede = ref.watch(redeProvider);
    final fila = ref.watch(filaVagasProvider);
    final pontos = MapaGuararapes.extrairPontos(rede, fila);

    final pontosFiltrados = pontos.where((p) {
      if (_busca.isEmpty) return true;
      final q = _busca.toLowerCase();
      return p.escola.nome.toLowerCase().contains(q) || p.escola.bairro.toLowerCase().contains(q);
    }).toList();

    final selecionada = _escolaSelecionada != null && pontosFiltrados.any((p) => p.escola.id == _escolaSelecionada!.escola.id)
        ? _escolaSelecionada
        : (pontosFiltrados.isNotEmpty ? pontosFiltrados.first : null);

    return TelaPadrao(
      titulo: 'Mapa Territorial da Rede',
      subtitulo: '${pontos.length} unidades georreferenciadas · controles flutuantes e expansão em tela cheia',
      passos: MapaRedeTela.passos,
      filhos: [
        AlvoAjuda(
          id: 'mapa',
          child: MapaHudFlutuante(
            altura: 620,
            tituloTelaCheia: 'Mapa Territorial · Guararapes/SP',
            rotuloListaEsquerda: 'Unidades (${pontosFiltrados.length})',
            estiloLimpo: _estiloLimpo,
            aoAlternarEstilo: () => setState(() => _estiloLimpo = !_estiloLimpo),
            aoAlterarTelaCheia: _mapa.aoAlterarTelaCheia,
            aoZoomMais: _mapa.zoomMais,
            aoZoomMenos: _mapa.zoomMenos,
            aoCentralizar: () => _mapa.mover(MapaGuararapes.centro, 14.3),
            painelTopo: AlvoAjuda(
              id: 'camadas',
              child: VidroFlutuante(
                padding: const EdgeInsets.all(6),
                raio: Raio.total,
                child: SeletorCapsulaFluida<CamadaMapaRede>(
                  altura: 40,
                  valorSelecionado: _camadaAtiva,
                  itens: [
                    for (final c in CamadaMapaRede.values)
                      ItemCapsula(valor: c, rotulo: c.rotulo, icone: c.icone),
                  ],
                  aoMudar: (camada) => setState(() => _camadaAtiva = camada),
                ),
              ),
            ),
            painelEsquerdo: ListaEscolasMapaHud(
              pontos: pontosFiltrados,
              selecionadaId: selecionada?.escola.id,
              camada: _camadaAtiva,
              aoBuscar: (v) => setState(() => _busca = v),
              aoSelecionar: (p) {
                setState(() => _escolaSelecionada = p);
                _mapa.mover(p.coordenada, 15.5);
              },
            ),
            painelInferior: selecionada == null
                ? null
                : AlvoAjuda(id: 'inspecao', child: HudInspecaoEscolaMapa(ponto: selecionada)),
            construirMapa: (ctx, expandido) => FlutterMap(
              mapController: _mapa.controllerPara(expandido),
              options: MapOptions(
                initialCenter: expandido
                    ? _mapa.centroAtual(selecionada?.coordenada ?? MapaGuararapes.centro)
                    : (selecionada?.coordenada ?? MapaGuararapes.centro),
                initialZoom: expandido ? 14.8 : 14.3,
                minZoom: 12.0,
                maxZoom: 18.0,
                interactionOptions: const InteractionOptions(flags: InteractiveFlag.all),
              ),
              children: [
                TileLayer(
                  urlTemplate: _estiloLimpo
                      ? 'https://basemaps.cartocdn.com/light_all/{z}/{x}/{y}.png'
                      : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'br.sp.gov.guararapes.portal',
                  maxZoom: 19,
                ),
                if (_camadaAtiva == CamadaMapaRede.evasao)
                  CircleLayer(
                    circles: [
                      for (final p in pontosFiltrados.where((e) => e.riscoEvasaoQtd > 0))
                        CircleMarker(
                          point: p.coordenada,
                          radius: 35.0 + (p.riscoEvasaoQtd * 8.0),
                          color: const Color(0xFFDC2626).withValues(alpha: 0.22),
                          borderColor: const Color(0xFFDC2626),
                          borderStrokeWidth: 1.5,
                        ),
                    ],
                  ),
                if (_camadaAtiva == CamadaMapaRede.vagas)
                  CircleLayer(
                    circles: [
                      for (final p in pontosFiltrados.where((e) => e.pedidosVagaQtd > 0))
                        CircleMarker(
                          point: p.coordenada,
                          radius: 30.0 + (p.pedidosVagaQtd * 4.0),
                          color: const Color(0xFFD97706).withValues(alpha: 0.22),
                          borderColor: const Color(0xFFD97706),
                          borderStrokeWidth: 1.5,
                        ),
                    ],
                  ),
                MarkerLayer(
                  markers: [
                    for (final p in pontosFiltrados)
                      Marker(
                        point: p.coordenada,
                        width: selecionada?.escola.id == p.escola.id ? 146 : 124,
                        height: selecionada?.escola.id == p.escola.id ? 52 : 46,
                        child: GestureDetector(
                          onTap: () {
                            setState(() => _escolaSelecionada = p);
                            _mapa.mover(p.coordenada, 15.5);
                          },
                          child: MarcadorEscolaMapa(
                            ponto: p,
                            ativa: selecionada?.escola.id == p.escola.id,
                            camada: _camadaAtiva,
                          ),
                        ),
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
