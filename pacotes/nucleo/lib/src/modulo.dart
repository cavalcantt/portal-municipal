import 'package:flutter/material.dart';

/// Todos os módulos que a plataforma oferece. A ordem é a do menu.
enum ModuloId {
  educacao('Educação', Icons.school_outlined, Icons.school_rounded),
  saude('Saúde', Icons.health_and_safety_outlined, Icons.health_and_safety_rounded),
  assistenciaSocial('Assistência Social', Icons.diversity_1_outlined, Icons.diversity_1_rounded),
  compras('Compras e Licitações', Icons.gavel_outlined, Icons.gavel_rounded),
  almoxarifado('Almoxarifado e Patrimônio', Icons.inventory_2_outlined, Icons.inventory_2_rounded),
  protocolo('Protocolo e Documentos', Icons.description_outlined, Icons.description_rounded);

  const ModuloId(this.nome, this.icone, this.iconeAtivo);

  final String nome;
  final IconData icone;
  final IconData iconeAtivo;
}

/// Uma tela de um módulo, como aparece no menu e nas rotas.
@immutable
class TelaModulo {
  const TelaModulo({
    required this.caminho,
    required this.titulo,
    required this.icone,
    required this.construir,
    this.descricao,
    this.cargos,
  });

  /// Caminho da rota, sempre começando pelo módulo: `/educacao/alunos`.
  final String caminho;
  final String titulo;
  final String? descricao;
  final IconData icone;
  final WidgetBuilder construir;

  /// Cargos que veem a tela. Nulo = todos os cargos com acesso ao módulo.
  final Set<Cargo>? cargos;
}

/// Grupo de telas no menu (ex.: "Matrícula" dentro de Educação).
@immutable
class GrupoTelas {
  const GrupoTelas(this.titulo, this.telas);
  final String? titulo;
  final List<TelaModulo> telas;
}

/// O que cada módulo entrega para a plataforma. O app junta as definições
/// dos módulos contratados e monta o menu e as rotas.
@immutable
class DefinicaoModulo {
  const DefinicaoModulo({
    required this.id,
    required this.inicio,
    required this.grupos,
  });

  final ModuloId id;

  /// Tela de entrada do módulo (o painel).
  final TelaModulo inicio;
  final List<GrupoTelas> grupos;

  Iterable<TelaModulo> get todasAsTelas sync* {
    yield inicio;
    for (final g in grupos) {
      yield* g.telas;
    }
  }
}

/// Cargos dos servidores. Definem o que cada pessoa vê.
enum Cargo {
  prefeito('Prefeito(a)'),
  secretario('Secretário(a)'),
  equipeSecretaria('Equipe da Secretaria'),
  diretor('Diretor(a) de escola'),
  coordenador('Coordenador(a) pedagógico(a)'),
  secretarioEscolar('Secretário(a) escolar'),
  professor('Professor(a) da turma'),
  professorAee('Professor(a) de AEE'),
  profissionalApoio('Profissional de apoio'),
  nutricionista('Nutricionista'),
  administrador('Administrador do sistema');

  const Cargo(this.rotulo);
  final String rotulo;
}
