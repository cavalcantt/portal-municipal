import 'modelos.dart';

/// A rede municipal inteira e as contas que a Secretaria olha todo dia.
/// Só lê dados; quem muda (matrícula, frequência) são os providers.
class RedeEducacao {
  RedeEducacao({
    required this.escolas,
    required this.turmas,
    required this.alunos,
    required this.hoje,
  }) : _turmasPorEscola = _agrupar(turmas, (t) => t.escolaId),
       _alunosPorEscola = _agrupar(alunos, (a) => a.escolaId),
       _alunosPorTurma = _agrupar(alunos, (a) => a.turmaId);

  final List<Escola> escolas;
  final List<Turma> turmas;
  final List<Aluno> alunos;
  final DateTime hoje;

  final Map<String, List<Turma>> _turmasPorEscola;
  final Map<String, List<Aluno>> _alunosPorEscola;
  final Map<String, List<Aluno>> _alunosPorTurma;

  static Map<String, List<T>> _agrupar<T>(List<T> itens, String Function(T) chave) {
    final m = <String, List<T>>{};
    for (final i in itens) {
      (m[chave(i)] ??= []).add(i);
    }
    return m;
  }

  Escola escola(String id) => escolas.firstWhere((e) => e.id == id);
  Turma turma(String id) => turmas.firstWhere((t) => t.id == id);
  List<Turma> turmasDa(String escolaId) => _turmasPorEscola[escolaId] ?? const [];
  List<Aluno> alunosDa(String escolaId) => _alunosPorEscola[escolaId] ?? const [];
  List<Aluno> alunosDaTurma(String turmaId) => _alunosPorTurma[turmaId] ?? const [];

  // ── indicadores ──

  int get totalAlunos => alunos.length;

  int vagasDa(String escolaId) => turmasDa(escolaId).fold(0, (s, t) => s + t.vagas);

  int vagasLivresNa(Turma t) => (t.vagas - alunosDaTurma(t.id).length).clamp(0, t.vagas);

  /// Ocupação das vagas (0 a 1).
  double ocupacaoDa(String escolaId) {
    final vagas = vagasDa(escolaId);
    return vagas == 0 ? 0 : alunosDa(escolaId).length / vagas;
  }

  static double _media(Iterable<double> v) => v.isEmpty ? 0 : v.reduce((a, b) => a + b) / v.length;

  double get frequenciaRede => _media(alunos.map((a) => a.frequencia));

  double frequenciaDa(String escolaId) => _media(alunosDa(escolaId).map((a) => a.frequencia));

  /// Média das notas (só fundamental).
  double? mediaNotasDa(String escolaId) {
    final notas = alunosDa(escolaId).map((a) => a.media).whereType<double>();
    return notas.isEmpty ? null : _media(notas);
  }

  double? get mediaNotasRede {
    final notas = alunos.map((a) => a.media).whereType<double>();
    return notas.isEmpty ? null : _media(notas);
  }

  /// Abaixo da frequência mínima: a escola precisa da busca ativa.
  List<Aluno> get infrequentes => [for (final a in alunos) if (a.infrequente(hoje)) a];

  /// Infrequentes que recebem Bolsa Família: o benefício está em risco.
  List<Aluno> get bolsaFamiliaEmRisco => [for (final a in infrequentes) if (a.bolsaFamilia) a];

  List<Aluno> get inclusao => [for (final a in alunos) if (a.inclusao != null) a];

  /// Alunos da inclusão que ainda não têm PEI.
  List<Aluno> get semPei => [for (final a in inclusao) if (!a.inclusao!.temPei) a];

  /// Alunos da inclusão cujo plano terapêutico (PTI) chegou da saúde.
  List<Aluno> get comPtiDaSaude => [for (final a in inclusao) if (a.inclusao!.ptiSaude != null) a];

  Map<Condicao, int> get inclusaoPorCondicao {
    final m = <Condicao, int>{};
    for (final a in inclusao) {
      m.update(a.inclusao!.condicao, (n) => n + 1, ifAbsent: () => 1);
    }
    return m;
  }

  int get usamTransporte => alunos.where((a) => a.transporte).length;
}

/// Matrícula automática: encontra a melhor vaga para cada pedido da fila.
///
/// Ordem da fila: quem tem prioridade legal primeiro; depois, quem pediu antes.
/// Vaga: turma de creche ou pré-escola da idade da criança, com lugar livre;
/// primeiro no mesmo bairro, depois em qualquer bairro.
List<PedidoVaga> encaixarAutomaticamente(RedeEducacao rede, List<PedidoVaga> pedidos) {
  final livres = <String, int>{for (final t in rede.turmas) t.id: rede.vagasLivresNa(t)};
  final ordem = [...pedidos.where((p) => p.situacao == SituacaoPedido.aguardando)]
    ..sort((a, b) {
      if ((a.prioridade != null) != (b.prioridade != null)) return a.prioridade != null ? -1 : 1;
      return a.pedidoEm.compareTo(b.pedidoEm);
    });
  final resultado = {for (final p in pedidos) p.id: p};
  for (final p in ordem) {
    final idade = _idadeNoCorte(p.nascimento, rede.hoje);
    Turma? escolhida;
    for (final mesmoBairro in [true, false]) {
      for (final t in rede.turmas) {
        final e = rede.escola(t.escolaId);
        if (e.tipo == TipoEscola.emeb) continue;
        if (mesmoBairro && e.bairro != p.bairro) continue;
        if (t.idadeMinima != idade) continue;
        if ((livres[t.id] ?? 0) <= 0) continue;
        escolhida = t;
        break;
      }
      if (escolhida != null) break;
    }
    if (escolhida == null) continue;
    livres[escolhida.id] = livres[escolhida.id]! - 1;
    resultado[p.id] = p.copyWith(situacao: SituacaoPedido.encaixado, escolaSugeridaId: escolhida.escolaId);
  }
  return [for (final p in pedidos) resultado[p.id]!];
}

/// Idade no corte de 31 de março do ano letivo (regra do MEC para a matrícula).
int _idadeNoCorte(DateTime nascimento, DateTime hoje) {
  final corte = DateTime(hoje.year, 3, 31);
  var anos = corte.year - nascimento.year;
  if (corte.month < nascimento.month || (corte.month == nascimento.month && corte.day < nascimento.day)) anos--;
  return anos.clamp(0, 20);
}
