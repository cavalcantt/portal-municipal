import 'package:flutter/foundation.dart';

/// Item de roteiro em visita de supervisão escolar.
@immutable
class ItemRoteiroSupervisao {
  const ItemRoteiroSupervisao({required this.descricao, required this.concluido});
  final String descricao;
  final bool concluido;

  ItemRoteiroSupervisao copyWith({bool? concluido}) =>
      ItemRoteiroSupervisao(descricao: descricao, concluido: concluido ?? this.concluido);
}

/// Visita de supervisão escolar e acompanhamento do planejamento pedagógico.
@immutable
class VisitaSupervisao {
  const VisitaSupervisao({
    required this.id,
    required this.protocolo,
    required this.escolaNome,
    required this.supervisor,
    required this.data,
    required this.objetivo,
    required this.itensChecklist,
    required this.pendencias,
    required this.termoEmitido,
  });

  final String id;
  final String protocolo;
  final String escolaNome;
  final String supervisor;
  final DateTime data;
  final String objetivo;
  final List<ItemRoteiroSupervisao> itensChecklist;
  final int pendencias;
  final bool termoEmitido;

  VisitaSupervisao copyWith({List<ItemRoteiroSupervisao>? itensChecklist, bool? termoEmitido}) => VisitaSupervisao(
        id: id,
        protocolo: protocolo,
        escolaNome: escolaNome,
        supervisor: supervisor,
        data: data,
        objetivo: objetivo,
        itensChecklist: itensChecklist ?? this.itensChecklist,
        pendencias: (itensChecklist ?? this.itensChecklist).where((i) => !i.concluido).length,
        termoEmitido: termoEmitido ?? this.termoEmitido,
      );
}

/// Desempenho por habilidade BNCC em simulado ou avaliação externa/interna.
@immutable
class HabilidadeSimulado {
  const HabilidadeSimulado({
    required this.codigo,
    required this.descricao,
    required this.acerto,
  });

  final String codigo;
  final String descricao;
  final double acerto; // 0 a 1
}

/// Simulado ou avaliação diagnóstica da rede com apuração via foto do gabarito.
@immutable
class SimuladoRede {
  const SimuladoRede({
    required this.id,
    required this.codigo,
    required this.titulo,
    required this.etapa,
    required this.data,
    required this.participantes,
    required this.mediaGeral,
    required this.habilidades,
    required this.gabaritosCorrigidosFoto,
  });

  final String id;
  final String codigo;
  final String titulo;
  final String etapa;
  final DateTime data;
  final int participantes;
  final double mediaGeral;
  final List<HabilidadeSimulado> habilidades;
  final int gabaritosCorrigidosFoto;

  SimuladoRede copyWith({int? gabaritosCorrigidosFoto, int? participantes}) => SimuladoRede(
        id: id,
        codigo: codigo,
        titulo: titulo,
        etapa: etapa,
        data: data,
        participantes: participantes ?? this.participantes,
        mediaGeral: mediaGeral,
        habilidades: habilidades,
        gabaritosCorrigidosFoto: gabaritosCorrigidosFoto ?? this.gabaritosCorrigidosFoto,
      );
}

/// Ata de reunião de conselho ou comitê escolar (CME, CAE, CACS-FUNDEB, Conselho de Escola).
@immutable
class AtaConselho {
  const AtaConselho({
    required this.id,
    required this.protocolo,
    required this.conselhoSigla,
    required this.conselhoNome,
    required this.titulo,
    required this.data,
    required this.pauta,
    required this.deliberacao,
    required this.assinadaDigitalmente,
    required this.assinante,
  });

  final String id;
  final String protocolo;
  final String conselhoSigla;
  final String conselhoNome;
  final String titulo;
  final DateTime data;
  final String pauta;
  final String deliberacao;
  final bool assinadaDigitalmente;
  final String assinante;

  AtaConselho copyWith({bool? assinadaDigitalmente, String? assinante}) => AtaConselho(
        id: id,
        protocolo: protocolo,
        conselhoSigla: conselhoSigla,
        conselhoNome: conselhoNome,
        titulo: titulo,
        data: data,
        pauta: pauta,
        deliberacao: deliberacao,
        assinadaDigitalmente: assinadaDigitalmente ?? this.assinadaDigitalmente,
        assinante: assinante ?? this.assinante,
      );
}
