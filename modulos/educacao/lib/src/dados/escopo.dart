import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';

import '../dominio/rede.dart';
import 'providers.dart';

/// Visão da rede e permissões aplicadas ao cargo e unidade do usuário logado.
@immutable
class EscopoUsuarioEducacao {
  const EscopoUsuarioEducacao({
    required this.usuario,
    required this.redeCompleta,
    required this.redeVisivel,
  });

  final Usuario? usuario;
  final RedeEducacao redeCompleta;
  final RedeEducacao redeVisivel;

  bool get filtradoPorUnidade => usuario?.unidade != null;
  String? get unidadeAtiva => usuario?.unidade;

  bool get ehProfessorRegular => usuario?.ehProfessorRegular ?? false;
  bool get ehEquipeAee => usuario?.ehEquipeAee ?? false;
  bool get podeVerDadosClinicos => usuario?.podeVerInclusaoClinica ?? true;
  bool get podeRodarMatricula => usuario?.podeRodarMatricula ?? true;
  bool get podeAprovarPei => usuario?.podeAprovarPei ?? true;
  bool get podeAprovarPlanoAula => usuario?.podeAprovarPlanoAula ?? true;
  bool get podeGerenciarLotacao =>
      usuario == null || usuario!.ehGestaoRede || usuario!.ehGestaoUnidade;
  bool get podeLancarNotas =>
      usuario == null || usuario!.ehGestaoRede || usuario!.ehGestaoUnidade || usuario!.ehProfessorRegular;
}

/// Provider único de escopo: filtra escolas, turmas e alunos conforme cargo/unidade.
final escopoProvider = Provider<EscopoUsuarioEducacao>((ref) {
  final usuario = ref.watch(usuarioProvider);
  final rede = ref.watch(redeProvider);

  if (usuario == null || usuario.ehGestaoRede || usuario.unidade == null) {
    return EscopoUsuarioEducacao(
      usuario: usuario,
      redeCompleta: rede,
      redeVisivel: rede,
    );
  }

  final unidadeNorm = usuario.unidade!.trim().toLowerCase();
  final escolasFiltradas = [
    for (final e in rede.escolas)
      if (e.nome.toLowerCase() == unidadeNorm || e.nome.toLowerCase().contains(unidadeNorm)) e,
  ];
  final idsEscolas = {for (final e in escolasFiltradas) e.id};

  var turmasFiltradas = [
    for (final t in rede.turmas)
      if (idsEscolas.contains(t.escolaId)) t,
  ];

  if (usuario.ehProfessorRegular && turmasFiltradas.isNotEmpty) {
    if (usuario.turmaId != null) {
      turmasFiltradas = [
        for (final t in turmasFiltradas)
          if (t.id == usuario.turmaId) t,
      ];
    } else {
      turmasFiltradas = turmasFiltradas.take(2).toList();
    }
  }

  final idsTurmas = {for (final t in turmasFiltradas) t.id};
  final alunosFiltrados = [
    for (final a in rede.alunos)
      if (idsEscolas.contains(a.escolaId) && (!usuario.ehProfessorRegular || idsTurmas.contains(a.turmaId))) a,
  ];

  final redeVisivel = RedeEducacao(
    escolas: escolasFiltradas.isEmpty ? rede.escolas : escolasFiltradas,
    turmas: turmasFiltradas.isEmpty ? rede.turmas : turmasFiltradas,
    alunos: alunosFiltrados,
    hoje: rede.hoje,
  );

  return EscopoUsuarioEducacao(
    usuario: usuario,
    redeCompleta: rede,
    redeVisivel: redeVisivel,
  );
});
