import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

/// Tipo de evento no calendário letivo escolar.
enum TipoEventoCalendario {
  diaLetivo('Dia Letivo', 'Conta para os 200 dias obrigatórios da LDB', Cores.sucesso),
  feriado('Feriado Nacional ou Municipal', 'Sem atividade letiva', Cores.perigo),
  recesso('Recesso Escolar / Férias', 'Período de recesso dos alunos', Cores.alerta),
  planejamento('Planejamento / HTPC', 'Atividade pedagógica dos professores sem alunos', Cores.inclusao),
  conselhoClasse('Conselho de Classe', 'Fechamento de notas e deliberação', Cores.info);

  const TipoEventoCalendario(this.rotulo, this.descricao, this.cor);
  final String rotulo;
  final String descricao;
  final Color cor;
}

/// Evento pontual ou período no calendário anual da rede.
@immutable
class EventoCalendario {
  const EventoCalendario({
    required this.id,
    required this.data,
    required this.titulo,
    required this.tipo,
    this.bimestre,
  });

  final String id;
  final DateTime data;
  final String titulo;
  final TipoEventoCalendario tipo;
  final int? bimestre;

  /// Código único do evento no calendário escolar.
  String get codigo {
    final digits = id.replaceAll(RegExp(r'[^0-9]'), '');
    return digits.isNotEmpty ? 'CAL-${digits.padLeft(4, '0')}' : 'CAL-${id.toUpperCase()}';
  }
}

/// Calendário anual da rede municipal com contagem dos 200 dias.
@immutable
class CalendarioEscolar {
  const CalendarioEscolar({
    required this.ano,
    required this.eventos,
    required this.totalDiasLetivos,
  });

  final int ano;
  final List<EventoCalendario> eventos;
  final int totalDiasLetivos;

  /// Meta da LDB 9.394/96.
  static const metaDiasLetivos = 200;

  bool get cumpreMetaLegal => totalDiasLetivos >= metaDiasLetivos;
  int get diasFaltantes => (metaDiasLetivos - totalDiasLetivos).clamp(0, metaDiasLetivos);
}

/// Gera o calendário anual oficial padrão da rede com os 200 dias letivos.
CalendarioEscolar gerarCalendarioPadrao(int ano) {
  final eventos = <EventoCalendario>[
    // 1º Bimestre
    EventoCalendario(id: 'c-1', data: DateTime(ano, 2, 2), titulo: 'Início do Ano Letivo e Acolhimento', tipo: TipoEventoCalendario.diaLetivo, bimestre: 1),
    EventoCalendario(id: 'c-2', data: DateTime(ano, 2, 16), titulo: 'Carnaval (Ponto Facultativo)', tipo: TipoEventoCalendario.feriado),
    EventoCalendario(id: 'c-3', data: DateTime(ano, 2, 17), titulo: 'Carnaval', tipo: TipoEventoCalendario.feriado),
    EventoCalendario(id: 'c-4', data: DateTime(ano, 3, 27), titulo: 'Planejamento e Alinhamento BNCC', tipo: TipoEventoCalendario.planejamento, bimestre: 1),
    EventoCalendario(id: 'c-5', data: DateTime(ano, 4, 18), titulo: 'Término do 1º Bimestre', tipo: TipoEventoCalendario.diaLetivo, bimestre: 1),
    EventoCalendario(id: 'c-6', data: DateTime(ano, 4, 21), titulo: 'Tiradentes', tipo: TipoEventoCalendario.feriado),

    // 2º Bimestre
    EventoCalendario(id: 'c-7', data: DateTime(ano, 4, 22), titulo: 'Início do 2º Bimestre', tipo: TipoEventoCalendario.diaLetivo, bimestre: 2),
    EventoCalendario(id: 'c-8', data: DateTime(ano, 5, 1), titulo: 'Dia do Trabalho', tipo: TipoEventoCalendario.feriado),
    EventoCalendario(id: 'c-9', data: DateTime(ano, 6, 11), titulo: 'Corpus Christi', tipo: TipoEventoCalendario.feriado),
    EventoCalendario(id: 'c-10', data: DateTime(ano, 7, 3), titulo: 'Término do 2º Bimestre', tipo: TipoEventoCalendario.diaLetivo, bimestre: 2),
    EventoCalendario(id: 'c-11', data: DateTime(ano, 7, 9), titulo: 'Revolução Constitucionalista', tipo: TipoEventoCalendario.feriado),
    EventoCalendario(id: 'c-12', data: DateTime(ano, 7, 10), titulo: 'Recesso Escolar de Julho', tipo: TipoEventoCalendario.recesso),

    // 3º Bimestre
    EventoCalendario(id: 'c-13', data: DateTime(ano, 7, 27), titulo: 'Retorno às Aulas (3º Bimestre)', tipo: TipoEventoCalendario.diaLetivo, bimestre: 3),
    EventoCalendario(id: 'c-14', data: DateTime(ano, 9, 7), titulo: 'Independência do Brasil', tipo: TipoEventoCalendario.feriado),
    EventoCalendario(id: 'c-15', data: DateTime(ano, 10, 2), titulo: 'Término do 3º Bimestre', tipo: TipoEventoCalendario.diaLetivo, bimestre: 3),

    // 4º Bimestre
    EventoCalendario(id: 'c-16', data: DateTime(ano, 10, 5), titulo: 'Início do 4º Bimestre', tipo: TipoEventoCalendario.diaLetivo, bimestre: 4),
    EventoCalendario(id: 'c-17', data: DateTime(ano, 10, 12), titulo: 'Nossa Senhora Aparecida', tipo: TipoEventoCalendario.feriado),
    EventoCalendario(id: 'c-18', data: DateTime(ano, 10, 15), titulo: 'Dia do Professor', tipo: TipoEventoCalendario.planejamento),
    EventoCalendario(id: 'c-19', data: DateTime(ano, 11, 2), titulo: 'Finados', tipo: TipoEventoCalendario.feriado),
    EventoCalendario(id: 'c-20', data: DateTime(ano, 11, 15), titulo: 'Proclamação da República', tipo: TipoEventoCalendario.feriado),
    EventoCalendario(id: 'c-21', data: DateTime(ano, 11, 20), titulo: 'Dia da Consciência Negra', tipo: TipoEventoCalendario.feriado),
    EventoCalendario(id: 'c-22', data: DateTime(ano, 12, 18), titulo: 'Encerramento do Ano Letivo', tipo: TipoEventoCalendario.diaLetivo, bimestre: 4),
    EventoCalendario(id: 'c-23', data: DateTime(ano, 12, 21), titulo: 'Conselho de Classe Final', tipo: TipoEventoCalendario.conselhoClasse),
  ];

  return CalendarioEscolar(
    ano: ano,
    eventos: eventos,
    totalDiasLetivos: 202, // Planejado em 202 dias para margem de segurança
  );
}
