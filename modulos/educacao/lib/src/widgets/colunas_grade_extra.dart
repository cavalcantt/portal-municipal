import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/unidades_demo.dart';
import '../dominio/apoio_aluno.dart';
import '../dominio/evasao.dart';
import '../dominio/pessoas.dart';
import '../dominio/unidades.dart';

String _pct(double v) => '${MotorGradeFuncional.formatarNumeroPtBr(v, decimais: 1)}%';
String _moeda(double v) => 'R\$ ${MotorGradeFuncional.formatarNumeroPtBr(v)}';

/// Colunas da grade de Estoque do Almoxarifado Escolar.
List<ColunaGrade<ItemAlmoxarifado>> colunasAlmoxarifado() => [
      ColunaGrade<ItemAlmoxarifado>(chave: 'codigo', titulo: 'Código', largura: 110, texto: (i) => i.codigo),
      ColunaGrade<ItemAlmoxarifado>(chave: 'nome', titulo: 'Material / Insumo', largura: 245, texto: (i) => i.nome),
      ColunaGrade<ItemAlmoxarifado>(
        chave: 'categoria',
        titulo: 'Categoria',
        largura: 135,
        agrupavel: true,
        texto: (i) => i.categoria,
      ),
      ColunaGrade<ItemAlmoxarifado>(
        chave: 'local',
        titulo: 'Unidade / Local',
        largura: 190,
        agrupavel: true,
        texto: (i) => i.local,
      ),
      ColunaGrade<ItemAlmoxarifado>(
        chave: 'saldo',
        titulo: 'Saldo',
        largura: 100,
        agregacaoPadrao: TipoAgregacao.soma,
        texto: (i) => '${i.saldo}',
        numero: (i) => i.saldo.toDouble(),
      ),
      ColunaGrade<ItemAlmoxarifado>(
        chave: 'minimo',
        titulo: 'Mínimo',
        largura: 100,
        agregacaoPadrao: TipoAgregacao.soma,
        texto: (i) => '${i.minimo}',
        numero: (i) => i.minimo.toDouble(),
      ),
      ColunaGrade<ItemAlmoxarifado>(
        chave: 'maximo',
        titulo: 'Máximo',
        largura: 100,
        agregacaoPadrao: TipoAgregacao.soma,
        visivelInicial: false,
        texto: (i) => '${i.maximo}',
        numero: (i) => i.maximo.toDouble(),
      ),
      ColunaGrade<ItemAlmoxarifado>(
        chave: 'custo',
        titulo: 'Custo Unit.',
        largura: 125,
        agregacaoPadrao: TipoAgregacao.media,
        texto: (i) => _moeda(i.custoUnitario),
        numero: (i) => i.custoUnitario,
        formatarNumero: _moeda,
      ),
      ColunaGrade<ItemAlmoxarifado>(
        chave: 'total',
        titulo: 'Valor Total',
        largura: 135,
        agregacaoPadrao: TipoAgregacao.soma,
        texto: (i) => _moeda(i.saldo * i.custoUnitario),
        numero: (i) => i.saldo * i.custoUnitario,
        formatarNumero: _moeda,
      ),
    ];

const String exemploCsvAlmoxarifado =
    'Codigo;Material;Categoria;Local;Saldo;Minimo;Maximo;Custo Unitario\n'
    'ALM-210;Caderno Brochura Capa Dura 96 fls;Didático;Almoxarifado Central;150;40;300;6,80\n'
    'ALM-211;Sabonete Líquido Galão 5L;Limpeza;Creche São Francisco;24;10;60;28,50';

/// Importa itens CSV/TSV diretamente no [almoxarifadoProvider].
int importarAlmoxarifadoCsv(
  WidgetRef ref,
  List<List<String>> linhas,
  List<String> cabecalhos,
) {
  final atuais = ref.read(almoxarifadoProvider).itens;
  final novos = <ItemAlmoxarifado>[];
  for (var i = 0; i < linhas.length; i++) {
    final l = linhas[i];
    final nome = l.length > 1 ? l[1].trim() : (l.isNotEmpty ? l[0].trim() : '');
    if (nome.isEmpty) continue;
    final cod = (l.isNotEmpty && l[0].trim().isNotEmpty) ? l[0].trim() : 'ALM-${300 + atuais.length + i}';
    final cat = l.length > 2 && l[2].trim().isNotEmpty ? l[2].trim() : 'Geral';
    final loc = l.length > 3 && l[3].trim().isNotEmpty ? l[3].trim() : 'Almoxarifado Central';
    final saldo = (MotorGradeFuncional.parseNumero(l.length > 4 ? l[4] : null) ?? 10).round();
    final min = (MotorGradeFuncional.parseNumero(l.length > 5 ? l[5] : null) ?? 5).round();
    final max = (MotorGradeFuncional.parseNumero(l.length > 6 ? l[6] : null) ?? (saldo * 2).clamp(10, 500)).round();
    final custo = MotorGradeFuncional.parseNumero(l.length > 7 ? l[7] : null) ?? 20.0;

    novos.add(
      ItemAlmoxarifado(
        id: 'a_imp_${atuais.length + i}_${DateTime.now().microsecondsSinceEpoch}',
        codigo: cod,
        nome: nome,
        categoria: cat,
        local: loc,
        saldo: saldo,
        minimo: min,
        maximo: max,
        custoUnitario: custo,
      ),
    );
  }
  ref.read(almoxarifadoProvider.notifier).adicionarItens(novos);
  return novos.length;
}

/// Colunas da grade de Patrimônio Tombado (NFC / QR).
List<ColunaGrade<BemPatrimonial>> colunasPatrimonio() => [
      ColunaGrade<BemPatrimonial>(chave: 'tombo', titulo: 'Tombo', largura: 120, texto: (b) => b.tombo),
      ColunaGrade<BemPatrimonial>(chave: 'descricao', titulo: 'Bem Patrimonial', largura: 245, texto: (b) => b.descricao),
      ColunaGrade<BemPatrimonial>(
        chave: 'escola',
        titulo: 'Unidade Escolar',
        largura: 195,
        agrupavel: true,
        texto: (b) => b.escolaNome,
      ),
      ColunaGrade<BemPatrimonial>(chave: 'sala', titulo: 'Sala / Ambiente', largura: 155, texto: (b) => b.sala),
      ColunaGrade<BemPatrimonial>(chave: 'responsavel', titulo: 'Responsável', largura: 175, texto: (b) => b.responsavel),
      ColunaGrade<BemPatrimonial>(
        chave: 'estado',
        titulo: 'Estado',
        largura: 165,
        agrupavel: true,
        texto: (b) => b.estado,
      ),
      ColunaGrade<BemPatrimonial>(
        chave: 'nfc',
        titulo: 'Etiqueta NFC',
        largura: 115,
        agrupavel: true,
        texto: (b) => b.possuiNfc ? 'NFC Ativa' : 'QR Code',
      ),
    ];

/// Colunas da grade de Professores e Lotação.
List<ColunaGrade<ProfessorServidor>> colunasProfessores() => [
      ColunaGrade<ProfessorServidor>(chave: 'codigo', titulo: 'Matrícula', largura: 110, texto: (s) => s.codigo),
      ColunaGrade<ProfessorServidor>(chave: 'nome', titulo: 'Servidor', largura: 225, texto: (s) => s.nome),
      ColunaGrade<ProfessorServidor>(chave: 'cargo', titulo: 'Cargo / Disciplina', largura: 195, texto: (s) => '${s.cargo} · ${s.disciplina}'),
      ColunaGrade<ProfessorServidor>(
        chave: 'vinculo',
        titulo: 'Vínculo',
        largura: 145,
        agrupavel: true,
        texto: (s) => s.vinculo.rotulo,
      ),
      ColunaGrade<ProfessorServidor>(
        chave: 'escola',
        titulo: 'Escola',
        largura: 215,
        agrupavel: true,
        texto: (s) => s.escolaNome,
      ),
      ColunaGrade<ProfessorServidor>(
        chave: 'contratada',
        titulo: 'Contratada (h)',
        largura: 130,
        agregacaoPadrao: TipoAgregacao.soma,
        texto: (s) => '${s.cargaContratada}h',
        numero: (s) => s.cargaContratada.toDouble(),
      ),
      ColunaGrade<ProfessorServidor>(
        chave: 'alocada',
        titulo: 'Alocada (h)',
        largura: 120,
        agregacaoPadrao: TipoAgregacao.soma,
        texto: (s) => '${s.cargaAlocada}h',
        numero: (s) => s.cargaAlocada.toDouble(),
      ),
      ColunaGrade<ProfessorServidor>(
        chave: 'livres',
        titulo: 'Livres (h)',
        largura: 115,
        agregacaoPadrao: TipoAgregacao.soma,
        texto: (s) => '${s.horasDisponiveis}h',
        numero: (s) => s.horasDisponiveis.toDouble(),
      ),
      ColunaGrade<ProfessorServidor>(
        chave: 'pontuacao',
        titulo: 'Pontuação',
        largura: 115,
        agregacaoPadrao: TipoAgregacao.media,
        texto: (s) => Formato.decimal(s.pontuacao),
        numero: (s) => s.pontuacao,
      ),
    ];

/// Colunas da grade de Risco de Evasão Escolar.
List<ColunaGrade<RiscoAluno>> colunasRiscoEvasao() => [
      ColunaGrade<RiscoAluno>(chave: 'codigo', titulo: 'RA', largura: 105, texto: (r) => r.aluno.codigo),
      ColunaGrade<RiscoAluno>(chave: 'aluno', titulo: 'Aluno', largura: 215, texto: (r) => r.aluno.nome),
      ColunaGrade<RiscoAluno>(
        chave: 'escola',
        titulo: 'Escola',
        largura: 215,
        agrupavel: true,
        texto: (r) => r.escola.nome,
      ),
      ColunaGrade<RiscoAluno>(
        chave: 'turma',
        titulo: 'Turma',
        largura: 130,
        agrupavel: true,
        texto: (r) => r.turma.nome,
      ),
      ColunaGrade<RiscoAluno>(
        chave: 'nivel',
        titulo: 'Nível de Risco',
        largura: 130,
        agrupavel: true,
        texto: (r) => r.nivel.rotulo,
      ),
      ColunaGrade<RiscoAluno>(
        chave: 'pontuacao',
        titulo: 'Risco (pts)',
        largura: 115,
        agregacaoPadrao: TipoAgregacao.media,
        texto: (r) => '${r.pontuacao}',
        numero: (r) => r.pontuacao.toDouble(),
      ),
      ColunaGrade<RiscoAluno>(
        chave: 'frequencia',
        titulo: 'Frequência (%)',
        largura: 135,
        agregacaoPadrao: TipoAgregacao.media,
        texto: (r) => Formato.porcento(r.aluno.frequencia),
        numero: (r) => r.aluno.frequencia * 100.0,
        formatarNumero: _pct,
      ),
      ColunaGrade<RiscoAluno>(
        chave: 'faltas',
        titulo: 'Faltas Seguidas',
        largura: 135,
        agregacaoPadrao: TipoAgregacao.soma,
        texto: (r) => '${r.faltasConsecutivas}',
        numero: (r) => r.faltasConsecutivas.toDouble(),
      ),
      ColunaGrade<RiscoAluno>(
        chave: 'buscaAtiva',
        titulo: 'Busca Ativa',
        largura: 165,
        agrupavel: true,
        texto: (r) => r.statusBuscaAtiva.rotulo,
      ),
    ];

/// Colunas da grade de Estoque de Merenda PNAE.
List<ColunaGrade<ItemEstoqueMerenda>> colunasMerenda() => [
      ColunaGrade<ItemEstoqueMerenda>(chave: 'codigo', titulo: 'Código', largura: 110, texto: (e) => e.codigo),
      ColunaGrade<ItemEstoqueMerenda>(chave: 'nome', titulo: 'Alimento / Insumo', largura: 235, texto: (e) => e.nome),
      ColunaGrade<ItemEstoqueMerenda>(
        chave: 'escola',
        titulo: 'Unidade Escolar',
        largura: 195,
        agrupavel: true,
        texto: (e) => e.escolaNome,
      ),
      ColunaGrade<ItemEstoqueMerenda>(chave: 'lote', titulo: 'Lote', largura: 105, texto: (e) => e.lote),
      ColunaGrade<ItemEstoqueMerenda>(
        chave: 'saldo',
        titulo: 'Saldo',
        largura: 105,
        agregacaoPadrao: TipoAgregacao.soma,
        texto: (e) => '${e.saldo.toInt()} ${e.unidade}',
        numero: (e) => e.saldo,
      ),
      ColunaGrade<ItemEstoqueMerenda>(
        chave: 'minimo',
        titulo: 'Mínimo',
        largura: 105,
        agregacaoPadrao: TipoAgregacao.soma,
        texto: (e) => '${e.minimo.toInt()} ${e.unidade}',
        numero: (e) => e.minimo,
      ),
      ColunaGrade<ItemEstoqueMerenda>(
        chave: 'maximo',
        titulo: 'Máximo',
        largura: 105,
        agregacaoPadrao: TipoAgregacao.soma,
        visivelInicial: false,
        texto: (e) => '${e.maximo.toInt()} ${e.unidade}',
        numero: (e) => e.maximo,
      ),
      ColunaGrade<ItemEstoqueMerenda>(
        chave: 'validade',
        titulo: 'Validade (dias)',
        largura: 135,
        agregacaoPadrao: TipoAgregacao.minimo,
        texto: (e) => '${e.validadeDias} dias',
        numero: (e) => e.validadeDias.toDouble(),
      ),
    ];

/// Colunas da grade de Avaliações de Qualidade dos Serviços.
List<ColunaGrade<AvaliacaoQualidadeServico>> colunasQualidade() => [
      ColunaGrade<AvaliacaoQualidadeServico>(
        chave: 'servico',
        titulo: 'Serviço',
        largura: 165,
        agrupavel: true,
        texto: (q) => q.servico,
      ),
      ColunaGrade<AvaliacaoQualidadeServico>(
        chave: 'escola',
        titulo: 'Unidade Escolar',
        largura: 215,
        agrupavel: true,
        texto: (q) => q.escolaNome,
      ),
      ColunaGrade<AvaliacaoQualidadeServico>(chave: 'avaliador', titulo: 'Avaliador', largura: 170, texto: (q) => q.avaliador),
      ColunaGrade<AvaliacaoQualidadeServico>(
        chave: 'nota',
        titulo: 'Nota (★)',
        largura: 105,
        agregacaoPadrao: TipoAgregacao.media,
        texto: (q) => Formato.decimal(q.nota),
        numero: (q) => q.nota,
      ),
      ColunaGrade<AvaliacaoQualidadeServico>(chave: 'data', titulo: 'Data', largura: 115, texto: (q) => Formato.data(q.data)),
      ColunaGrade<AvaliacaoQualidadeServico>(chave: 'comentario', titulo: 'Comentário', largura: 270, texto: (q) => q.comentario),
    ];
