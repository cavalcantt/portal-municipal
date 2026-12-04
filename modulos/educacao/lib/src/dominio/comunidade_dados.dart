import 'package:flutter/foundation.dart';

/// Comunicado escolar enviado ao aplicativo da família.
@immutable
class ComunicadoRede {
  const ComunicadoRede({
    required this.id,
    required this.codigo,
    required this.titulo,
    required this.mensagem,
    required this.publicoAlvo,
    required this.data,
    required this.enviados,
    required this.lidos,
    required this.apm,
  });

  final String id;
  final String codigo;
  final String titulo;
  final String mensagem;
  final String publicoAlvo;
  final DateTime data;
  final int enviados;
  final int lidos;
  final bool apm;

  double get taxaLeitura => enviados == 0 ? 1.0 : (lidos / enviados).clamp(0.0, 1.0);
}

/// Evento escolar, reunião de pais ou assembleia APM com inscrição via QR Code.
@immutable
class EventoComunidade {
  const EventoComunidade({
    required this.id,
    required this.codigo,
    required this.titulo,
    required this.escolaNome,
    required this.local,
    required this.data,
    required this.vagas,
    required this.inscritos,
    required this.reuniaoPais,
    required this.confirmadoUsuario,
  });

  final String id;
  final String codigo;
  final String titulo;
  final String escolaNome;
  final String local;
  final DateTime data;
  final int vagas;
  final int inscritos;
  final bool reuniaoPais;
  final bool confirmadoUsuario;

  EventoComunidade copyWith({int? inscritos, bool? confirmadoUsuario}) => EventoComunidade(
        id: id,
        codigo: codigo,
        titulo: titulo,
        escolaNome: escolaNome,
        local: local,
        data: data,
        vagas: vagas,
        inscritos: inscritos ?? this.inscritos,
        reuniaoPais: reuniaoPais,
        confirmadoUsuario: confirmadoUsuario ?? this.confirmadoUsuario,
      );
}

/// Condicionalidade do VAAR (Valor Aluno Ano Resultado · Fundeb) para repasse federal.
@immutable
class CondicionalidadeVaar {
  const CondicionalidadeVaar({
    required this.id,
    required this.codigo,
    required this.titulo,
    required this.descricao,
    required this.pesoPercentual,
    required this.atendida,
    this.pendencia,
  });

  final String id;
  final String codigo;
  final String titulo;
  final String descricao;
  final int pesoPercentual;
  final bool atendida;
  final String? pendencia;

  CondicionalidadeVaar copyWith({bool? atendida}) => CondicionalidadeVaar(
        id: id,
        codigo: codigo,
        titulo: titulo,
        descricao: descricao,
        pesoPercentual: pesoPercentual,
        atendida: atendida ?? this.atendida,
        pendencia: atendida == true ? null : pendencia,
      );
}

/// Pendência detectada para Educacenso (INEP) ou migração SED-SP.
@immutable
class PendenciaCenso {
  const PendenciaCenso({
    required this.id,
    required this.codigo,
    required this.entidade,
    required this.escolaNome,
    required this.campoFaltante,
    required this.corrigida,
  });

  final String id;
  final String codigo;
  final String entidade; // Aluno, Docente, Turma, Escola
  final String escolaNome;
  final String campoFaltante;
  final bool corrigida;

  PendenciaCenso copyWith({bool? corrigida}) => PendenciaCenso(
        id: id,
        codigo: codigo,
        entidade: entidade,
        escolaNome: escolaNome,
        campoFaltante: campoFaltante,
        corrigida: corrigida ?? this.corrigida,
      );
}

/// Modelo oficial de relatório com leitura inteligente antes da impressão.
@immutable
class ModeloRelatorioRede {
  const ModeloRelatorioRede({
    required this.id,
    required this.codigo,
    required this.pasta, // Gerenciais, Pedagógicos, Pessoas & RH, Apoio & Censo
    required this.titulo,
    required this.subtitulo,
    required this.leituraIA,
    required this.colunas,
    required this.linhas,
  });

  final String id;
  final String codigo;
  final String pasta;
  final String titulo;
  final String subtitulo;
  final String leituraIA;
  final List<String> colunas;
  final List<List<String>> linhas;
}

/// Perfil de acesso por cargo e escopo de unidades escolares.
@immutable
class PerfilAcessoSistema {
  const PerfilAcessoSistema({
    required this.id,
    required this.cargo,
    required this.escopo,
    required this.usuariosAtivos,
    required this.podeEditarNotas,
    required this.podeEmitirDocumentos,
    required this.podeVerDadosSensiveisLgpd,
    required this.podeGerenciarUsuarios,
  });

  final String id;
  final String cargo;
  final String escopo;
  final int usuariosAtivos;
  final bool podeEditarNotas;
  final bool podeEmitirDocumentos;
  final bool podeVerDadosSensiveisLgpd;
  final bool podeGerenciarUsuarios;

  PerfilAcessoSistema copyWith({
    bool? podeEditarNotas,
    bool? podeEmitirDocumentos,
    bool? podeVerDadosSensiveisLgpd,
  }) =>
      PerfilAcessoSistema(
        id: id,
        cargo: cargo,
        escopo: escopo,
        usuariosAtivos: usuariosAtivos,
        podeEditarNotas: podeEditarNotas ?? this.podeEditarNotas,
        podeEmitirDocumentos: podeEmitirDocumentos ?? this.podeEmitirDocumentos,
        podeVerDadosSensiveisLgpd: podeVerDadosSensiveisLgpd ?? this.podeVerDadosSensiveisLgpd,
        podeGerenciarUsuarios: podeGerenciarUsuarios,
      );
}

/// Log de auditoria de acessos e eventos sensíveis.
@immutable
class RegistroAuditoria {
  const RegistroAuditoria({
    required this.id,
    required this.usuario,
    required this.acao,
    required this.unidade,
    required this.dataHora,
  });

  final String id;
  final String usuario;
  final String acao;
  final String unidade;
  final DateTime dataHora;
}

/// Registro de entrada escolar com consentimento LGPD para menores.
@immutable
class RegistroFacialAluno {
  const RegistroFacialAluno({
    required this.id,
    required this.ra,
    required this.alunoNome,
    required this.escolaNome,
    required this.turmaNome,
    required this.responsavel,
    required this.consentimentoLgpd,
    this.ultimaEntrada,
    this.metodoUltimoRegistro,
  });

  final String id;
  final String ra;
  final String alunoNome;
  final String escolaNome;
  final String turmaNome;
  final String responsavel;
  final bool consentimentoLgpd;
  final DateTime? ultimaEntrada;
  final String? metodoUltimoRegistro;

  RegistroFacialAluno copyWith({
    bool? consentimentoLgpd,
    DateTime? ultimaEntrada,
    String? metodoUltimoRegistro,
  }) =>
      RegistroFacialAluno(
        id: id,
        ra: ra,
        alunoNome: alunoNome,
        escolaNome: escolaNome,
        turmaNome: turmaNome,
        responsavel: responsavel,
        consentimentoLgpd: consentimentoLgpd ?? this.consentimentoLgpd,
        ultimaEntrada: ultimaEntrada ?? this.ultimaEntrada,
        metodoUltimoRegistro: metodoUltimoRegistro ?? this.metodoUltimoRegistro,
      );
}
