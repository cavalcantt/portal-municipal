import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

/// Áreas sensoriais, funcionais e pedagógicas ao redor do aluno no PEI.
enum AreaPei {
  comunicacao('Comunicação e Fala', Icons.record_voice_over_outlined, Cores.primaria),
  sensorial('Sensorial e Regulação', Icons.spa_outlined, Cores.inclusao),
  autonomia('Autonomia e Rotina', Icons.accessibility_new_rounded, Cores.sucesso),
  cognitivo('Cognitivo e Currículo', Icons.psychology_outlined, Cores.info),
  saudeAlergias('Saúde e Alergias', Icons.medical_services_outlined, Cores.alerta);

  const AreaPei(this.titulo, this.icone, this.cor);
  final String titulo;
  final IconData icone;
  final Color cor;
}

/// Meta individual do Plano Educacional Individualizado vinculada ao PTI da saúde.
@immutable
class MetaPei {
  const MetaPei({
    required this.id,
    required this.area,
    required this.titulo,
    required this.origemPti,
    required this.progresso,
    required this.prazo,
  });

  final String id;
  final AreaPei area;
  final String titulo;
  final String origemPti;
  final double progresso;
  final DateTime prazo;

  bool get concluida => progresso >= 1.0;

  MetaPei copyWith({double? progresso}) => MetaPei(
        id: id,
        area: area,
        titulo: titulo,
        origemPti: origemPti,
        progresso: (progresso ?? this.progresso).clamp(0.0, 1.0),
        prazo: prazo,
      );
}

/// Adaptação de currículo por componente e estratégia de avaliação.
@immutable
class AdaptacaoCurricular {
  const AdaptacaoCurricular({
    required this.disciplina,
    required this.recurso,
    required this.estrategiaAvaliacao,
    required this.responsavelAee,
  });

  final String disciplina;
  final String recurso;
  final String estrategiaAvaliacao;
  final String responsavelAee;
}

/// Registro da linha do tempo médico-pedagógica (UBS, CAPS, AEE e sala regular).
@immutable
class EventoClinicoPedagogico {
  const EventoClinicoPedagogico({
    required this.data,
    required this.origem,
    required this.descricao,
    required this.profissional,
  });

  final DateTime data;
  final String origem;
  final String descricao;
  final String profissional;
}

/// Dossiê completo de PEI e Currículo Adaptado por aluno.
@immutable
class DossiePeiAluno {
  const DossiePeiAluno({
    required this.alunoId,
    required this.metas,
    required this.adaptacoes,
    required this.linhaTempo,
    required this.alergiasAlimentares,
    required this.laudoValidade,
  });

  final String alunoId;
  final List<MetaPei> metas;
  final List<AdaptacaoCurricular> adaptacoes;
  final List<EventoClinicoPedagogico> linhaTempo;
  final List<String> alergiasAlimentares;
  final DateTime laudoValidade;

  double get progressoMedio =>
      metas.isEmpty ? 0.0 : metas.fold(0.0, (a, m) => a + m.progresso) / metas.length;

  DossiePeiAluno copyWith({
    List<MetaPei>? metas,
    List<AdaptacaoCurricular>? adaptacoes,
    List<EventoClinicoPedagogico>? linhaTempo,
  }) =>
      DossiePeiAluno(
        alunoId: alunoId,
        metas: metas ?? this.metas,
        adaptacoes: adaptacoes ?? this.adaptacoes,
        linhaTempo: linhaTempo ?? this.linhaTempo,
        alergiasAlimentares: alergiasAlimentares,
        laudoValidade: laudoValidade,
      );
}
