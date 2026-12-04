import 'package:flutter/foundation.dart';

/// Tipo de unidade da rede municipal.
enum TipoEscola {
  creche('Creche', 'Educação infantil (0 a 3 anos)'),
  emei('EMEI', 'Pré-escola (4 e 5 anos)'),
  emeb('EMEB', 'Ensino fundamental');

  const TipoEscola(this.sigla, this.descricao);
  final String sigla;
  final String descricao;
}

enum Turno {
  manha('Manhã'),
  tarde('Tarde'),
  integral('Integral');

  const Turno(this.rotulo);
  final String rotulo;
}

@immutable
class Escola {
  const Escola({
    required this.id,
    required this.nome,
    required this.tipo,
    required this.bairro,
    required this.diretor,
    required this.telefone,
  });

  final String id;
  final String nome;
  final TipoEscola tipo;
  final String bairro;
  final String diretor;
  final String telefone;

  /// Código de identificação oficial da unidade escolar.
  String get codigo => 'ESC-${id.toUpperCase().padLeft(3, '0')}';
}

@immutable
class Turma {
  const Turma({
    required this.id,
    required this.escolaId,
    required this.nome,
    required this.turno,
    required this.vagas,
    required this.professor,
    required this.idadeMinima,
  });

  final String id;
  final String escolaId;

  /// Código de identificação oficial da turma.
  String get codigo => 'TUR-${id.toUpperCase()}';

  /// Ex.: "Berçário II A", "3º ano B".
  final String nome;
  final Turno turno;

  /// Vagas totais da turma.
  final int vagas;
  final String professor;

  /// Idade mínima em anos (corte de 31/03), usada na matrícula automática.
  final int idadeMinima;
}

/// Condição acompanhada pela educação inclusiva.
enum Condicao {
  tea('TEA'),
  tdah('TDAH'),
  deficienciaIntelectual('Deficiência intelectual'),
  deficienciaAuditiva('Deficiência auditiva'),
  deficienciaVisual('Deficiência visual'),
  deficienciaFisica('Deficiência física');

  const Condicao(this.rotulo);
  final String rotulo;
}

/// Acompanhamento de um aluno da educação inclusiva.
@immutable
class Inclusao {
  const Inclusao({
    required this.condicao,
    required this.temLaudo,
    required this.temPei,
    required this.evolucaoPei,
    this.ptiSaude,
    this.profissionalApoio = false,
    this.aee = false,
  });

  final Condicao condicao;
  final bool temLaudo;

  /// Plano Educacional Individualizado feito pela escola.
  final bool temPei;

  /// Andamento das metas do PEI (0 a 1).
  final double evolucaoPei;

  /// Plano terapêutico que veio da saúde (UBS, clínica). Ex.: "Fono · UBS Centro".
  final String? ptiSaude;

  /// Tem profissional de apoio em sala.
  final bool profissionalApoio;

  /// Frequenta o Atendimento Educacional Especializado (sala de recursos).
  final bool aee;
}

@immutable
class Aluno {
  const Aluno({
    required this.id,
    required this.nome,
    required this.nascimento,
    required this.escolaId,
    required this.turmaId,
    required this.responsavel,
    required this.frequencia,
    this.media,
    this.inclusao,
    this.transporte = false,
    this.bolsaFamilia = false,
  });

  final String id;
  final String nome;
  final DateTime nascimento;
  final String escolaId;
  final String turmaId;
  final String responsavel;

  /// Presença no ano (0 a 1).
  final double frequencia;

  /// Média das notas no bimestre (fundamental). Nulo na educação infantil.
  final double? media;
  final Inclusao? inclusao;

  /// Usa o transporte escolar.
  final bool transporte;

  /// A família recebe Bolsa Família (frequência mínima é condicionalidade).
  final bool bolsaFamilia;

  int idadeEm(DateTime hoje) {
    var anos = hoje.year - nascimento.year;
    if (hoje.month < nascimento.month || (hoje.month == nascimento.month && hoje.day < nascimento.day)) anos--;
    return anos;
  }

  /// Frequência mínima exigida pelo Bolsa Família para a idade.
  double minimoBolsaFamilia(DateTime hoje) => idadeEm(hoje) < 6 ? .60 : .75;

  /// Abaixo do mínimo: a escola precisa fazer a busca ativa.
  bool infrequente(DateTime hoje) => frequencia < minimoBolsaFamilia(hoje);

  /// Registro do Aluno (RA / Matrícula escolar oficial).
  String get codigo => 'RA-${id.toUpperCase().replaceAll('A', '').padLeft(4, '0')}';
}

/// Situação de um pedido de vaga.
enum SituacaoPedido {
  aguardando('Aguardando vaga'),
  encaixado('Vaga encontrada'),
  matriculado('Matriculado');

  const SituacaoPedido(this.rotulo);
  final String rotulo;
}

/// Pedido de vaga feito pela família (pelo app ou na secretaria).
@immutable
class PedidoVaga {
  const PedidoVaga({
    required this.id,
    required this.crianca,
    required this.nascimento,
    required this.bairro,
    required this.responsavel,
    required this.pedidoEm,
    this.prioridade,
    this.situacao = SituacaoPedido.aguardando,
    this.escolaSugeridaId,
  });

  final String id;
  final String crianca;
  final DateTime nascimento;
  final String bairro;
  final String responsavel;
  final DateTime pedidoEm;

  /// Motivo de prioridade legal (ex.: "Mãe trabalhadora", "Medida protetiva").
  final String? prioridade;
  final SituacaoPedido situacao;
  final String? escolaSugeridaId;

  /// Protocolo de controle do pedido de vaga.
  String get codigo => 'PED-${id.toUpperCase().replaceAll('P', '').padLeft(4, '0')}';

  PedidoVaga copyWith({SituacaoPedido? situacao, String? escolaSugeridaId}) => PedidoVaga(
    id: id,
    crianca: crianca,
    nascimento: nascimento,
    bairro: bairro,
    responsavel: responsavel,
    pedidoEm: pedidoEm,
    prioridade: prioridade,
    situacao: situacao ?? this.situacao,
    escolaSugeridaId: escolaSugeridaId ?? this.escolaSugeridaId,
  );
}
