import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/transporte_demo.dart';
import '../dominio/transporte.dart';
import '../widgets/transporte_componentes.dart';

/// Tela de Gestão de Transporte Escolar e Frotas inspirada no design Delivery CRM.
class TransporteEscolarTela extends ConsumerStatefulWidget {
  const TransporteEscolarTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Transporte Escolar e Frotas',
      texto: 'Monitore as rotas de transporte escolar rurais e urbanas de Guararapes, '
          'acompanhando a lotação dos veículos, itinerários e presenças em tempo real.',
    ),
    PassoAjuda(
      alvo: 'kpis',
      titulo: 'Indicadores da Frota',
      texto: 'Acompanhe o total de rotas ativas, contingentamento de alunos atendidos, '
          'capacidade ocupada e índice de pontualidade.',
    ),
    PassoAjuda(
      alvo: 'filtros',
      titulo: 'Buscar e Filtrar Linhas',
      texto: 'Busque pelo prefixo, motorista ou escola atendida (Ctrl K), use os filtros rápidos '
          'de Zona Rural, Urbana e AEE, ou ordene por lotação e alunos.',
    ),
    PassoAjuda(
      alvo: 'rotas',
      titulo: 'Linhas e Veículos',
      texto: 'Selecione uma rota para carregar seu trajeto no mapa, equipe responsável '
          '(motorista e monitor) e paradas de embarque.',
    ),
    PassoAjuda(
      alvo: 'mapa_rota',
      titulo: 'Mapa e Linha do Tempo',
      texto: 'Visualize as paradas georreferenciadas, localização estimada do veículo '
          'e lista de alunos esperados por ponto.',
    ),
  ];

  @override
  ConsumerState<TransporteEscolarTela> createState() => _TransporteEscolarTelaState();
}

class _TransporteEscolarTelaState extends ConsumerState<TransporteEscolarTela> {
  final MapController _mapController = MapController();
  RotaTransporte? _rotaSelecionada;
  int _rapidoAtual = 0;
  String _busca = '';
  String _ordenacao = 'Código / Linha';
  Map<String, Set<String>> _multi = {};

  final rapidos = const [
    FiltroRapido('Todas as rotas'),
    FiltroRapido('Zona Rural'),
    FiltroRapido('Rotas Urbanas'),
    FiltroRapido('Inclusiva AEE'),
  ];

  @override
  Widget build(BuildContext context) {
    final rotas = ref.watch(rotasTransporteProvider);

    final statusFiltro = _multi['Status Operacional'] ?? const <String>{};
    final tipoFiltro = _multi['Tipo de Rota'] ?? const <String>{};

    final rotasFiltradas = rotas.where((r) {
      if (_rapidoAtual == 1 && !r.zonaRural) return false;
      if (_rapidoAtual == 2 && (r.zonaRural || r.id == 'r3')) return false;
      if (_rapidoAtual == 3 && r.id != 'r3') return false;

      if (statusFiltro.isNotEmpty && !statusFiltro.contains(r.veiculo.status.rotulo)) return false;
      if (tipoFiltro.isNotEmpty) {
        final tipo = r.id == 'r3' ? 'Inclusiva AEE' : (r.zonaRural ? 'Zona Rural' : 'Rotas Urbanas');
        if (!tipoFiltro.contains(tipo)) return false;
      }

      if (_busca.isNotEmpty) {
        final q = _busca.toLowerCase();
        return r.nome.toLowerCase().contains(q) ||
            r.codigo.toLowerCase().contains(q) ||
            r.veiculo.motorista.toLowerCase().contains(q) ||
            r.veiculo.prefixo.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    // Ordenação dinâmica
    switch (_ordenacao) {
      case 'Nome da rota (A-Z)':
        rotasFiltradas.sort((a, b) => a.nome.compareTo(b.nome));
      case 'Maior lotação (%)':
        rotasFiltradas.sort((a, b) => b.taxaOcupacao.compareTo(a.taxaOcupacao));
      case 'Mais alunos':
        rotasFiltradas.sort((a, b) => b.totalAlunosEsperados.compareTo(a.totalAlunosEsperados));
      case 'Código / Linha':
      default:
        rotasFiltradas.sort((a, b) => a.codigo.compareTo(b.codigo));
    }

    final rotaAtiva = _rotaSelecionada ?? (rotasFiltradas.isNotEmpty ? rotasFiltradas.first : rotas.first);
    final totalAlunos = rotas.fold<int>(0, (acc, r) => acc + r.totalAlunosEsperados);
    final totalEmbarcados = rotas.fold<int>(0, (acc, r) => acc + r.alunosEmbarcados);

    return TelaPadrao(
      titulo: 'Transporte Escolar & Frotas',
      subtitulo: 'Monitoramento de linhas rurais e urbanas, itinerários e presenças por QR Code',
      passos: TransporteEscolarTela.passos,
      acoes: [
        OutlinedButton.icon(
          onPressed: () => _exportarTransporte(context, rotasFiltradas, formato: 'PDF'),
          icon: const Icon(Icons.print_outlined, size: 18),
          label: const Text('Escala Oficial'),
        ),
      ],
      filhos: [
        // Indicadores Superiores (KPIs)
        AlvoAjuda(
          id: 'kpis',
          child: Grade(
            filhos: [
              CartaoIndicador(
                rotulo: 'Rotas em operação',
                valor: '${rotas.length}',
                detalhe: '4 linhas ativas hoje',
                icone: Icons.alt_route_rounded,
                cor: Cores.primaria,
              ),
              CartaoIndicador(
                rotulo: 'Alunos no transporte',
                valor: '$totalEmbarcados',
                detalhe: 'de $totalAlunos esperados',
                icone: Icons.groups_outlined,
                cor: Cores.info,
              ),
              CartaoIndicador(
                rotulo: 'Veículos ativos',
                valor: '${rotas.length}',
                detalhe: '100% da frota vistoriada',
                icone: Icons.directions_bus_filled_outlined,
                cor: Cores.sucesso,
              ),
              const CartaoIndicador(
                rotulo: 'Pontualidade média',
                valor: '98,2%',
                detalhe: 'dentro da janela de tolerância',
                icone: Icons.access_time_rounded,
                cor: Cores.sucesso,
              ),
            ],
          ),
        ),
        const SizedBox(height: Espaco.m),

        // Barra de Filtros Oficial da Plataforma (busca, chips rápidos, multifiltro e exportação)
        AlvoAjuda(
          id: 'filtros',
          child: BarraFiltros(
            dica: 'Buscar rota, motorista ou prefixo...',
            aoBuscar: (v) => setState(() => _busca = v),
            rapidos: rapidos,
            rapidoAtual: _rapidoAtual,
            aoMudarRapido: (i) => setState(() => _rapidoAtual = i),
            grupos: const [
              GrupoFiltro('Status Operacional', ['Em trânsito', 'Embarcando', 'Na escola', 'Concluída']),
              GrupoFiltro('Tipo de Rota', ['Zona Rural', 'Rotas Urbanas', 'Inclusiva AEE']),
            ],
            selecionados: _multi,
            aoMudarSelecionados: (m) => setState(() => _multi = m),
            opcoesOrdenacao: const [
              'Código / Linha',
              'Nome da rota (A-Z)',
              'Maior lotação (%)',
              'Mais alunos',
            ],
            ordenacaoAtual: _ordenacao,
            aoMudarOrdenacao: (o) => setState(() => _ordenacao = o),
            aoExportarExcel: () => _exportarTransporte(context, rotasFiltradas, formato: 'Excel'),
            aoExportarPdf: () => _exportarTransporte(context, rotasFiltradas, formato: 'PDF'),
          ),
        ),
        const SizedBox(height: Espaco.m),

        // Split View (Layout Delivery CRM: Lista de Rotas + Mapa & Timeline)
        LayoutBuilder(
          builder: (context, constraints) {
            final telaLarga = constraints.maxWidth >= 900;

            final listaRotasWidget = AlvoAjuda(
              id: 'rotas',
              child: rotasFiltradas.isEmpty
                  ? const EstadoVazio(
                      titulo: 'Nenhuma rota encontrada',
                      texto: 'Ajuste a busca ou os filtros para visualizar as linhas de transporte.',
                      icone: Icons.directions_bus_outlined,
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final r in rotasFiltradas) ...[
                          CartaoRotaTransporte(
                            rota: r,
                            selecionada: rotaAtiva.id == r.id,
                            aoTocar: () {
                              setState(() => _rotaSelecionada = r);
                              _mapController.move(r.veiculo.coordenadaAtual, 14.2);
                            },
                          ),
                          const SizedBox(height: Espaco.p),
                        ],
                      ],
                    ),
            );

            final painelDetalhesWidget = AlvoAjuda(
              id: 'mapa_rota',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Mapa Interativo do Trajeto
                  Container(
                    height: 280,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(Raio.m),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: rotaAtiva.veiculo.coordenadaAtual,
                        initialZoom: 14.0,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'br.sp.gov.guararapes.portal',
                          maxZoom: 19,
                        ),
                        // Traçado das Paradas
                        PolylineLayer(
                          polylines: [
                            Polyline(
                              points: rotaAtiva.paradas.map((p) => p.coordenada).toList(),
                              strokeWidth: 4.0,
                              color: Cores.primaria,
                            ),
                          ],
                        ),
                        // Marcadores das Paradas e Veículo
                        MarkerLayer(
                          markers: [
                            for (final p in rotaAtiva.paradas)
                              Marker(
                                point: p.coordenada,
                                width: 28,
                                height: 28,
                                child: Container(
                                  decoration: const BoxDecoration(color: Cores.primaria, shape: BoxShape.circle),
                                  child: Center(
                                    child: Text('${p.ordem}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11)),
                                  ),
                                ),
                              ),
                            // Posição Atual do Veículo
                            Marker(
                              point: rotaAtiva.veiculo.coordenadaAtual,
                              width: 36,
                              height: 36,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: rotaAtiva.veiculo.status.cor,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white, width: 2),
                                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 6)],
                                ),
                                child: const Icon(Icons.directions_bus_rounded, color: Colors.white, size: 20),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: Espaco.m),

                  // Ações Rápidas da Rota Selecionada
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Iniciando leitor de presença por QR/NFC da linha ${rotaAtiva.codigo}...')),
                            );
                          },
                          icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                          label: const Text('Chamada no Ônibus (QR Code / NFC)'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Espaco.m),

                  // Timeline com itinerário detalhado
                  TimelineParadasTransporte(rota: rotaAtiva),
                ],
              ),
            );

            if (telaLarga) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 4, child: listaRotasWidget),
                  const SizedBox(width: Espaco.g),
                  Expanded(flex: 6, child: painelDetalhesWidget),
                ],
              );
            }

            return Column(
              children: [
                listaRotasWidget,
                const SizedBox(height: Espaco.g),
                painelDetalhesWidget,
              ],
            );
          },
        ),
      ],
    );
  }

  void _exportarTransporte(BuildContext context, List<RotaTransporte> lista, {required String formato}) {
    final colunas = const ['Código', 'Linha', 'Motorista', 'Veículo', 'Tipo', 'Lotação', 'Alunos', 'Status'];
    final linhas = [
      for (final r in lista)
        [
          r.codigo,
          r.nome,
          r.veiculo.motorista,
          '${r.veiculo.prefixo} (${r.veiculo.placa})',
          r.zonaRural ? 'Zona Rural' : (r.id == 'r3' ? 'Inclusiva AEE' : 'Urbana'),
          '${(r.taxaOcupacao * 100).toInt()}%',
          '${r.alunosEmbarcados}/${r.totalAlunosEsperados}',
          r.veiculo.status.rotulo,
        ],
    ];

    mostrarPreviaExportacaoModal(
      context,
      titulo: 'Escala e Itinerários do Transporte Escolar',
      subtitulo: '${lista.length} linhas de transporte escolar · Formato: $formato',
      colunas: colunas,
      linhas: linhas,
    );
  }
}
