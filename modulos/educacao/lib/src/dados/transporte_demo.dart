import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../dominio/modelos.dart';
import '../dominio/transporte.dart';

/// Rotas de demonstração do transporte escolar de Auriflama (SP).
final rotasTransporteProvider = Provider<List<RotaTransporte>>((ref) {
  return const [
    RotaTransporte(
      id: 'r1',
      codigo: 'ROT-01',
      nome: 'Linha Rural Córrego Grande & Chácaras',
      turno: Turno.manha,
      zonaRural: true,
      escolaDestino: 'EMEF Prof.ª Clara Carvalho Ferreira',
      veiculo: VeiculoTransporte(
        id: 'v1',
        prefixo: 'Ônibus 04',
        placa: 'AUR-4B21',
        tipo: TipoVeiculoTransporte.onibus,
        motorista: 'Carlos Eduardo Ramos',
        monitor: 'Sueli Ferreira',
        capacidade: 44,
        status: StatusVeiculo.emTransito,
        coordenadaAtual: LatLng(-20.6920, -50.5480),
      ),
      paradas: [
        PontoParada(ordem: 1, nome: 'Estrada do Córrego Grande (Km 4)', horario: '06:15', endereco: 'Vicinal Auriflama–Guzolândia', coordenada: LatLng(-20.7060, -50.5320), alunosNoPonto: 8),
        PontoParada(ordem: 2, nome: 'Entrada Sítio São José', horario: '06:28', endereco: 'Estrada Municipal AUR-020', coordenada: LatLng(-20.6990, -50.5410), alunosNoPonto: 12),
        PontoParada(ordem: 3, nome: 'Vila Rural Esperança', horario: '06:40', endereco: 'Rua Principal s/n', coordenada: LatLng(-20.6930, -50.5485), alunosNoPonto: 15),
        PontoParada(ordem: 4, nome: 'EMEF Prof.ª Clara Carvalho Ferreira', horario: '06:55', endereco: 'Rua Alfredo Dainezi, 450 - Centro', coordenada: LatLng(-20.6854, -50.5546), alunosNoPonto: 0),
      ],
      alunosEmbarcados: 29,
      totalAlunosEsperados: 35,
    ),
    RotaTransporte(
      id: 'r2',
      codigo: 'ROT-02',
      nome: 'Linha Bairro Bom Jesus & Jardim Paulista',
      turno: Turno.manha,
      zonaRural: false,
      escolaDestino: 'EMEIF Prof.ª Marli Nilcea Molina Benetoli',
      veiculo: VeiculoTransporte(
        id: 'v2',
        prefixo: 'Micro-ônibus 02',
        placa: 'AUR-9A10',
        tipo: TipoVeiculoTransporte.microOnibus,
        motorista: 'Sebastião Pires',
        monitor: 'Marcos Vinicius',
        capacidade: 28,
        status: StatusVeiculo.noPonto,
        coordenadaAtual: LatLng(-20.6894, -50.5608),
      ),
      paradas: [
        PontoParada(ordem: 1, nome: 'Praça da Matriz Bom Jesus', horario: '06:30', endereco: 'Rua André Giantomassi, 110', coordenada: LatLng(-20.6822, -50.5488), alunosNoPonto: 11),
        PontoParada(ordem: 2, nome: 'UBS Jardim Paulista', horario: '06:42', endereco: 'Av. João José de Paula, 820', coordenada: LatLng(-20.6870, -50.5570), alunosNoPonto: 13),
        PontoParada(ordem: 3, nome: 'EMEIF Prof.ª Marli Nilcea Molina Benetoli', horario: '06:55', endereco: 'Jardim Paulista', coordenada: LatLng(-20.6894, -50.5608), alunosNoPonto: 0),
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
      escolaDestino: 'Sala Multifuncional AEE / EMEI Maria Olívia',
      veiculo: VeiculoTransporte(
        id: 'v3',
        prefixo: 'Van Acessível 01',
        placa: 'AUR-7C44',
        tipo: TipoVeiculoTransporte.vanAcessivel,
        motorista: 'Reginaldo Castro',
        monitor: 'Patrícia Mendes (Apoio AEE)',
        capacidade: 14,
        status: StatusVeiculo.emTransito,
        coordenadaAtual: LatLng(-20.6845, -50.5565),
      ),
      paradas: [
        PontoParada(ordem: 1, nome: 'Domicílio 1 (R. Prudente de Moraes)', horario: '12:15', endereco: 'Rua Prudente de Moraes, 304 - Centro', coordenada: LatLng(-20.6860, -50.5540), alunosNoPonto: 1),
        PontoParada(ordem: 2, nome: 'Domicílio 2 (Bairro Bom Jesus)', horario: '12:30', endereco: 'R. das Acácias, 89', coordenada: LatLng(-20.6815, -50.5510), alunosNoPonto: 2),
        PontoParada(ordem: 3, nome: 'EMEI Prof.ª Maria Olívia Faga Truffa', horario: '12:50', endereco: 'Centro', coordenada: LatLng(-20.6840, -50.5572), alunosNoPonto: 0),
      ],
      alunosEmbarcados: 3,
      totalAlunosEsperados: 6,
    ),
    RotaTransporte(
      id: 'r4',
      codigo: 'ROT-04',
      nome: 'Linha Fazenda São Pedro & Águas Claras',
      turno: Turno.manha,
      zonaRural: true,
      escolaDestino: 'EMEB Prof. Miguel da Silva Campos',
      veiculo: VeiculoTransporte(
        id: 'v4',
        prefixo: 'Ônibus 07',
        placa: 'AUR-3D88',
        tipo: TipoVeiculoTransporte.onibus,
        motorista: 'Manoel Silveira',
        monitor: 'Cláudia Regina',
        capacidade: 44,
        status: StatusVeiculo.naEscola,
        coordenadaAtual: LatLng(-20.6915, -50.5515),
      ),
      paradas: [
        PontoParada(ordem: 1, nome: 'Sede da Fazenda São Pedro', horario: '06:00', endereco: 'Estrada Vicinal Auriflama–General Salgado', coordenada: LatLng(-20.7080, -50.5740), alunosNoPonto: 18),
        PontoParada(ordem: 2, nome: 'Entrada Bairro Águas Claras', horario: '06:25', endereco: 'Vicinal Municipal AUR-014', coordenada: LatLng(-20.6980, -50.5620), alunosNoPonto: 14),
        PontoParada(ordem: 3, nome: 'EMEB Prof. Miguel da Silva Campos', horario: '06:50', endereco: 'Residencial João José de Paula', coordenada: LatLng(-20.6915, -50.5515), alunosNoPonto: 0),
      ],
      alunosEmbarcados: 32,
      totalAlunosEsperados: 32,
    ),
  ];
});
