import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'modelos.dart';
import 'rede.dart';

/// Ponto georreferenciado de uma unidade escolar ou bairro no município.
class PontoEscolaMapa {
  const PontoEscolaMapa({
    required this.escola,
    required this.coordenada,
    required this.totalAlunos,
    required this.frequencia,
    required this.riscoEvasaoQtd,
    required this.pedidosVagaQtd,
    required this.transporteQtd,
  });

  final Escola escola;
  final LatLng coordenada;
  final int totalAlunos;
  final double frequencia;
  final int riscoEvasaoQtd;
  final int pedidosVagaQtd;
  final int transporteQtd;

  Color get corStatus {
    if (riscoEvasaoQtd > 3 || frequencia < 0.75) return const Color(0xFFDC2626);
    if (frequencia < 0.85) return const Color(0xFFD97706);
    return const Color(0xFF16A34A);
  }
}

/// Camadas temáticas do mapa territorial da educação.
enum CamadaMapaRede {
  todas('Todas as Escolas', Icons.apartment_outlined),
  evasao('Risco de Evasão', Icons.crisis_alert_outlined),
  vagas('Fila da Creche', Icons.child_friendly_outlined),
  transporte('Transporte Escolar', Icons.directions_bus_outlined);

  const CamadaMapaRede(this.rotulo, this.icone);
  final String rotulo;
  final IconData icone;
}

/// Coordenadas reais de Guararapes (SP) e suas unidades escolares.
abstract final class MapaGuararapes {
  /// Centro geográfico urbano de Guararapes (SP).
  static const centro = LatLng(-21.2608, -50.6528);

  static const coordenadasEscolas = <String, LatLng>{
    'e1': LatLng(-21.2605, -50.6515), // EMEB Dr. Antônio Pinto de Oliveira (Centro)
    'e2': LatLng(-21.2540, -50.6480), // EMEB Prof.ª Ivete Abdo Theodoro (Jardim Primavera)
    'e3': LatLng(-21.2680, -50.6580), // EMEB Adelmo Almeida (Vila Nova)
    'e4': LatLng(-21.2650, -50.6420), // EMEB Prof.ª Brígida Cagnin Zancaner (Jardim São Paulo)
    'e5': LatLng(-21.2480, -50.6620), // EMEB Prof.ª Íris de Freitas Costa (Parque Industrial)
    'e6': LatLng(-21.2580, -50.6540), // EMEB Luzia Deangelo Sanches (Centro)
    'e7': LatLng(-21.2520, -50.6460), // Creche Elsa Fumie Umebayashi Nacagami (Jardim Primavera)
    'e8': LatLng(-21.2710, -50.6610), // Creche Eurides Amaral Marques (Vila Nova)
    'e9': LatLng(-21.2620, -50.6500), // Creche Dr. Joaquim Marques de Oliveira (Centro)
    'e10': LatLng(-21.2670, -50.6440), // Creche Prof.ª Judith Niemeyer (Jardim São Paulo)
  };

  /// Constrói a lista de pontos georreferenciados calculados a partir da rede.
  static List<PontoEscolaMapa> extrairPontos(RedeEducacao rede, List<PedidoVaga> fila) {
    return rede.escolas.map((e) {
      final alunosDaEscola = rede.alunosDa(e.id);
      final freq = rede.frequenciaDa(e.id);
      final riscoQtd = alunosDaEscola.where((a) => a.frequencia < 0.75 || (a.bolsaFamilia && a.frequencia < 0.85)).length;
      final pedidosQtd = fila.where((p) => p.bairro == e.bairro).length;
      final transporteQtd = alunosDaEscola.where((a) => a.transporte).length;
      final coord = coordenadasEscolas[e.id] ?? centro;

      return PontoEscolaMapa(
        escola: e,
        coordenada: coord,
        totalAlunos: alunosDaEscola.length,
        frequencia: freq,
        riscoEvasaoQtd: riscoQtd,
        pedidosVagaQtd: pedidosQtd,
        transporteQtd: transporteQtd,
      );
    }).toList();
  }
}
