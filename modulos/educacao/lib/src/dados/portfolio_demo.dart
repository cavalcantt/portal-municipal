import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';

import '../dominio/portfolio.dart';

/// Gera registros ilustrativos do Portfólio Infantil com semente fixa.
List<RegistroPortfolio> portfolioDemonstracao(DateTime hoje) {
  final rng = Random(18);
  const criancas = [
    ('Sofia Andrade Lima', 'Creche Dona Emília', 'Berçário II A'),
    ('Bernardo Costa Nogueira', 'Creche Dona Emília', 'Maternal I B'),
    ('Helena Ribeiro Souza', 'EMEI Profª Maria Cecília', 'Pré I A'),
    ('Davi Lucca Ferraz', 'EMEI Profª Maria Cecília', 'Pré II B'),
    ('Laura Beatriz Gomes', 'Creche Irmã Dulce', 'Maternal II A'),
    ('Pedro Henrique Alves', 'EMEI Monteiro Lobato', 'Pré II A'),
  ];
  const atividades = [
    (
      CampoExperienciaBncc.tracosSons,
      'Pintura com tintas naturais de urucum e beterraba',
      'Exploração tátil e mistura de cores sobre papel pardo no pátio aberto, reconhecendo texturas e contrastes.',
      'EI02TS02 · Utilizar materiais variados para manipular e explorar cores e texturas.',
      'Artista Curioso',
    ),
    (
      CampoExperienciaBncc.corpoGestos,
      'Circuito psicomotor de equilíbrio no jardim',
      'A criança percorreu túneis, bambolês e cordas demonstrando confiança, coordenação ampla e cooperação.',
      'EI03CG02 · Demonstrar controle e adequação do uso de seu corpo em brincadeiras.',
      'Explorador Ágil',
    ),
    (
      CampoExperienciaBncc.escutaFala,
      'Roda de reconto: O Quati e a Árvore das Palavras',
      'Participou ativamente da contação de história com fantoches, ampliando vocabulário e sequência narrativa.',
      'EI03EF04 · Recontar histórias ouvidas com criação de novos desfechos.',
      'Contador de Histórias',
    ),
    (
      CampoExperienciaBncc.euOutroNos,
      'Cuidado coletivo da horta de temperos da creche',
      'Compartilhou regadores com os colegas, observou brotos de manjericão e combinou regras de cuidado.',
      'EI02EO01 · Demonstrar atitudes de cuidado e solidariedade na interação com crianças.',
      'Amigo da Turma',
    ),
    (
      CampoExperienciaBncc.espacosTempos,
      'Classificação de folhas e sementes por tamanho',
      'Organizou folhas secas do pátio do menor para o maior e contou quantas sementes cabiam em cada pote.',
      'EI03ET05 · Classificar objetos e figuras de acordo com suas semelhanças e diferenças.',
      'Pequeno Cientista',
    ),
  ];
  const professoras = ['Profª Camila Tavares', 'Profª Juliana Prado', 'Profª Vanessa Moraes', 'Profª Elaine Siqueira'];

  return [
    for (var i = 0; i < 18; i++)
      () {
        final (nome, escola, turma) = criancas[i % criancas.length];
        final (campo, titulo, relato, hab, medalha) = atividades[(i + rng.nextInt(2)) % atividades.length];
        return RegistroPortfolio(
          id: 'port-$i',
          codigo: 'PORT-${(i + 101).toString().padLeft(3, '0')}',
          alunoId: 'al-$i',
          alunoNome: nome,
          escolaNome: escola,
          turmaNome: turma,
          campo: campo,
          titulo: titulo,
          relato: relato,
          habilidadeBncc: hab,
          data: hoje.subtract(Duration(days: i * 2 + rng.nextInt(3))),
          professor: professoras[i % professoras.length],
          medalha: medalha,
          compartilhadoFamilia: i % 3 != 0,
        );
      }(),
  ];
}

final portfolioProvider = NotifierProvider<PortfolioNotifier, List<RegistroPortfolio>>(PortfolioNotifier.new);

class PortfolioNotifier extends Notifier<List<RegistroPortfolio>> {
  @override
  List<RegistroPortfolio> build() => portfolioDemonstracao(ref.watch(hojeProvider));

  void adicionar(RegistroPortfolio registro) => state = [registro, ...state];

  void alternarCompartilhamento(String id) {
    state = [
      for (final r in state)
        if (r.id == id) r.copyWith(compartilhadoFamilia: !r.compartilhadoFamilia) else r,
    ];
  }
}
