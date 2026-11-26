import 'package:flutter/material.dart';
import 'package:nucleo/nucleo.dart';

/// Configuração de cada cidade. O build escolhe pela variável `MUNICIPIO`:
/// `flutter run --dart-define=MUNICIPIO=auriflama`.
const _municipios = {
  'guararapes': Municipio(
    nome: 'Guararapes',
    uf: 'SP',
    corPrincipal: Color(0xFF3F51C8),
    modulosContratados: {ModuloId.educacao},
  ),
  'auriflama': Municipio(
    nome: 'Auriflama',
    uf: 'SP',
    corPrincipal: Color(0xFF1E7F5C),
    modulosContratados: {ModuloId.educacao},
  ),
  'general-salgado': Municipio(
    nome: 'General Salgado',
    uf: 'SP',
    corPrincipal: Color(0xFF2F6FB8),
    modulosContratados: {ModuloId.educacao},
  ),
};

const _escolhido = String.fromEnvironment('MUNICIPIO', defaultValue: 'guararapes');

final municipioAtual = _municipios[_escolhido] ?? _municipios['guararapes']!;
