import 'dart:math';

import '../dominio/modelos.dart';
import '../dominio/rede.dart';

/// Rede de demonstração com escolas reais de Auriflama (SP). Os alunos são
/// gerados com sorteio de semente fixa: a mesma rede em toda execução.
RedeEducacao redeDemonstracao(DateTime hoje) {
  final sorteio = Random(2026);
  final escolas = _escolas;
  final turmas = <Turma>[];
  final alunos = <Aluno>[];
  var n = 0;

  for (final e in escolas) {
    final modelos = switch (e.tipo) {
      TipoEscola.creche => const [('Berçário I', 0, 12), ('Berçário II', 1, 14), ('Maternal I', 2, 16), ('Maternal II', 3, 18)],
      TipoEscola.emei => const [('Pré I', 4, 22), ('Pré II', 5, 22)],
      TipoEscola.emeb => const [('1º ano', 6, 25), ('2º ano', 7, 25), ('3º ano', 8, 25), ('4º ano', 9, 27), ('5º ano', 10, 27)],
    };
    for (final (nomeTurma, idade, vagas) in modelos) {
      final letras = e.tipo == TipoEscola.emeb ? const ['A', 'B'] : const ['A'];
      for (final letra in letras) {
        final turma = Turma(
          id: '${e.id}-${turmas.length}',
          escolaId: e.id,
          nome: '$nomeTurma $letra',
          turno: e.tipo == TipoEscola.creche
              ? Turno.integral
              : (letra == 'A' ? Turno.manha : Turno.tarde),
          vagas: vagas,
          professor: _professoras[sorteio.nextInt(_professoras.length)],
          idadeMinima: idade,
        );
        turmas.add(turma);
        // ocupação entre 82% e 100%; algumas creches lotadas (gera fila)
        final ocupadas = e.tipo == TipoEscola.creche && sorteio.nextBool()
            ? vagas
            : (vagas * (.82 + sorteio.nextDouble() * .18)).round();
        for (var i = 0; i < ocupadas; i++) {
          n++;
          alunos.add(_aluno(sorteio, n, e, turma, idade, hoje));
        }
      }
    }
  }
  return RedeEducacao(escolas: escolas, turmas: turmas, alunos: alunos, hoje: hoje);
}

Aluno _aluno(Random s, int n, Escola e, Turma t, int idade, DateTime hoje) {
  final nascimento = DateTime(hoje.year - idade - 1, 4 + s.nextInt(9), 1 + s.nextInt(28));
  // ~7% infrequentes; o resto entre 86% e 99%
  final base = s.nextDouble() < .07 ? .52 + s.nextDouble() * .2 : .86 + s.nextDouble() * .13;
  // cada escola tem o seu jeito: umas com mais faltas que outras
  final frequencia = (base + (_ajusteFrequencia[e.id] ?? 0)).clamp(.3, .995).toDouble();
  final fundamental = e.tipo == TipoEscola.emeb;
  Inclusao? inclusao;
  // diagnóstico costuma vir a partir dos 2 anos
  if (idade >= 2 && s.nextDouble() < .05) {
    final condicao = s.nextDouble() < .55
        ? Condicao.tea
        : Condicao.values[1 + s.nextInt(Condicao.values.length - 1)];
    final temPei = s.nextDouble() < .78;
    inclusao = Inclusao(
      condicao: condicao,
      temLaudo: s.nextDouble() < .85,
      temPei: temPei,
      evolucaoPei: temPei ? .25 + s.nextDouble() * .65 : 0,
      ptiSaude: s.nextDouble() < .6 ? _ptis[s.nextInt(_ptis.length)] : null,
      profissionalApoio: condicao == Condicao.tea && s.nextBool(),
      aee: s.nextDouble() < .55,
    );
  }
  final sobrenome = _sobrenomes[s.nextInt(_sobrenomes.length)];
  return Aluno(
    id: 'a$n',
    nome: '${_nomes[s.nextInt(_nomes.length)]} ${_sobrenomes[s.nextInt(_sobrenomes.length)]} $sobrenome',
    nascimento: nascimento,
    escolaId: e.id,
    turmaId: t.id,
    responsavel: '${_responsaveis[s.nextInt(_responsaveis.length)]} $sobrenome',
    frequencia: frequencia,
    media: fundamental ? (5.2 + s.nextDouble() * 4.6) : null,
    inclusao: inclusao,
    transporte: s.nextDouble() < .17,
    bolsaFamilia: s.nextDouble() < .31,
  );
}

/// Fila da creche (pedidos de vaga) de exemplo.
List<PedidoVaga> filaDemonstracao(DateTime hoje) {
  final s = Random(7);
  final bairros = {for (final e in _escolas) e.bairro}.toList();
  return [
    for (var i = 0; i < 26; i++)
      PedidoVaga(
        id: 'p$i',
        crianca: '${_nomes[s.nextInt(_nomes.length)]} ${_sobrenomes[s.nextInt(_sobrenomes.length)]}',
        nascimento: DateTime(hoje.year - 1 - s.nextInt(4), 1 + s.nextInt(12), 1 + s.nextInt(27)),
        bairro: bairros[s.nextInt(bairros.length)],
        responsavel: '${_responsaveis[s.nextInt(_responsaveis.length)]} ${_sobrenomes[s.nextInt(_sobrenomes.length)]}',
        pedidoEm: hoje.subtract(Duration(days: 3 + s.nextInt(120))),
        prioridade: s.nextDouble() < .22 ? _prioridades[s.nextInt(_prioridades.length)] : null,
      ),
  ];
}

const _escolas = [
  Escola(id: 'e1', nome: 'EMEF Prof.ª Clara Carvalho Ferreira', tipo: TipoEscola.emeb, bairro: 'Centro', diretor: 'Márcia Regina Lopes', telefone: '(17) 3482-1120'),
  Escola(id: 'e2', nome: 'EMEF Dona Conceição de Oliveira Moreira', tipo: TipoEscola.emeb, bairro: 'Bairro Bom Jesus', diretor: 'Luciana Ferraz', telefone: '(17) 3482-1131'),
  Escola(id: 'e3', nome: 'EMEIF Prof.ª Marli Nilcea Molina Benetoli', tipo: TipoEscola.emeb, bairro: 'Jardim Paulista', diretor: 'Paulo Henrique Sato', telefone: '(17) 3482-1142'),
  Escola(id: 'e4', nome: 'EMEB Prof. Miguel da Silva Campos', tipo: TipoEscola.emeb, bairro: 'Residencial João José de Paula', diretor: 'Adriana Moretti', telefone: '(17) 3482-1153'),
  Escola(id: 'e5', nome: 'EMEI Prof.ª Maria Olívia Faga Truffa', tipo: TipoEscola.emei, bairro: 'Centro', diretor: 'Renata Okada', telefone: '(17) 3482-1164'),
  Escola(id: 'e6', nome: 'EMEI Monteiro Lobato', tipo: TipoEscola.emei, bairro: 'Bairro Bom Jesus', diretor: 'Cláudia Bertoni', telefone: '(17) 3482-1175'),
  Escola(id: 'e7', nome: 'Creche Municipal São Francisco', tipo: TipoEscola.creche, bairro: 'Jardim Paulista', diretor: 'Tatiane Mendes', telefone: '(17) 3482-1186'),
  Escola(id: 'e8', nome: 'Creche Municipal Dona Maria José', tipo: TipoEscola.creche, bairro: 'Residencial João José de Paula', diretor: 'Sônia Aparecida Reis', telefone: '(17) 3482-1197'),
  Escola(id: 'e9', nome: 'Creche Municipal Centro', tipo: TipoEscola.creche, bairro: 'Centro', diretor: 'Elaine Cristina Prado', telefone: '(17) 3482-1208'),
  Escola(id: 'e10', nome: 'Creche Municipal Bom Jesus', tipo: TipoEscola.creche, bairro: 'Bairro Bom Jesus', diretor: 'Fabiana Rocha', telefone: '(17) 3482-1219'),
];

const _ajusteFrequencia = {'e3': -.07, 'e8': -.11, 'e5': -.03, 'e2': .02, 'e10': .03, 'e4': -.015};

const _nomes = ['Miguel', 'Arthur', 'Helena', 'Alice', 'Laura', 'Heitor', 'Théo', 'Valentina', 'Davi', 'Gael', 'Manuela', 'Sophia', 'Bernardo', 'Lorena', 'Pedro', 'Isabella', 'Lucas', 'Cecília', 'Samuel', 'Maria Clara', 'Benício', 'Lívia', 'Rafael', 'Antonella', 'Enzo', 'Beatriz', 'Gabriel', 'Mariana', 'Noah', 'Yasmin', 'Joaquim', 'Luna'];
const _sobrenomes = ['Silva', 'Santos', 'Oliveira', 'Souza', 'Lima', 'Pereira', 'Ferreira', 'Almeida', 'Costa', 'Rodrigues', 'Martins', 'Carvalho', 'Gomes', 'Ribeiro', 'Barbosa', 'Rocha', 'Moreira', 'Nascimento', 'Araújo', 'Cardoso'];
const _responsaveis = ['Ana', 'Juliana', 'Fernanda', 'Patrícia', 'Camila', 'Aline', 'Carlos', 'Marcos', 'Renata', 'Vanessa', 'José', 'Daniela'];
const _professoras = ['Profª Camila Rocha', 'Profª Maria Souza', 'Profª Daniela Pires', 'Prof. Rodrigo Alves', 'Profª Karina Lopes', 'Profª Bianca Teixeira', 'Profª Simone Duarte', 'Prof. André Mota'];
const _ptis = ['Fono · UBS Centro', 'TO · Clínica Cinic', 'Psicologia · CAPS Infantil', 'Fono · Clínica Cinic', 'TO · APAE Auriflama'];
const _prioridades = ['Mãe trabalhadora', 'Medida protetiva', 'Criança com deficiência', 'Família no CadÚnico'];
