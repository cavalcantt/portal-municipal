import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/transporte_demo.dart';
import '../dominio/transporte.dart';
import '../widgets/mapa_componentes.dart';
import '../widgets/transporte_componentes.dart';

/// 025 · Transporte Escolar e Frotas com rotas e painel flutuante sobre o mapa + tela cheia.
class TransporteEscolarTela extends ConsumerStatefulWidget {
  const TransporteEscolarTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Transporte Escolar e Frotas',
      texto: 'Monitore as rotas rurais, urbanas e inclusivas de Guararapes com lista e controles em vidro flutuando diretamente sobre o mapa.',
    ),
    PassoAjuda(alvo: 'kpis', titulo: 'Indicadores da Frota', texto: 'Acompanhe rotas ativas, alunos embarcados, frota vistoriada e pontualidade.'),
    PassoAjuda(alvo: 'filtros', titulo: 'Buscar e Filtrar Linhas', texto: 'Pesquise por código ou motorista (Ctrl K), use filtros rápidos ou ordene por lotação.'),
    PassoAjuda(alvo: 'rotas', titulo: 'Rotas sobre o Mapa', texto: 'Selecione qualquer linha na lateral esquerda flutuante para focar no mapa e ver paradas.'),
    PassoAjuda(alvo: 'mapa_rota', titulo: 'Expandir Mapa e Chamada QR', texto: 'Expanda o mapa em tela cheia ou inicie a chamada dentro do ônibus por QR Code ou NFC.'),
  ];

  @override
  ConsumerState<TransporteEscolarTela> createState() => _TransporteEscolarTelaState();
}

class _TransporteEscolarTelaState extends ConsumerState<TransporteEscolarTela> {
  final ControladorMapaDuplo _mapa = ControladorMapaDuplo();
  RotaTransporte? _rotaSelecionada;
  int _rapidoAtual = 0;
  String _busca = '';
  String _ordenacao = 'Código / Linha';
  Map<String, Set<String>> _multi = {};
  bool _estiloLimpo = true;
  bool _mostrarItinerario = true;

  @override
  void dispose() {
    _mapa.dispose();
    super.dispose();
  }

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

    switch (_ordenacao) {
      case 'Nome da rota (A-Z)':
        rotasFiltradas.sort((a, b) => a.nome.compareTo(b.nome));
      case 'Maior lotação (%)':
        rotasFiltradas.sort((a, b) => b.taxaOcupacao.compareTo(a.taxaOcupacao));
      case 'Mais alunos':
        rotasFiltradas.sort((a, b) => b.totalAlunosEsperados.compareTo(a.totalAlunosEsperados));
      default:
        rotasFiltradas.sort((a, b) => a.codigo.compareTo(b.codigo));
    }

    final rotaAtiva = _rotaSelecionada != null && rotasFiltradas.any((r) => r.id == _rotaSelecionada!.id)
        ? _rotaSelecionada!
        : (rotasFiltradas.isNotEmpty ? rotasFiltradas.first : rotas.first);
    final totalAlunos = rotas.fold<int>(0, (acc, r) => acc + r.totalAlunosEsperados);
    final totalEmbarcados = rotas.fold<int>(0, (acc, r) => acc + r.alunosEmbarcados);

    return TelaPadrao(
      titulo: 'Transporte Escolar & Frotas',
      subtitulo: 'Rotas rurais e urbanas sobre o mapa imersivo, telemetria e chamada por QR Code / NFC',
      passos: TransporteEscolarTela.passos,
      acoes: [
        OutlinedButton.icon(
          onPressed: () => _exportar(context, rotasFiltradas, 'PDF'),
          icon: const Icon(Icons.print_outlined, size: 18),
          label: const Text('Escala Oficial'),
        ),
      ],
      filhos: [
        AlvoAjuda(
          id: 'kpis',
          child: Grade(
            filhos: [
              CartaoIndicador(rotulo: 'Rotas em operação', valor: '${rotas.length}', detalhe: '${rotas.length} linhas ativas hoje', icone: Icons.alt_route_rounded, cor: Cores.primaria),
              CartaoIndicador(rotulo: 'Alunos no transporte', valor: '$totalEmbarcados', detalhe: 'de $totalAlunos esperados', icone: Icons.groups_outlined, cor: Cores.info),
              CartaoIndicador(rotulo: 'Veículos ativos', valor: '${rotas.length}', detalhe: '100% da frota vistoriada', icone: Icons.directions_bus_filled_outlined, cor: Cores.sucesso),
              const CartaoIndicador(rotulo: 'Pontualidade média', valor: '98,2%', variacao: '↑ meta 95%', detalhe: 'dentro da tolerância', icone: Icons.access_time_rounded, cor: Cores.sucesso),
            ],
          ),
        ),
        AlvoAjuda(
          id: 'filtros',
          child: BarraFiltros(
            dica: 'Buscar rota, motorista ou prefixo...',
            aoBuscar: (v) => setState(() => _busca = v),
            rapidos: const [FiltroRapido('Todas as rotas'), FiltroRapido('Zona Rural'), FiltroRapido('Rotas Urbanas'), FiltroRapido('Inclusiva AEE')],
            rapidoAtual: _rapidoAtual,
            aoMudarRapido: (i) => setState(() => _rapidoAtual = i),
            grupos: const [
              GrupoFiltro('Status Operacional', ['Em trânsito', 'Embarcando', 'Na escola', 'Concluída']),
              GrupoFiltro('Tipo de Rota', ['Zona Rural', 'Rotas Urbanas', 'Inclusiva AEE']),
            ],
            selecionados: _multi,
            aoMudarSelecionados: (m) => setState(() => _multi = m),
            opcoesOrdenacao: const ['Código / Linha', 'Nome da rota (A-Z)', 'Maior lotação (%)', 'Mais alunos'],
            ordenacaoAtual: _ordenacao,
            aoMudarOrdenacao: (o) => setState(() => _ordenacao = o),
            aoExportarExcel: () => _exportar(context, rotasFiltradas, 'Excel'),
            aoExportarPdf: () => _exportar(context, rotasFiltradas, 'PDF'),
          ),
        ),
        MapaHudFlutuante(
          altura: 640,
          larguraPainelEsquerdo: 344,
          rotuloListaEsquerda: 'Linhas Ativas (${rotasFiltradas.length})',
          estiloLimpo: _estiloLimpo,
          aoAlternarEstilo: () => setState(() => _estiloLimpo = !_estiloLimpo),
          aoAlterarTelaCheia: _mapa.aoAlterarTelaCheia,
          aoZoomMais: _mapa.zoomMais,
          aoZoomMenos: _mapa.zoomMenos,
          aoCentralizar: () => _mapa.mover(rotaAtiva.veiculo.coordenadaAtual, 14.2),
          painelTopo: VidroFlutuante(
            padding: const EdgeInsets.symmetric(horizontal: Espaco.m, vertical: Espaco.p),
            raio: Raio.total,
            child: Wrap(
              spacing: Espaco.p,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Icon(rotaAtiva.veiculo.status.icone, size: 18, color: rotaAtiva.veiculo.status.cor),
                Text('${rotaAtiva.codigo} · ${rotaAtiva.veiculo.prefixo} (${rotaAtiva.veiculo.placa})', style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                Etiqueta(rotaAtiva.veiculo.status.rotulo, cor: rotaAtiva.veiculo.status.cor),
              ],
            ),
          ),
          painelEsquerdo: AlvoAjuda(
            id: 'rotas',
            child: rotasFiltradas.isEmpty
                ? const Center(child: Text('Nenhuma rota encontrada'))
                : ListView.separated(
                    itemCount: rotasFiltradas.length,
                    separatorBuilder: (_, _) => const SizedBox(height: Espaco.p),
                    itemBuilder: (_, i) {
                      final r = rotasFiltradas[i];
                      return CartaoRotaTransporte(
                        rota: r,
                        selecionada: rotaAtiva.id == r.id,
                        aoTocar: () {
                          setState(() => _rotaSelecionada = r);
                          _mapa.mover(r.veiculo.coordenadaAtual, 14.2);
                        },
                      );
                    },
                  ),
          ),
          painelInferior: AlvoAjuda(
            id: 'mapa_rota',
            child: VidroFlutuante(
              padding: const EdgeInsets.all(Espaco.m),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Medidor3D(
                        valor: rotaAtiva.taxaOcupacao,
                        rotulo: '',
                        cor: rotaAtiva.taxaOcupacao >= 0.9 ? Cores.alerta : Cores.sucesso,
                        tamanho: 50,
                      ),
                      const SizedBox(width: Espaco.m),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${rotaAtiva.codigo} · ${rotaAtiva.nome}', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                            Text('${rotaAtiva.veiculo.motorista} · ${rotaAtiva.alunosEmbarcados}/${rotaAtiva.veiculo.capacidade} assentos ocupados', style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                      FilledButton.icon(
                        onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Leitor de presença QR Code / NFC iniciado para ${rotaAtiva.codigo}.')),
                        ),
                        icon: const Icon(Icons.qr_code_scanner_rounded, size: 17),
                        label: const Text('Chamada no Ônibus (QR Code / NFC)'),
                      ),
                      const SizedBox(width: Espaco.p),
                      IconButton(
                        tooltip: _mostrarItinerario ? 'Recolher pontos de parada' : 'Ver pontos de parada',
                        onPressed: () => setState(() => _mostrarItinerario = !_mostrarItinerario),
                        icon: Icon(_mostrarItinerario ? Icons.keyboard_arrow_down_rounded : Icons.keyboard_arrow_up_rounded),
                      ),
                    ],
                  ),
                  if (_mostrarItinerario) ...[
                    const SizedBox(height: Espaco.p),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 145),
                      child: SingleChildScrollView(child: TimelineParadasTransporte(rota: rotaAtiva)),
                    ),
                  ],
                ],
              ),
            ),
          ),
          construirMapa: (_, expandido) => FlutterMap(
            mapController: _mapa.controllerPara(expandido),
            options: MapOptions(
              initialCenter: expandido
                  ? _mapa.centroAtual(rotaAtiva.veiculo.coordenadaAtual)
                  : rotaAtiva.veiculo.coordenadaAtual,
              initialZoom: expandido ? 14.5 : 14.0,
            ),
            children: [
              TileLayer(
                urlTemplate: _estiloLimpo
                    ? 'https://basemaps.cartocdn.com/light_all/{z}/{x}/{y}.png'
                    : 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'br.sp.gov.guararapes.portal',
                maxZoom: 19,
              ),
              PolylineLayer(
                polylines: [
                  Polyline(points: [for (final p in rotaAtiva.paradas) p.coordenada], strokeWidth: 4.5, color: Cores.primaria),
                ],
              ),
              MarkerLayer(
                markers: [
                  for (final p in rotaAtiva.paradas)
                    Marker(
                      point: p.coordenada,
                      width: 28,
                      height: 28,
                      child: Container(
                        decoration: const BoxDecoration(color: Cores.primaria, shape: BoxShape.circle),
                        child: Center(child: Text('${p.ordem}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11))),
                      ),
                    ),
                  Marker(
                    point: rotaAtiva.veiculo.coordenadaAtual,
                    width: 38,
                    height: 38,
                    child: Container(
                      decoration: BoxDecoration(
                        color: rotaAtiva.veiculo.status.cor,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: Sombras.media,
                      ),
                      child: const Icon(Icons.directions_bus_rounded, color: Colors.white, size: 20),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _exportar(BuildContext context, List<RotaTransporte> lista, String formato) {
    mostrarPreviaExportacaoModal(
      context,
      titulo: 'Escala e Itinerários do Transporte Escolar',
      subtitulo: '${lista.length} linhas · Formato: $formato',
      colunas: const ['Código', 'Linha', 'Motorista', 'Veículo', 'Lotação', 'Status'],
      linhas: [
        for (final r in lista) [r.codigo, r.nome, r.veiculo.motorista, '${r.veiculo.prefixo} (${r.veiculo.placa})', '${(r.taxaOcupacao * 100).toInt()}%', r.veiculo.status.rotulo],
      ],
    );
  }
}
