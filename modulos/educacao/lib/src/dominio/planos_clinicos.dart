import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import 'pei.dart';

/// Como o plano terapêutico (PTI/PEI clínico) chegou ao portal.
enum OrigemPlanoClinico {
  integracaoDireta('Integração direta (Quati Gestão / Cinic)', Icons.sync_rounded, Cores.sucesso),
  ocrArquivo('Leitura de PDF/foto por OCR', Icons.document_scanner_outlined, Cores.info),
  cadastroManual('Cadastro manual em passos', Icons.edit_note_rounded, Cores.inclusao);

  const OrigemPlanoClinico(this.rotulo, this.icone, this.cor);
  final String rotulo;
  final IconData icone;
  final Color cor;
}

/// Consentimento LGPD da família pelo EducaIn Família.
enum StatusAutorizacaoFamilia {
  autorizada('Autorizado pela família (LGPD)', Cores.sucesso),
  pendente('Aguardando autorização da família', Cores.alerta),
  recusada('Compartilhamento não autorizado', Cores.perigo);

  const StatusAutorizacaoFamilia(this.rotulo, this.cor);
  final String rotulo;
  final Color cor;
}

/// Nível de apoio no registro diário do AEE / profissional de apoio.
enum NivelApoioDiario {
  sozinho('Fez sozinho', Cores.sucesso),
  dicaVisual('Com dica visual', Cores.info),
  dicaVerbal('Com dica falada', Cores.primaria),
  apoioParcial('Com apoio parcial', Cores.alerta),
  apoioTotal('Com apoio total', Cores.inclusao);

  const NivelApoioDiario(this.rotulo, this.cor);
  final String rotulo;
  final Color cor;
}

/// Meta individual vinda do PTI da clínica ou UBS.
@immutable
class MetaPti {
  const MetaPti({
    required this.id,
    required this.area,
    required this.objetivo,
    required this.orientacaoSala,
    this.usadaNoPei = false,
  });

  final String id;
  final AreaPei area;
  final String objetivo;
  final String orientacaoSala;
  final bool usadaNoPei;

  MetaPti copyWith({bool? usadaNoPei}) => MetaPti(
        id: id,
        area: area,
        objetivo: objetivo,
        orientacaoSala: orientacaoSala,
        usadaNoPei: usadaNoPei ?? this.usadaNoPei,
      );
}

/// Plano Terapêutico Individual (PTI) ou PEI clínico recebido da saúde/clínica.
@immutable
class PlanoClinicoRecebido {
  const PlanoClinicoRecebido({
    required this.id,
    required this.alunoId,
    required this.titulo,
    required this.instituicao,
    required this.profissional,
    required this.especialidade,
    required this.origem,
    required this.emitidoEm,
    required this.validade,
    required this.statusAutorizacao,
    required this.metas,
    this.arquivoOriginal,
    this.compartilharEvolucaoClinica = false,
  });

  final String id;
  final String alunoId;
  final String titulo;
  final String instituicao;
  final String profissional;
  final String especialidade;
  final OrigemPlanoClinico origem;
  final DateTime emitidoEm;
  final DateTime validade;
  final StatusAutorizacaoFamilia statusAutorizacao;
  final List<MetaPti> metas;
  final String? arquivoOriginal;
  final bool compartilharEvolucaoClinica;

  bool get autorizado => statusAutorizacao == StatusAutorizacaoFamilia.autorizada;

  bool venceEmBreve(DateTime hoje) =>
      validade.difference(hoje).inDays >= 0 && validade.difference(hoje).inDays <= 30;

  PlanoClinicoRecebido copyWith({
    StatusAutorizacaoFamilia? statusAutorizacao,
    List<MetaPti>? metas,
    bool? compartilharEvolucaoClinica,
  }) =>
      PlanoClinicoRecebido(
        id: id,
        alunoId: alunoId,
        titulo: titulo,
        instituicao: instituicao,
        profissional: profissional,
        especialidade: especialidade,
        origem: origem,
        emitidoEm: emitidoEm,
        validade: validade,
        statusAutorizacao: statusAutorizacao ?? this.statusAutorizacao,
        metas: metas ?? this.metas,
        arquivoOriginal: arquivoOriginal,
        compartilharEvolucaoClinica:
            compartilharEvolucaoClinica ?? this.compartilharEvolucaoClinica,
      );
}

/// Registro diário lançado pelo professor de AEE ou profissional de apoio.
@immutable
class RegistroDiarioAee {
  const RegistroDiarioAee({
    required this.id,
    required this.alunoId,
    required this.data,
    required this.autor,
    required this.metaRelacionada,
    required this.nivelApoio,
    required this.regulacao,
    required this.oQueFuncionou,
    this.houveCrise = false,
    this.observacao = '',
  });

  final String id;
  final String alunoId;
  final DateTime data;
  final String autor;
  final String metaRelacionada;
  final NivelApoioDiario nivelApoio;
  final String regulacao;
  final String oQueFuncionou;
  final bool houveCrise;
  final String observacao;
}
