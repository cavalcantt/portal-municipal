import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../dominio/modelos.dart';
import '../dominio/transporte.dart';

/// Rotas de demonstração do transporte escolar de Guararapes (SP).
final rotasTransporteProvider = Provider<List<RotaTransporte>>((ref) {
  return const [
    RotaTransporte(
      id: 'r1',
      codigo: 'ROT-01',
      nome: 'Linha Rural Córrego Azul & Chácaras',
      turno: Turno.manha,
      zonaRural: true,
      escolaDestino: 'EMEB Dr. Antônio Pinto de Oliveira',
      veiculo: VeiculoTransporte(
        id: 'v1',
        prefixo: 'Ônibus 04',
        placa: 'GUR-4B21',
        tipo: TipoVeiculoTransporte.onibus,
        motorista: 'Carlos Eduardo Ramos',
        monitor: 'Sueli Ferreira',
        capacidade: 44,
        status: StatusVeiculo.emTransito,
        coordenadaAtual: LatLng(-21.2640, -50.6470),
      ),
      paradas: [
        PontoParada(ordem: 1, nome: 'Estrada do Córrego Azul (Km 4)', horario: '06:15', endereco: 'Vicinal Guararapes-Rubiácea', coordenada: LatLng(-21.2750, -50.6350), alunosNoPonto: 8),
        PontoParada(ordem: 2, nome: 'Entrada Sítio São José', horario: '06:28', endereco: 'Estrada Municipal GUR-020', coordenada: LatLng(-21.2710, -50.6410), alunosNoPonto: 12),
        PontoParada(ordem: 3, nome: 'Vila Rural Esperança', horario: '06:40', endereco: 'Rua Principal s/n', coordenada: LatLng(-21.2660, -50.6480), alunosNoPonto: 15),
        PontoParada(ordem: 4, nome: 'EMEB Dr. Antônio Pinto de Oliveira', horario: '06:55', endereco: 'Rua Prudente de Moraes, 450 - Centro', coordenada: LatLng(-21.2605, -50.6515), alunosNoPonto: 0),
      ],
      alunosEmbarcados: 29,
      totalAlunosEsperados: 35,
    ),
    RotaTransporte(
      id: 'r2',
      codigo: 'ROT-02',
      nome: 'Linha Bairro Copacabana & Vila Nova',
      turno: Turno.manha,
      zonaRural: false,
      escolaDestino: 'EMEB Adelmo Almeida',
      veiculo: VeiculoTransporte(
        id: 'v2',
        prefixo: 'Micro-ônibus 02',
        placa: 'GUR-9A10',
        tipo: TipoVeiculoTransporte.microOnibus,
        motorista: 'Sebastião Pires',
        monitor: 'Marcos Vinicius',
        capacidade: 28,
        status: StatusVeiculo.noPonto,
        coordenadaAtual: LatLng(-21.2680, -50.6580),
      ),
      paradas: [
        PontoParada(ordem: 1, nome: 'Praça do Copacabana', horario: '06:30', endereco: 'Av. das Palmeiras, 110', coordenada: LatLng(-21.2720, -50.6650), alunosNoPonto: 11),
        PontoParada(ordem: 2, nome: 'UBS Vila Nova', horario: '06:42', endereco: 'Rua São Paulo, 820', coordenada: LatLng(-21.2690, -50.6600), alunosNoPonto: 13),
        PontoParada(ordem: 3, nome: 'EMEB Adelmo Almeida', horario: '06:55', endereco: 'Vila Nova', coordenada: LatLng(-21.2680, -50.6580), alunosNoPonto: 0),
      ],
      alunosEmbarcados: 24,
      totalAlunosEsperados: 24,
    ),
    RotaTransporte(
      id: 'r3',
      codigo: 'ROT-03',
      nome: 'Linha Inclusiva AEE (Acessibilidade)',
      turno: Turno.tarde,
      zonaRural: false,
      escolaDestino: 'Centro de Atendimento AEE / EMEB Íris',
      veiculo: VeiculoTransporte(
        id: 'v3',
        prefixo: 'Van Acessível 01',
        placa: 'GUR-7C44',
        tipo: TipoVeiculoTransporte.vanAcessivel,
        motorista: 'Reginaldo Castro',
        monitor: 'Patrícia Mendes (Apoio AEE)',
        capacidade: 14,
        status: StatusVeiculo.emTransito,
        coordenadaAtual: LatLng(-21.2530, -50.6550),
      ),
      paradas: [
        PontoParada(ordem: 1, nome: 'Domicílio 1 (R. Tiradentes)', horario: '12:15', endereco: 'Rua Tiradentes, 304 - Centro', coordenada: LatLng(-21.2590, -50.6520), alunosNoPonto: 1),
        PontoParada(ordem: 2, nome: 'Domicílio 2 (Jd. Primavera)', horario: '12:30', endereco: 'R. das Acácias, 89', coordenada: LatLng(-21.2530, -50.6480), alunosNoPonto: 2),
        PontoParada(ordem: 3, nome: 'Sala Multifuncional EMEB Íris', horario: '12:50', endereco: 'Parque Industrial', coordenada: LatLng(-21.2480, -50.6620), alunosNoPonto: 0),
      ],
      alunosEmbarcados: 3,
      totalAlunosEsperados: 6,
    ),
    RotaTransporte(
      id: 'r4',
      codigo: 'ROT-04',
      nome: 'Linha Fazenda São Paulo & Assentamento',
      turno: Turno.manha,
      zonaRural: true,
      escolaDestino: 'EMEB Prof.ª Brígida Cagnin',
      veiculo: VeiculoTransporte(
        id: 'v4',
        prefixo: 'Ônibus 07',
        placa: 'GUR-3D88',
        tipo: TipoVeiculoTransporte.onibus,
        motorista: 'Manoel Silveira',
        monitor: 'Cláudia Regina',
        capacidade: 44,
        status: StatusVeiculo.naEscola,
        coordenadaAtual: LatLng(-21.2650, -50.6420),
      ),
      paradas: [
        PontoParada(ordem: 1, nome: 'Sede da Fazenda São Paulo', horario: '06:00', endereco: 'Estrada do Jacutinga', coordenada: LatLng(-21.2800, -50.6200), alunosNoPonto: 18),
        PontoParada(ordem: 2, nome: 'Entrada Bairro Aliança', horario: '06:25', endereco: 'Vicinal Municipal', coordenada: LatLng(-21.2720, -50.6350), alunosNoPonto: 14),
        PontoParada(ordem: 3, nome: 'EMEB Prof.ª Brígida Cagnin', horario: '06:50', endereco: 'Jardim São Paulo', coordenada: LatLng(-21.2650, -50.6420), alunosNoPonto: 0),
      ],
      alunosEmbarcados: 32,
      totalAlunosEsperados: 32,
    ),
  ];
});
