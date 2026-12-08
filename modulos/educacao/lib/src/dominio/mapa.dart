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

/// Coordenadas reais de Auriflama (SP) e suas unidades escolares.
abstract final class MapaAuriflama {
  /// Centro geográfico urbano de Auriflama (SP).
  static const centro = LatLng(-20.6858, -50.5550);

  static const coordenadasEscolas = <String, LatLng>{
    'e1': LatLng(-20.6854, -50.5546), // EMEF Prof.ª Clara Carvalho Ferreira (Centro)
    'e2': LatLng(-20.6822, -50.5488), // EMEF Dona Conceição de Oliveira Moreira (Bairro Bom Jesus)
    'e3': LatLng(-20.6894, -50.5608), // EMEIF Prof.ª Marli Nilcea Molina Benetoli (Jardim Paulista)
    'e4': LatLng(-20.6915, -50.5515), // EMEB Prof. Miguel da Silva Campos (Res. João José de Paula)
    'e5': LatLng(-20.6840, -50.5572), // EMEI Prof.ª Maria Olívia Faga Truffa (Centro)
    'e6': LatLng(-20.6808, -50.5518), // EMEI Monteiro Lobato (Bairro Bom Jesus)
    'e7': LatLng(-20.6876, -50.5624), // Creche Municipal São Francisco (Jardim Paulista)
    'e8': LatLng(-20.6928, -50.5492), // Creche Municipal Dona Maria José (Res. João José de Paula)
    'e9': LatLng(-20.6868, -50.5535), // Creche Municipal Centro (Centro)
    'e10': LatLng(-20.6835, -50.5468), // Creche Municipal Bom Jesus (Bairro Bom Jesus)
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
