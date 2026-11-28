import 'package:flutter/material.dart';
import 'package:nucleo/nucleo.dart';

/// Empresas que usam o portal. O build escolhe pela variável `EMPRESA`:
/// `flutter run -d chrome --dart-define=EMPRESA=cardassi`.
const _empresas = {
  'cardassi': Organizacao(
    nome: 'Cardassi',
    uf: 'SP',
    cidade: 'Araçatuba',
    ramo: 'Serviços funerários',
    tipo: TipoOrganizacao.empresa,
    corPrincipal: Color(0xFF2F4A7A),
    modulosContratados: {ModuloId.almoxarifado, ModuloId.identificacao, ModuloId.compras, ModuloId.equipe},
  ),
  'demonstracao': Organizacao(
    nome: 'Empresa Demonstração',
    uf: 'SP',
    cidade: 'Araçatuba',
    ramo: 'Serviços',
    tipo: TipoOrganizacao.empresa,
    corPrincipal: Color(0xFF3F51C8),
    modulosContratados: {ModuloId.almoxarifado, ModuloId.compras, ModuloId.equipe},
  ),
};

const _escolhida = String.fromEnvironment('EMPRESA', defaultValue: 'cardassi');

final organizacaoAtual = _empresas[_escolhida] ?? _empresas['cardassi']!;
