import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

/// Os cinco Campos de Experiência da BNCC na Educação Infantil.
enum CampoExperienciaBncc {
  euOutroNos('EO', 'O eu, o outro e o nós', Cores.inclusao, Icons.diversity_1_rounded),
  corpoGestos('CG', 'Corpo, gestos e movimentos', Cores.sucesso, Icons.accessibility_new_rounded),
  tracosSons('TS', 'Traços, sons, cores e formas', Cores.alerta, Icons.palette_outlined),
  escutaFala('EF', 'Escuta, fala, pensamento e imaginação', Cores.primaria, Icons.auto_stories_outlined),
  espacosTempos('ET', 'Espaços, tempos, quantidades e relações', Cores.info, Icons.explore_outlined);

  const CampoExperienciaBncc(this.sigla, this.titulo, this.cor, this.icone);
  final String sigla;
  final String titulo;
  final Color cor;
  final IconData icone;
}

/// Registro pedagógico ilustrado do Portfólio Infantil (Educação Infantil).
@immutable
class RegistroPortfolio {
  const RegistroPortfolio({
    required this.id,
    required this.codigo,
    required this.alunoId,
    required this.alunoNome,
    required this.escolaNome,
    required this.turmaNome,
    required this.campo,
    required this.titulo,
    required this.relato,
    required this.habilidadeBncc,
    required this.data,
    required this.professor,
    required this.medalha,
    this.compartilhadoFamilia = false,
  });

  final String id;
  final String codigo;
  final String alunoId;
  final String alunoNome;
  final String escolaNome;
  final String turmaNome;
  final CampoExperienciaBncc campo;
  final String titulo;
  final String relato;
  final String habilidadeBncc;
  final DateTime data;
  final String professor;
  final String medalha;
  final bool compartilhadoFamilia;

  RegistroPortfolio copyWith({bool? compartilhadoFamilia}) => RegistroPortfolio(
        id: id,
        codigo: codigo,
        alunoId: alunoId,
        alunoNome: alunoNome,
        escolaNome: escolaNome,
        turmaNome: turmaNome,
        campo: campo,
        titulo: titulo,
        relato: relato,
        habilidadeBncc: habilidadeBncc,
        data: data,
        professor: professor,
        medalha: medalha,
        compartilhadoFamilia: compartilhadoFamilia ?? this.compartilhadoFamilia,
      );
}

/// Calcula a distribuição de registros pelos 5 campos da BNCC (0 a 1 por campo).
Map<CampoExperienciaBncc, int> coberturaPorCampoBncc(List<RegistroPortfolio> registros) {
  final mapa = {for (final c in CampoExperienciaBncc.values) c: 0};
  for (final r in registros) {
    mapa[r.campo] = (mapa[r.campo] ?? 0) + 1;
  }
  return mapa;
}
