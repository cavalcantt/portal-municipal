import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import 'modelos.dart';

/// Status operacional do veículo no momento.
enum StatusVeiculo {
  emTransito('Em trânsito', Color(0xFF2563EB), Color(0xFFEFF6FF), Icons.directions_bus_filled_rounded),
  noPonto('Embarcando', Color(0xFFD97706), Color(0xFFFEF3C7), Icons.front_loader),
  naEscola('Na escola', Color(0xFF16A34A), Color(0xFFDCFCE7), Icons.school_rounded),
  emGaragem('Em garagem', Color(0xFF4B5563), Color(0xFFF3F4F6), Icons.garage_rounded),
  manutencao('Manutenção', Color(0xFFDC2626), Color(0xFFFEE2E2), Icons.build_circle_rounded);

  const StatusVeiculo(this.rotulo, this.cor, this.corFundo, this.icone);
  final String rotulo;
  final Color cor;
  final Color corFundo;
  final IconData icone;
}

/// Tipo de veículo da frota escolar.
enum TipoVeiculoTransporte {
  onibus('Ônibus Escolar', 44),
  microOnibus('Micro-ônibus', 28),
  vanAcessivel('Van Acessível (AEE)', 14);

  const TipoVeiculoTransporte(this.rotulo, this.capacidadePadrao);
  final String rotulo;
  final int capacidadePadrao;
}

/// Veículo cadastrado na frota do município ou terceirizado.
class VeiculoTransporte {
  const VeiculoTransporte({
    required this.id,
    required this.prefixo,
    required this.placa,
    required this.tipo,
    required this.motorista,
    required this.monitor,
    required this.capacidade,
    required this.status,
    required this.coordenadaAtual,
  });

  final String id;
  final String prefixo; // Ex.: Ônibus 04
  final String placa;
  final TipoVeiculoTransporte tipo;
  final String motorista;
  final String monitor;
  final int capacidade;
  final StatusVeiculo status;
  final LatLng coordenadaAtual;
}

/// Parada / ponto de embarque da linha.
class PontoParada {
  const PontoParada({
    required this.ordem,
    required this.nome,
    required this.horario,
    required this.endereco,
    required this.coordenada,
    required this.alunosNoPonto,
  });

  final int ordem;
  final String nome;
  final String horario;
  final String endereco;
  final LatLng coordenada;
  final int alunosNoPonto;
}

/// Rota de transporte escolar cadastrada.
class RotaTransporte {
  const RotaTransporte({
    required this.id,
    required this.codigo,
    required this.nome,
    required this.turno,
    required this.zonaRural,
    required this.veiculo,
    required this.escolaDestino,
    required this.paradas,
    required this.alunosEmbarcados,
    required this.totalAlunosEsperados,
  });

  final String id;
  final String codigo; // Ex.: "ROT-01"
  final String nome;
  final Turno turno;
  final bool zonaRural;
  final VeiculoTransporte veiculo;
  final String escolaDestino;
  final List<PontoParada> paradas;
  final int alunosEmbarcados;
  final int totalAlunosEsperados;

  double get taxaOcupacao => (totalAlunosEsperados / veiculo.capacidade).clamp(0.0, 1.0);
}
