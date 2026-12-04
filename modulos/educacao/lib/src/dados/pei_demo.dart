import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';

import '../dados/providers.dart';
import '../dominio/modelos.dart';
import '../dominio/pei.dart';

/// Monta o dossiê detalhado de PEI e currículo adaptado para cada aluno inclusivo.
Map<String, DossiePeiAluno> _construirPeisIniciais(List<Aluno> inclusao, DateTime hoje) {
  final mapa = <String, DossiePeiAluno>{};
  for (var i = 0; i < inclusao.length; i++) {
    final a = inclusao[i];
    final inc = a.inclusao!;
    final base = inc.evolucaoPei;
    final origemSaude = inc.ptiSaude ?? 'AEE · Sala de Recursos Multifuncional';
    final metas = inc.temPei
        ? [
            MetaPei(
              id: 'm-${a.id}-1',
              area: AreaPei.comunicacao,
              titulo: 'Prancha de comunicação alternativa (PECS) nos pedidos diários',
              origemPti: origemSaude,
              progresso: (base + 0.1).clamp(0.15, 1.0),
              prazo: hoje.add(const Duration(days: 45)),
            ),
            MetaPei(
              id: 'm-${a.id}-2',
              area: AreaPei.sensorial,
              titulo: 'Pausas sensoriais guiadas antes de atividades em grupo',
              origemPti: 'UBS Centro · Terapia Ocupacional',
              progresso: base.clamp(0.1, 1.0),
              prazo: hoje.add(const Duration(days: 30)),
            ),
            MetaPei(
              id: 'm-${a.id}-3',
              area: AreaPei.cognitivo,
              titulo: 'Sequenciamento lógico com cartões ilustrados e tempo estendido',
              origemPti: 'Sala Regular + AEE',
              progresso: (base - 0.08).clamp(0.1, 1.0),
              prazo: hoje.add(const Duration(days: 60)),
            ),
            MetaPei(
              id: 'm-${a.id}-4',
              area: AreaPei.autonomia,
              titulo: 'Organização independente dos materiais e rotina visual na carteira',
              origemPti: 'AEE · Profissional de apoio',
              progresso: (base + 0.14).clamp(0.2, 1.0),
              prazo: hoje.add(const Duration(days: 40)),
            ),
          ]
        : <MetaPei>[];

    mapa[a.id] = DossiePeiAluno(
      alunoId: a.id,
      alergiasAlimentares: i % 3 == 0 ? const ['Intolerância à lactose', 'Corantes artificiais'] : const [],
      laudoValidade: hoje.add(Duration(days: 180 - (i * 17) % 150)),
      metas: metas,
      adaptacoes: [
        const AdaptacaoCurricular(
          disciplina: 'Língua Portuguesa',
          recurso: 'Enunciados fracionados, apoio visual e fonte ampliada (OpenDyslexic)',
          estrategiaAvaliacao: 'Avaliação oral ou com suporte de pictogramas e +50% de tempo',
          responsavelAee: 'Profª Luciana Ferreira (AEE)',
        ),
        const AdaptacaoCurricular(
          disciplina: 'Matemática',
          recurso: 'Material Dourado, ábaco tátil e problemas em etapas curtas',
          estrategiaAvaliacao: 'Verificação prática em dupla assistida pelo profissional de apoio',
          responsavelAee: 'Profª Luciana Ferreira (AEE)',
        ),
      ],
      linhaTempo: [
        EventoClinicoPedagogico(
          data: hoje.subtract(const Duration(days: 42)),
          origem: 'Saúde (UBS / CAPS)',
          descricao: inc.ptiSaude != null ? 'Envio integrado do PTI (${inc.ptiSaude}) para a escola.' : 'Aguardando retorno da avaliação multiprofissional na UBS.',
          profissional: 'Dra. Beatriz Almeida',
        ),
        EventoClinicoPedagogico(
          data: hoje.subtract(const Duration(days: 15)),
          origem: 'Escola (AEE)',
          descricao: inc.temPei ? 'Revisão bimestral das metas do PEI e ajuste de currículo adaptado.' : 'Triagem inicial aberta: PEI pendente de elaboração.',
          profissional: 'Profª Luciana Ferreira',
        ),
      ],
    );
  }
  return mapa;
}

final peiProvider = NotifierProvider<PeiNotifier, Map<String, DossiePeiAluno>>(PeiNotifier.new);

class PeiNotifier extends Notifier<Map<String, DossiePeiAluno>> {
  @override
  Map<String, DossiePeiAluno> build() {
    final rede = ref.watch(redeProvider);
    final hoje = ref.watch(hojeProvider);
    return _construirPeisIniciais(rede.inclusao, hoje);
  }

  void avancarMeta(String alunoId, String metaId) {
    final dossie = state[alunoId];
    if (dossie == null) return;
    final novas = [
      for (final m in dossie.metas)
        if (m.id == metaId) m.copyWith(progresso: m.progresso + 0.25) else m,
    ];
    state = {...state, alunoId: dossie.copyWith(metas: novas)};
  }

  void adicionarMeta(String alunoId, MetaPei nova) {
    final dossie = state[alunoId];
    if (dossie == null) return;
    state = {
      ...state,
      alunoId: dossie.copyWith(
        metas: [nova, ...dossie.metas],
        linhaTempo: [
          EventoClinicoPedagogico(
            data: DateTime.now(),
            origem: 'Escola (PEI)',
            descricao: 'Nova meta cadastrada: ${nova.titulo}',
            profissional: 'Coordenação AEE',
          ),
          ...dossie.linhaTempo,
        ],
      ),
    };
  }

  void adicionarAdaptacao(String alunoId, AdaptacaoCurricular adaptacao) {
    final dossie = state[alunoId];
    if (dossie == null) return;
    state = {
      ...state,
      alunoId: dossie.copyWith(adaptacoes: [adaptacao, ...dossie.adaptacoes]),
    };
  }
}
