import 'package:flutter/foundation.dart';

/// Apontamento mensal e acumulado da "Ficha 100" de frequência do servidor.
@immutable
class RegistroFrequenciaServidor {
  const RegistroFrequenciaServidor({
    required this.id,
    required this.codigo,
    required this.servidorNome,
    required this.cargo,
    required this.escolaNome,
    required this.diasTrabalhados,
    required this.faltasAbonadas,
    required this.faltasJustificadas,
    required this.faltasInjustificadas,
    required this.licencas,
    required this.atestadoPendente,
  });

  final String id;
  final String codigo;
  final String servidorNome;
  final String cargo;
  final String escolaNome;
  final int diasTrabalhados;
  final int faltasAbonadas;
  final int faltasJustificadas;
  final int faltasInjustificadas;
  final int licencas;
  final bool atestadoPendente;

  int get totalFaltas => faltasAbonadas + faltasJustificadas + faltasInjustificadas;
  double get pontualidade => totalFaltas == 0 ? 1.0 : (diasTrabalhados / (diasTrabalhados + totalFaltas));
}

/// Protocolo digital de atestado médico lido por OCR.
@immutable
class AtestadoProtocolo {
  const AtestadoProtocolo({
    required this.id,
    required this.protocolo,
    required this.servidorNome,
    required this.cid,
    required this.crm,
    required this.dias,
    required this.dataInicio,
    required this.validadoOcr,
    required this.status,
  });

  final String id;
  final String protocolo;
  final String servidorNome;
  final String cid;
  final String crm;
  final int dias;
  final DateTime dataInicio;
  final bool validadoOcr;
  final String status;

  AtestadoProtocolo copyWith({String? status}) => AtestadoProtocolo(
        id: id,
        protocolo: protocolo,
        servidorNome: servidorNome,
        cid: cid,
        crm: crm,
        dias: dias,
        dataInicio: dataInicio,
        validadoOcr: validadoOcr,
        status: status ?? this.status,
      );
}

enum ModalidadeCertame {
  seletivo('Processo Seletivo'),
  reserva('Cadastro Reserva'),
  remocao('Concurso de Remoção');

  const ModalidadeCertame(this.rotulo);
  final String rotulo;
}

enum SituacaoCandidato {
  classificado('Classificado'),
  convocado('Convocado'),
  empossado('Empossado / Lotado');

  const SituacaoCandidato(this.rotulo);
  final String rotulo;
}

/// Candidato inscrito em processo seletivo externo, cadastro reserva ou remoção.
@immutable
class CandidatoCertame {
  const CandidatoCertame({
    required this.id,
    required this.inscricao,
    required this.nome,
    required this.modalidade,
    required this.cargo,
    required this.notaProva,
    required this.notaTitulos,
    required this.status,
    required this.escolaDestino,
  });

  final String id;
  final String inscricao;
  final String nome;
  final ModalidadeCertame modalidade;
  final String cargo;
  final double notaProva;
  final double notaTitulos;
  final SituacaoCandidato status;
  final String escolaDestino;

  double get pontuacaoFinal => notaProva + notaTitulos;

  CandidatoCertame copyWith({SituacaoCandidato? status}) => CandidatoCertame(
        id: id,
        inscricao: inscricao,
        nome: nome,
        modalidade: modalidade,
        cargo: cargo,
        notaProva: notaProva,
        notaTitulos: notaTitulos,
        status: status ?? this.status,
        escolaDestino: escolaDestino,
      );
}

/// Curso ou trilha de formação continuada dos profissionais da rede.
@immutable
class CursoFormacao {
  const CursoFormacao({
    required this.id,
    required this.codigo,
    required this.titulo,
    required this.trilha,
    required this.cargaHoraria,
    required this.ministrante,
    required this.dataInicio,
    required this.inscritos,
    required this.concluintes,
    required this.modalidade,
  });

  final String id;
  final String codigo;
  final String titulo;
  final String trilha;
  final int cargaHoraria;
  final String ministrante;
  final DateTime dataInicio;
  final int inscritos;
  final int concluintes;
  final String modalidade;

  double get taxaConclusao => inscritos == 0 ? 0.0 : (concluintes / inscritos).clamp(0.0, 1.0);
}
