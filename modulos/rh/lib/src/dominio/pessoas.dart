import 'package:flutter/foundation.dart';

enum Jornada {
  comercial('44h semanais'),
  plantao12x36('Plantão 12x36');

  const Jornada(this.rotulo);
  final String rotulo;
}

/// Turno da escala 24h.
enum Turno {
  dia('Dia (7h às 19h)'),
  noite('Noite (19h às 7h)');

  const Turno(this.rotulo);
  final String rotulo;
}

/// Função na escala: em cada turno precisa ter pelo menos uma pessoa de cada.
enum FuncaoPlantao {
  agente('Agente funerário'),
  motorista('Motorista'),
  atendente('Atendente');

  const FuncaoPlantao(this.rotulo);
  final String rotulo;
}

@immutable
class Colaborador {
  const Colaborador({
    required this.matricula,
    required this.nome,
    required this.funcao,
    required this.setor,
    required this.admissao,
    required this.salario,
    required this.jornada,
    this.plantao,
    this.insalubridade = false,
    this.cnhValidade,
    this.asoValidade,
    this.vacinaHepatiteB = true,
    this.bancoHoras = 0,
    this.horasExtrasMes = 0,
    this.horasNoturnasMes = 0,
    this.faltasMes = 0,
    this.dependentes = 0,
  });

  final String matricula;
  final String nome;

  /// Cargo no registro (ex.: "Tanatopraxista").
  final String funcao;
  final String setor;
  final DateTime admissao;
  final double salario;
  final Jornada jornada;

  /// Função que cobre na escala 24h (nulo = não entra no plantão).
  final FuncaoPlantao? plantao;

  /// Contato com agentes biológicos (preparo de corpos): insalubridade em grau máximo.
  final bool insalubridade;
  final DateTime? cnhValidade;
  final DateTime? asoValidade;
  final bool vacinaHepatiteB;
  final double bancoHoras;
  final double horasExtrasMes;
  final double horasNoturnasMes;
  final int faltasMes;
  final int dependentes;

  String get primeiroNome => nome.split(' ').first;

  /// Fim do período concessivo das férias em aberto: 12 meses para tirar
  /// depois de completar cada período aquisitivo de 12 meses. Passou, paga em dobro.
  DateTime limiteFerias(DateTime hoje) {
    var aquisitivo = DateTime(admissao.year + 1, admissao.month, admissao.day);
    while (DateTime(aquisitivo.year + 1, aquisitivo.month, aquisitivo.day).isBefore(hoje)) {
      aquisitivo = DateTime(aquisitivo.year + 1, aquisitivo.month, aquisitivo.day);
    }
    return DateTime(aquisitivo.year + 1, aquisitivo.month, aquisitivo.day);
  }
}

/// Um documento ou exame com vencimento.
enum TipoVencimento {
  ferias('Férias'),
  aso('Exame ocupacional (ASO)'),
  cnh('CNH'),
  vacina('Vacina hepatite B');

  const TipoVencimento(this.rotulo);
  final String rotulo;
}

typedef Vencimento = ({Colaborador pessoa, TipoVencimento tipo, DateTime? data, int dias, String texto});

/// O que vence nos próximos [janela] dias (e o que já venceu), do mais urgente.
List<Vencimento> vencimentos(List<Colaborador> pessoas, DateTime hoje, {int janela = 60}) {
  final d0 = DateTime(hoje.year, hoje.month, hoje.day);
  int dias(DateTime d) => DateTime(d.year, d.month, d.day).difference(d0).inDays;
  final r = <Vencimento>[];
  for (final p in pessoas) {
    final f = p.limiteFerias(hoje);
    if (dias(f) <= janela) r.add((pessoa: p, tipo: TipoVencimento.ferias, data: f, dias: dias(f), texto: 'Tirar férias até ${_data(f)} (depois paga em dobro)'));
    if (p.asoValidade != null && dias(p.asoValidade!) <= janela) {
      r.add((pessoa: p, tipo: TipoVencimento.aso, data: p.asoValidade, dias: dias(p.asoValidade!), texto: 'ASO periódico vence em ${_data(p.asoValidade!)}'));
    }
    if (p.cnhValidade != null && dias(p.cnhValidade!) <= janela) {
      r.add((pessoa: p, tipo: TipoVencimento.cnh, data: p.cnhValidade, dias: dias(p.cnhValidade!), texto: 'CNH vence em ${_data(p.cnhValidade!)}: sem ela, não dirige o carro funerário'));
    }
    if (p.insalubridade && !p.vacinaHepatiteB) {
      r.add((pessoa: p, tipo: TipoVencimento.vacina, data: null, dias: -1, texto: 'Trabalha no preparo sem a vacina de hepatite B registrada'));
    }
  }
  r.sort((a, b) => a.dias.compareTo(b.dias));
  return r;
}

String _data(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

/// Quem está em cada turno de cada dia.
typedef Escala = Map<(DateTime, Turno), List<String>>;

/// Turnos em que falta alguma função obrigatória.
List<({DateTime dia, Turno turno, FuncaoPlantao falta})> buracosNaEscala(Escala escala, List<Colaborador> pessoas) {
  final porMatricula = {for (final p in pessoas) p.matricula: p};
  final r = <({DateTime dia, Turno turno, FuncaoPlantao falta})>[];
  final chaves = escala.keys.toList()..sort((a, b) => a.$1.compareTo(b.$1) != 0 ? a.$1.compareTo(b.$1) : a.$2.index.compareTo(b.$2.index));
  for (final k in chaves) {
    final funcoes = <FuncaoPlantao?>{
      for (final m in escala[k]!) ...[
        porMatricula[m]?.plantao,
        // quem tem CNH e não é do plantão (ex.: encarregado de frota) pode cobrir como motorista
        if (porMatricula[m]?.plantao == null && porMatricula[m]?.cnhValidade != null) FuncaoPlantao.motorista,
      ],
    };
    for (final f in FuncaoPlantao.values) {
      if (!funcoes.contains(f)) r.add((dia: k.$1, turno: k.$2, falta: f));
    }
  }
  return r;
}
