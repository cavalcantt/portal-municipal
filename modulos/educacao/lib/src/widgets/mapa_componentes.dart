import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dominio/mapa.dart';
import '../dominio/modelos.dart';

/// Marcador estilizado da escola no mapa com ícone, nome e badge da camada ativa.
class MarcadorEscolaMapa extends StatelessWidget {
  const MarcadorEscolaMapa({
    super.key,
    required this.ponto,
    required this.ativa,
    required this.camada,
  });

  final PontoEscolaMapa ponto;
  final bool ativa;
  final CamadaMapaRede camada;

  @override
  Widget build(BuildContext context) {
    final cor = switch (camada) {
      CamadaMapaRede.evasao => ponto.riscoEvasaoQtd > 0 ? const Color(0xFFDC2626) : const Color(0xFF16A34A),
      CamadaMapaRede.vagas => ponto.pedidosVagaQtd > 0 ? const Color(0xFFD97706) : const Color(0xFF2563EB),
      _ => Cores.primaria,
    };

    final infoBadge = switch (camada) {
      CamadaMapaRede.evasao => '${ponto.riscoEvasaoQtd}',
      CamadaMapaRede.vagas => '${ponto.pedidosVagaQtd}',
      CamadaMapaRede.transporte => '${ponto.transporteQtd}',
      _ => '${ponto.totalAlunos}',
    };

    return AnimatedScale(
      scale: ativa ? 1.07 : 1.0,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      child: Material(
        color: Colors.transparent,
        elevation: 0,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
            color: ativa ? Color.lerp(Colors.white, cor, 0.08) : Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: ativa ? cor : Cores.borda, width: ativa ? 2 : 1.2),
            boxShadow: ativa ? Sombras.flutuante(cor) : Sombras.media,
          ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(color: cor.withValues(alpha: 0.15), shape: BoxShape.circle),
              child: Icon(
                ponto.escola.tipo == TipoEscola.creche ? Icons.child_friendly_rounded : Icons.school_rounded,
                size: 13,
                color: cor,
              ),
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                ponto.escola.nome.split(' ').first,
                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
              ),
            ),
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(color: cor, borderRadius: BorderRadius.circular(8)),
              child: Text(infoBadge, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 10)),
            ),
          ],
        ),
        ),
      ),
    );
  }
}

/// Painel lateral em vidro com busca e lista de unidades escolares flutuando sobre o mapa.
class ListaEscolasMapaHud extends StatelessWidget {
  const ListaEscolasMapaHud({
    super.key,
    required this.pontos,
    required this.selecionadaId,
    required this.camada,
    required this.aoBuscar,
    required this.aoSelecionar,
  });

  final List<PontoEscolaMapa> pontos;
  final String? selecionadaId;
  final CamadaMapaRede camada;
  final ValueChanged<String> aoBuscar;
  final ValueChanged<PontoEscolaMapa> aoSelecionar;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: Cores.fundo,
            hintText: 'Buscar escola ou bairro...',
            prefixIcon: const Icon(Icons.search_rounded, size: 18),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(Raio.m), borderSide: BorderSide.none),
          ),
          onChanged: aoBuscar,
        ),
        const SizedBox(height: Espaco.p),
        Expanded(
          child: pontos.isEmpty
              ? const Center(child: Text('Nenhuma escola encontrada'))
              : ListView.separated(
                  itemCount: pontos.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 6),
                  itemBuilder: (_, i) {
                    final p = pontos[i];
                    final ativa = p.escola.id == selecionadaId;
                    return Toque(
                      onTap: () => aoSelecionar(p),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.all(Espaco.m),
                        decoration: BoxDecoration(
                          color: ativa ? Cores.primariaSuave : Cores.superficie,
                          borderRadius: BorderRadius.circular(Raio.m),
                          border: Border.all(color: ativa ? Cores.primaria : Cores.borda, width: ativa ? 1.5 : 1),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(p.escola.nome, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                                  Text('${p.escola.bairro} · ${p.escola.tipo.sigla}', style: const TextStyle(fontSize: 11.5, color: Cores.textoSuave)),
                                ],
                              ),
                            ),
                            Etiqueta('${p.totalAlunos}', cor: Cores.primaria),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

/// Ficha territorial da unidade selecionada flutuando em vidro fosco sobre a base do mapa.
class HudInspecaoEscolaMapa extends StatelessWidget {
  const HudInspecaoEscolaMapa({super.key, required this.ponto});
  final PontoEscolaMapa ponto;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return VidroFlutuante(
      padding: const EdgeInsets.all(Espaco.m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: Cores.primariaSuave,
                child: Icon(
                  ponto.escola.tipo == TipoEscola.creche ? Icons.child_friendly_rounded : Icons.school_rounded,
                  color: Cores.primaria,
                  size: 20,
                ),
              ),
              const SizedBox(width: Espaco.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: Espaco.p,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(ponto.escola.nome, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                        Etiqueta(ponto.escola.tipo.sigla, cor: Cores.primaria),
                      ],
                    ),
                    Text('Bairro ${ponto.escola.bairro} · Direção: ${ponto.escola.diretor}', style: t.bodySmall),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: () => context.go('/educacao/alunos?escola=${ponto.escola.id}'),
                icon: const Icon(Icons.groups_outlined, size: 16),
                label: const Text('Ver Alunos'),
              ),
            ],
          ),
          const Divider(height: Espaco.g),
          Wrap(
            alignment: WrapAlignment.spaceAround,
            spacing: Espaco.m,
            runSpacing: Espaco.p,
            children: [
              MetricaEscolaMapa(rotulo: 'Matriculados', valor: '${ponto.totalAlunos}', icone: Icons.people_outline),
              MetricaEscolaMapa(
                rotulo: 'Presença Média',
                valor: Formato.porcento(ponto.frequencia),
                icone: Icons.fact_check_outlined,
                cor: ponto.frequencia < 0.75 ? Cores.perigo : Cores.sucesso,
              ),
              MetricaEscolaMapa(
                rotulo: 'Risco de Evasão',
                valor: '${ponto.riscoEvasaoQtd}',
                icone: Icons.warning_amber_rounded,
                cor: ponto.riscoEvasaoQtd > 0 ? Cores.alerta : Cores.sucesso,
              ),
              MetricaEscolaMapa(
                rotulo: 'Fila do Bairro',
                valor: '${ponto.pedidosVagaQtd}',
                icone: Icons.child_care_outlined,
                cor: ponto.pedidosVagaQtd > 0 ? Cores.alerta : Cores.sucesso,
              ),
              MetricaEscolaMapa(rotulo: 'No Transporte', valor: '${ponto.transporteQtd}', icone: Icons.directions_bus_outlined),
            ],
          ),
        ],
      ),
    );
  }
}

/// Métrica numérica da escola no painel de inspeção territorial.
class MetricaEscolaMapa extends StatelessWidget {
  const MetricaEscolaMapa({
    super.key,
    required this.rotulo,
    required this.valor,
    required this.icone,
    this.cor,
  });

  final String rotulo;
  final String valor;
  final IconData icone;
  final Color? cor;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 16, color: cor ?? Cores.textoSuave),
            const SizedBox(width: 4),
            Text(valor, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: cor ?? Cores.texto)),
          ],
        ),
        const SizedBox(height: 2),
        Text(rotulo, style: const TextStyle(fontSize: 11, color: Cores.textoSuave)),
      ],
    );
  }
}

/// Coordena um [MapController] para o mapa embutido e outro isolado para tela cheia,
/// evitando conflitos de ciclo de vida do flutter_map entre rotas.
class ControladorMapaDuplo {
  final MapController inline = MapController();
  MapController? _telaCheia;
  bool _expandido = false;

  MapController controllerPara(bool expandido) {
    if (!expandido) return inline;
    return _telaCheia ??= MapController();
  }

  LatLng centroAtual(LatLng padrao) {
    try {
      return inline.camera.center;
    } catch (_) {
      return padrao;
    }
  }

  double zoomAtual(double padrao) {
    try {
      return inline.camera.zoom;
    } catch (_) {
      return padrao;
    }
  }

  void aoAlterarTelaCheia(bool expandido) {
    _expandido = expandido;
    if (!expandido) {
      final fechado = _telaCheia;
      _telaCheia = null;
      if (fechado != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) => fechado.dispose());
      }
    }
  }

  void mover(LatLng destino, double zoom) {
    final ctrl = _expandido ? (_telaCheia ?? inline) : inline;
    try {
      ctrl.move(destino, zoom);
    } catch (_) {}
  }

  void zoomMais() {
    final ctrl = _expandido ? (_telaCheia ?? inline) : inline;
    try {
      ctrl.move(ctrl.camera.center, ctrl.camera.zoom + 1);
    } catch (_) {}
  }

  void zoomMenos() {
    final ctrl = _expandido ? (_telaCheia ?? inline) : inline;
    try {
      ctrl.move(ctrl.camera.center, ctrl.camera.zoom - 1);
    } catch (_) {}
  }

  void dispose() {
    inline.dispose();
    _telaCheia?.dispose();
    _telaCheia = null;
  }
}

/// Camada base sem necessidade de chave de API (OpenStreetMap natural ou suavizado Apple Maps).
Widget construirCamadaMapaBase({required bool estiloLimpo}) {
  final camada = TileLayer(
    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    userAgentPackageName: 'br.sp.gov.guararapes.portal',
    maxZoom: 19,
  );
  if (!estiloLimpo) return camada;
  return ColorFiltered(
    colorFilter: const ColorFilter.matrix(<double>[
      0.42, 0.45, 0.13, 0, 38,
      0.40, 0.48, 0.12, 0, 42,
      0.35, 0.42, 0.25, 0, 56,
      0,    0,    0,    1, 0,
    ]),
    child: camada,
  );
}
