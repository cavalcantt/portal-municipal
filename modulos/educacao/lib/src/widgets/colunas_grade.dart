import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/modelos.dart';
import '../dominio/rede.dart';

String _pct(double v) => '${MotorGradeFuncional.formatarNumeroPtBr(v, decimais: 1)}%';

/// Definições de colunas da grade para Alunos.
List<ColunaGrade<Aluno>> colunasAlunos(RedeEducacao rede) => [
      ColunaGrade<Aluno>(chave: 'codigo', titulo: 'RA / Código', largura: 115, texto: (a) => a.codigo),
      ColunaGrade<Aluno>(chave: 'nome', titulo: 'Aluno', largura: 220, texto: (a) => a.nome),
      ColunaGrade<Aluno>(
        chave: 'escola',
        titulo: 'Escola',
        largura: 215,
        agrupavel: true,
        texto: (a) => rede.escola(a.escolaId).nome,
      ),
      ColunaGrade<Aluno>(
        chave: 'turma',
        titulo: 'Turma',
        largura: 135,
        agrupavel: true,
        texto: (a) => rede.turma(a.turmaId).nome,
      ),
      ColunaGrade<Aluno>(chave: 'responsavel', titulo: 'Responsável', largura: 190, texto: (a) => a.responsavel),
      ColunaGrade<Aluno>(
        chave: 'frequencia',
        titulo: 'Frequência (%)',
        largura: 135,
        agregacaoPadrao: TipoAgregacao.media,
        texto: (a) => Formato.porcento(a.frequencia),
        numero: (a) => a.frequencia * 100.0,
        formatarNumero: _pct,
      ),
      ColunaGrade<Aluno>(
        chave: 'media',
        titulo: 'Média',
        largura: 105,
        agregacaoPadrao: TipoAgregacao.media,
        texto: (a) => a.media == null ? '—' : Formato.decimal(a.media!),
        numero: (a) => a.media,
        formatarNumero: (v) => MotorGradeFuncional.formatarNumeroPtBr(v, decimais: 1),
      ),
      ColunaGrade<Aluno>(
        chave: 'beneficios',
        titulo: 'Benefícios / Apoio',
        largura: 185,
        agrupavel: true,
        texto: (a) => [
          if (a.inclusao != null) a.inclusao!.condicao.rotulo,
          if (a.bolsaFamilia) 'Bolsa Família',
          if (a.transporte) 'Transporte',
          if (a.inclusao == null && !a.bolsaFamilia && !a.transporte) 'Regular',
        ].join(' · '),
      ),
    ];

const String exemploCsvAlunos =
    'Aluno;Responsavel;Escola;Frequencia;Media;Bolsa Familia;Transporte\n'
    'Heitor Augusto Martins;Fernanda Martins;EMEF Prof.ª Clara Carvalho Ferreira;94,5;8,4;Não;Sim\n'
    'Beatriz Lima Nogueira;Paulo Renato Nogueira;EMEIF Marli Benetoli;89,0;7,6;Sim;Não';

/// Converte linhas CSV/TSV e adiciona novos alunos no [redeProvider].
int importarAlunosCsv(
  WidgetRef ref,
  RedeEducacao rede,
  List<List<String>> linhas,
  List<String> cabecalhos,
) {
  final idxNome = _acharColuna(cabecalhos, ['aluno', 'nome', 'estudante'], 0);
  final idxResp = _acharColuna(cabecalhos, ['responsavel', 'mae', 'pai'], 1);
  final idxEscola = _acharColuna(cabecalhos, ['escola', 'unidade'], 2);
  final idxFreq = _acharColuna(cabecalhos, ['frequencia', 'presenca'], 3);
  final idxMedia = _acharColuna(cabecalhos, ['media', 'nota'], 4);
  final idxBolsa = _acharColuna(cabecalhos, ['bolsa'], 5);
  final idxTransp = _acharColuna(cabecalhos, ['transporte'], 6);

  var inseridos = 0;
  final notifier = ref.read(redeProvider.notifier);
  final baseId = DateTime.now().millisecondsSinceEpoch;

  for (var i = 0; i < linhas.length; i++) {
    final l = linhas[i];
    final nome = _valor(l, idxNome);
    if (nome.isEmpty) continue;
    final escolaTxt = MotorGradeFuncional.normalizarTexto(_valor(l, idxEscola));
    final escola = rede.escolas.firstWhere(
      (e) => escolaTxt.isNotEmpty && MotorGradeFuncional.normalizarTexto(e.nome).contains(escolaTxt),
      orElse: () => rede.escolas.first,
    );
    final turma = rede.turmasDa(escola.id).isNotEmpty ? rede.turmasDa(escola.id).first : rede.turmas.first;
    final rawFreq = MotorGradeFuncional.parseNumero(_valor(l, idxFreq)) ?? 92.0;
    final freq = (rawFreq > 1.0 ? rawFreq / 100.0 : rawFreq).clamp(0.0, 1.0);
    final media = MotorGradeFuncional.parseNumero(_valor(l, idxMedia));
    final bolsa = MotorGradeFuncional.normalizarTexto(_valor(l, idxBolsa)) == 'sim';
    final transp = MotorGradeFuncional.normalizarTexto(_valor(l, idxTransp)) == 'sim';

    notifier.adicionarAluno(
      Aluno(
        id: 'a${900 + rede.alunos.length + i}_$baseId'.substring(0, 8),
        nome: nome,
        nascimento: DateTime(2016, 5, 10),
        escolaId: escola.id,
        turmaId: turma.id,
        responsavel: _valor(l, idxResp).isEmpty ? 'Responsável não informado' : _valor(l, idxResp),
        frequencia: freq,
        media: media?.clamp(0.0, 10.0),
        bolsaFamilia: bolsa,
        transporte: transp,
      ),
    );
    inseridos++;
  }
  return inseridos;
}

/// Definições de colunas da grade para Unidades Escolares.
List<ColunaGrade<Escola>> colunasEscolas(RedeEducacao rede) => [
      ColunaGrade<Escola>(chave: 'codigo', titulo: 'Código', largura: 110, texto: (e) => e.codigo),
      ColunaGrade<Escola>(chave: 'nome', titulo: 'Unidade Escolar', largura: 245, texto: (e) => e.nome),
      ColunaGrade<Escola>(
        chave: 'tipo',
        titulo: 'Tipo',
        largura: 95,
        agrupavel: true,
        texto: (e) => e.tipo.sigla,
      ),
      ColunaGrade<Escola>(
        chave: 'bairro',
        titulo: 'Bairro',
        largura: 165,
        agrupavel: true,
        texto: (e) => e.bairro,
      ),
      ColunaGrade<Escola>(chave: 'diretor', titulo: 'Direção', largura: 185, texto: (e) => e.diretor),
      ColunaGrade<Escola>(
        chave: 'capacidade',
        titulo: 'Capacidade',
        largura: 120,
        agregacaoPadrao: TipoAgregacao.soma,
        texto: (e) => '${rede.vagasDa(e.id)}',
        numero: (e) => rede.vagasDa(e.id).toDouble(),
      ),
      ColunaGrade<Escola>(
        chave: 'matriculados',
        titulo: 'Matriculados',
        largura: 125,
        agregacaoPadrao: TipoAgregacao.soma,
        texto: (e) => '${rede.alunosDa(e.id).length}',
        numero: (e) => rede.alunosDa(e.id).length.toDouble(),
      ),
      ColunaGrade<Escola>(
        chave: 'livres',
        titulo: 'Vagas Livres',
        largura: 120,
        agregacaoPadrao: TipoAgregacao.soma,
        texto: (e) => '${(rede.vagasDa(e.id) - rede.alunosDa(e.id).length).clamp(0, 9999)}',
        numero: (e) => (rede.vagasDa(e.id) - rede.alunosDa(e.id).length).clamp(0, 9999).toDouble(),
      ),
      ColunaGrade<Escola>(
        chave: 'ocupacao',
        titulo: 'Ocupação (%)',
        largura: 125,
        agregacaoPadrao: TipoAgregacao.media,
        texto: (e) => Formato.porcento(rede.ocupacaoDa(e.id)),
        numero: (e) => rede.ocupacaoDa(e.id) * 100.0,
        formatarNumero: _pct,
      ),
      ColunaGrade<Escola>(chave: 'telefone', titulo: 'Telefone', largura: 135, visivelInicial: false, texto: (e) => e.telefone),
    ];

/// Definições de colunas da grade para Fila de Vagas.
List<ColunaGrade<PedidoVaga>> colunasVagas(RedeEducacao rede, DateTime hoje) => [
      ColunaGrade<PedidoVaga>(chave: 'codigo', titulo: 'Protocolo', largura: 115, texto: (p) => p.codigo),
      ColunaGrade<PedidoVaga>(chave: 'crianca', titulo: 'Criança', largura: 210, texto: (p) => p.crianca),
      ColunaGrade<PedidoVaga>(chave: 'responsavel', titulo: 'Responsável', largura: 185, texto: (p) => p.responsavel),
      ColunaGrade<PedidoVaga>(
        chave: 'bairro',
        titulo: 'Bairro',
        largura: 165,
        agrupavel: true,
        texto: (p) => p.bairro,
      ),
      ColunaGrade<PedidoVaga>(
        chave: 'prioridade',
        titulo: 'Prioridade',
        largura: 160,
        agrupavel: true,
        texto: (p) => p.prioridade ?? 'Fila comum',
      ),
      ColunaGrade<PedidoVaga>(
        chave: 'situacao',
        titulo: 'Situação',
        largura: 145,
        agrupavel: true,
        texto: (p) => p.situacao.rotulo,
      ),
      ColunaGrade<PedidoVaga>(
        chave: 'dias',
        titulo: 'Dias na Fila',
        largura: 125,
        agregacaoPadrao: TipoAgregacao.media,
        texto: (p) => '${hoje.difference(p.pedidoEm).inDays} d',
        numero: (p) => hoje.difference(p.pedidoEm).inDays.toDouble(),
        formatarNumero: (v) => '${MotorGradeFuncional.formatarNumeroPtBr(v, decimais: 0)} d',
      ),
      ColunaGrade<PedidoVaga>(chave: 'data', titulo: 'Data Pedido', largura: 120, texto: (p) => Formato.data(p.pedidoEm)),
    ];

const String exemploCsvVagas =
    'Crianca;Responsavel;Bairro;Prioridade\n'
    'Lorena Dias Alves;Patrícia Dias Alves;Centro;Mãe trabalhadora\n'
    'Murilo Santos Silva;Lucas Rafael Silva;Bairro Bom Jesus;';

/// Converte linhas CSV/TSV e adiciona pedidos à [filaVagasProvider].
int importarVagasCsv(
  WidgetRef ref,
  DateTime hoje,
  List<List<String>> linhas,
  List<String> cabecalhos,
) {
  final idxCrianca = _acharColuna(cabecalhos, ['crianca', 'nome', 'aluno'], 0);
  final idxResp = _acharColuna(cabecalhos, ['responsavel', 'mae', 'pai'], 1);
  final idxBairro = _acharColuna(cabecalhos, ['bairro', 'regiao'], 2);
  final idxPrio = _acharColuna(cabecalhos, ['prioridade', 'criterio'], 3);

  final notifier = ref.read(filaVagasProvider.notifier);
  final atual = ref.read(filaVagasProvider).length;
  var inseridos = 0;

  for (var i = 0; i < linhas.length; i++) {
    final l = linhas[i];
    final crianca = _valor(l, idxCrianca);
    if (crianca.isEmpty) continue;
    final prio = _valor(l, idxPrio);
    notifier.adicionar(
      PedidoVaga(
        id: 'p${100 + atual + i}',
        crianca: crianca,
        nascimento: hoje.subtract(const Duration(days: 900)),
        bairro: _valor(l, idxBairro).isEmpty ? 'Centro' : _valor(l, idxBairro),
        responsavel: _valor(l, idxResp).isEmpty ? 'Responsável' : _valor(l, idxResp),
        pedidoEm: hoje,
        prioridade: prio.isEmpty || MotorGradeFuncional.normalizarTexto(prio) == 'fila comum' ? null : prio,
      ),
    );
    inseridos++;
  }
  return inseridos;
}

/// Definições de colunas da grade para Rendimento e Histórico Escolar.
List<ColunaGrade<Aluno>> colunasRendimento(RedeEducacao rede) => [
      ColunaGrade<Aluno>(chave: 'codigo', titulo: 'RA', largura: 105, texto: (a) => a.codigo),
      ColunaGrade<Aluno>(chave: 'nome', titulo: 'Aluno', largura: 220, texto: (a) => a.nome),
      ColunaGrade<Aluno>(
        chave: 'turma',
        titulo: 'Turma',
        largura: 135,
        agrupavel: true,
        texto: (a) => rede.turma(a.turmaId).nome,
      ),
      ColunaGrade<Aluno>(
        chave: 'escola',
        titulo: 'Escola',
        largura: 215,
        agrupavel: true,
        texto: (a) => rede.escola(a.escolaId).nome,
      ),
      ColunaGrade<Aluno>(
        chave: 'media',
        titulo: 'Média',
        largura: 105,
        agregacaoPadrao: TipoAgregacao.media,
        texto: (a) => a.media == null ? '—' : Formato.decimal(a.media!),
        numero: (a) => a.media,
        formatarNumero: (v) => MotorGradeFuncional.formatarNumeroPtBr(v, decimais: 1),
      ),
      ColunaGrade<Aluno>(
        chave: 'frequencia',
        titulo: 'Frequência (%)',
        largura: 135,
        agregacaoPadrao: TipoAgregacao.media,
        texto: (a) => Formato.porcento(a.frequencia),
        numero: (a) => a.frequencia * 100.0,
        formatarNumero: _pct,
      ),
      ColunaGrade<Aluno>(
        chave: 'situacao',
        titulo: 'Situação',
        largura: 155,
        agrupavel: true,
        texto: (a) => (a.media != null && a.media! >= 6.0 && a.frequencia >= .75)
            ? 'Aprovado / Regular'
            : 'Em recuperação',
      ),
    ];

int _acharColuna(List<String> cabecalhos, List<String> chaves, int padrao) {
  for (var i = 0; i < cabecalhos.length; i++) {
    final norm = MotorGradeFuncional.normalizarTexto(cabecalhos[i]);
    if (chaves.any((c) => norm.contains(c))) return i;
  }
  return padrao;
}

String _valor(List<String> linha, int idx) => idx < linha.length ? linha[idx].trim() : '';
