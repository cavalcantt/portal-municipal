import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../dominio/empresas.dart';

/// Demonstração: os nomes das 6 cidades e a lista dos 23 CNPJs ainda vêm da
/// Cardassi. Até lá, as filiais têm número e as empresas são exemplos.
const _pontos = ['Araçatuba (central)', 'Filial 1', 'Filial 2', 'Filial 3', 'Filial 4', 'Filial 5', 'Filial 6'];

const _empresas = [
  EmpresaGrupo(codigo: 'E01', nome: 'Funerária Cardassi', cnpj: '00.000.001/0001-01', ramo: RamoEmpresa.funeraria, pontoApoio: 'Araçatuba (central)'),
  EmpresaGrupo(codigo: 'E02', nome: 'Crematório Cardassi', cnpj: '00.000.002/0001-02', ramo: RamoEmpresa.crematorio, pontoApoio: 'Araçatuba (central)'),
  EmpresaGrupo(codigo: 'E03', nome: 'Clínica de Especialidades', cnpj: '00.000.003/0001-03', ramo: RamoEmpresa.clinica, pontoApoio: 'Araçatuba (central)'),
  EmpresaGrupo(codigo: 'E04', nome: 'Clínica Odontológica', cnpj: '00.000.004/0001-04', ramo: RamoEmpresa.odontologia, pontoApoio: 'Araçatuba (central)'),
  EmpresaGrupo(codigo: 'E05', nome: 'Cardassi Planos', cnpj: '00.000.005/0001-05', ramo: RamoEmpresa.planos, pontoApoio: 'Araçatuba (central)'),
  EmpresaGrupo(codigo: 'E06', nome: 'Funerária Filial 1', cnpj: '00.000.006/0001-06', ramo: RamoEmpresa.funeraria, pontoApoio: 'Filial 1'),
  EmpresaGrupo(codigo: 'E07', nome: 'Funerária Filial 2', cnpj: '00.000.007/0001-07', ramo: RamoEmpresa.funeraria, pontoApoio: 'Filial 2'),
  EmpresaGrupo(codigo: 'E08', nome: 'Clínica Filial 2', cnpj: '00.000.008/0001-08', ramo: RamoEmpresa.clinica, pontoApoio: 'Filial 2'),
  EmpresaGrupo(codigo: 'E09', nome: 'Funerária Filial 3', cnpj: '00.000.009/0001-09', ramo: RamoEmpresa.funeraria, pontoApoio: 'Filial 3'),
  EmpresaGrupo(codigo: 'E10', nome: 'Funerária Filial 4', cnpj: '00.000.010/0001-10', ramo: RamoEmpresa.funeraria, pontoApoio: 'Filial 4'),
  EmpresaGrupo(codigo: 'E11', nome: 'Funerária Filial 5', cnpj: '00.000.011/0001-11', ramo: RamoEmpresa.funeraria, pontoApoio: 'Filial 5'),
  EmpresaGrupo(codigo: 'E12', nome: 'Funerária Filial 6', cnpj: '00.000.012/0001-12', ramo: RamoEmpresa.funeraria, pontoApoio: 'Filial 6'),
];

final empresasGrupoProvider = NotifierProvider<EmpresasGrupoNotifier, GrupoEmpresas>(EmpresasGrupoNotifier.new);

class EmpresasGrupoNotifier extends Notifier<GrupoEmpresas> {
  @override
  GrupoEmpresas build() => const GrupoEmpresas(pontosApoio: _pontos, empresas: _empresas);

  /// Nova ou alterada. Nome e CNPJ obrigatórios; CNPJ sem repetir.
  void salvar(EmpresaGrupo e) {
    if (e.nome.trim().length < 3) throw ArgumentError('Informe o nome da empresa.');
    final cnpj = e.cnpj.replaceAll(RegExp(r'\D'), '');
    if (cnpj.length != 14) throw ArgumentError('O CNPJ tem 14 números.');
    if (state.empresas.any((o) => o.codigo != e.codigo && o.cnpj.replaceAll(RegExp(r'\D'), '') == cnpj)) throw ArgumentError('Já existe uma empresa com esse CNPJ.');
    final existe = state.empresas.any((o) => o.codigo == e.codigo);
    state = GrupoEmpresas(
      pontosApoio: state.pontosApoio,
      empresas: existe ? [for (final o in state.empresas) o.codigo == e.codigo ? e : o] : [...state.empresas, e],
    );
  }

  String proximoCodigo() => 'E${(state.empresas.length + 1).toString().padLeft(2, '0')}';
}
