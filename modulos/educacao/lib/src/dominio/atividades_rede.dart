import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

/// Área pedagógica e funcional da Biblioteca Única de Atividades (EducaIn / Portal / Professor).
enum AreaAtividade {
  comunicacao('Comunicação', Icons.record_voice_over_outlined, Cores.primaria),
  autonomia('Autonomia', Icons.accessibility_new_rounded, Cores.sucesso),
  coordenacao('Coordenação', Icons.gesture_rounded, Cores.info),
  regulacao('Regulação', Icons.spa_outlined, Cores.inclusao),
  leitura('Leitura', Icons.menu_book_outlined, Cores.alerta),
  matematica('Matemática', Icons.calculate_outlined, Cores.primaria);

  const AreaAtividade(this.rotulo, this.icone, this.cor);
  final String rotulo;
  final IconData icone;
  final Color cor;
}

/// Atividade única compartilhada entre Portal, App do Professor e EducaIn Família.
@immutable
class AtividadeBiblioteca {
  const AtividadeBiblioteca({
    required this.id,
    required this.titulo,
    required this.area,
    required this.faixaEtaria,
    required this.duracaoMinutos,
    required this.objetivo,
    required this.passos,
    required this.materiais,
    required this.versaoAdaptadaPei,
    required this.bncc,
    required this.metaPeiSugerida,
    this.aprovadaRede = true,
    this.enviadasTurma = 0,
    this.feitasEmCasa = 0,
  });

  final String id;
  final String titulo;
  final AreaAtividade area;
  final String faixaEtaria;
  final int duracaoMinutos;
  final String objetivo;
  final List<String> passos;
  final List<String> materiais;
  final String versaoAdaptadaPei;
  final List<String> bncc;
  final String metaPeiSugerida;
  final bool aprovadaRede;
  final int enviadasTurma;
  final int feitasEmCasa;

  AtividadeBiblioteca copyWith({
    bool? aprovadaRede,
    int? enviadasTurma,
    int? feitasEmCasa,
  }) =>
      AtividadeBiblioteca(
        id: id,
        titulo: titulo,
        area: area,
        faixaEtaria: faixaEtaria,
        duracaoMinutos: duracaoMinutos,
        objetivo: objetivo,
        passos: passos,
        materiais: materiais,
        versaoAdaptadaPei: versaoAdaptadaPei,
        bncc: bncc,
        metaPeiSugerida: metaPeiSugerida,
        aprovadaRede: aprovadaRede ?? this.aprovadaRede,
        enviadasTurma: enviadasTurma ?? this.enviadasTurma,
        feitasEmCasa: feitasEmCasa ?? this.feitasEmCasa,
      );
}
