import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../dominio/atividades_rede.dart';

final atividadesRedeProvider =
    NotifierProvider<AtividadesRedeNotifier, List<AtividadeBiblioteca>>(
  AtividadesRedeNotifier.new,
);

/// Biblioteca única da rede municipal lida pelo Portal, App do Professor e EducaIn Família.
class AtividadesRedeNotifier extends Notifier<List<AtividadeBiblioteca>> {
  @override
  List<AtividadeBiblioteca> build() => const [
        AtividadeBiblioteca(
          id: 'at-1',
          titulo: 'Prancha visual: pedir ajuda e escolher atividade',
          area: AreaAtividade.comunicacao,
          faixaEtaria: '4 a 9 anos',
          duracaoMinutos: 15,
          objetivo: 'Estimular pedidos funcionais com apoio visual em sala e em casa.',
          passos: [
            'Apresentar os 4 cartões com figuras simples na mesa.',
            'Aguardar 5 segundos para a criança apontar ou entregar o cartão.',
            'Atender imediatamente reforçando a palavra falada com sorriso.',
          ],
          materiais: ['4 cartões impressos', 'Fita adesiva ou velcro'],
          versaoAdaptadaPei: 'Usar apenas 2 cartões de alto contraste (Ajuda / Pausa) sem texto.',
          bncc: ['EI03EF01', 'EF15LP09'],
          metaPeiSugerida: 'Prancha de comunicação alternativa (PECS) nos pedidos diários',
          aprovadaRede: true,
          enviadasTurma: 24,
          feitasEmCasa: 19,
        ),
        AtividadeBiblioteca(
          id: 'at-2',
          titulo: 'Pote da calma e respiração guiada em 3 passos',
          area: AreaAtividade.regulacao,
          faixaEtaria: '3 a 10 anos',
          duracaoMinutos: 10,
          objetivo: 'Auxiliar a autorregulação emocional antes de transições de rotina.',
          passos: [
            'Sentar em local silencioso junto à criança.',
            'Inspirar devagar contando 3 segundos nos dedos.',
            'Observar o movimento da água/areia até o corpo relaxar.',
          ],
          materiais: ['Garrafa transparente sensorial ou cartão visual de respiração'],
          versaoAdaptadaPei: 'Reduzir estímulos sonoros e usar cartão verde de pausa sem fala.',
          bncc: ['EI03EO01', 'EI03CG02'],
          metaPeiSugerida: 'Pausas sensoriais guiadas antes de atividades em grupo',
          aprovadaRede: true,
          enviadasTurma: 32,
          feitasEmCasa: 27,
        ),
        AtividadeBiblioteca(
          id: 'at-3',
          titulo: 'Sequência da mochila e rotina do dia',
          area: AreaAtividade.autonomia,
          faixaEtaria: '5 a 10 anos',
          duracaoMinutos: 12,
          objetivo: 'Desenvolver autonomia na organização do material escolar e rotina doméstica.',
          passos: [
            'Colocar os 3 itens da rotina em cima da mesa.',
            'Marcar cada etapa concluída na tira visual.',
            'Guardar a pasta no lugar combinado.',
          ],
          materiais: ['Tira de rotina com 3 figuras', 'Caderno e estojo'],
          versaoAdaptadaPei: 'Fracionar em 1 item por vez com etiqueta colorida no zíper.',
          bncc: ['EI03EO03', 'EF01CI01'],
          metaPeiSugerida: 'Organização independente dos materiais e rotina visual',
          aprovadaRede: true,
          enviadasTurma: 28,
          feitasEmCasa: 22,
        ),
        AtividadeBiblioteca(
          id: 'at-4',
          titulo: 'Leitura compartilhada em sílabas e figuras',
          area: AreaAtividade.leitura,
          faixaEtaria: '6 a 9 anos',
          duracaoMinutos: 20,
          objetivo: 'Consolidar leitura de palavras simples com apoio ilustrado.',
          passos: [
            'Ler em voz alta apontando com o dedo cada sílaba.',
            'Parear a palavra lida com a imagem correspondente.',
            'Pedir à criança que escolha a figura favorita.',
          ],
          materiais: ['Cartões sílaba + figura', 'Lápis grosso ou marcador'],
          versaoAdaptadaPei: 'Fonte ampliada, contraste suave e limite de 4 palavras por sessão.',
          bncc: ['EF01LP01', 'EF02LP02'],
          metaPeiSugerida: 'Sequenciamento lógico com cartões ilustrados',
          aprovadaRede: true,
          enviadasTurma: 26,
          feitasEmCasa: 18,
        ),
        AtividadeBiblioteca(
          id: 'at-5',
          titulo: 'Contagem tátil e agrupamento com tampinhas',
          area: AreaAtividade.matematica,
          faixaEtaria: '5 a 9 anos',
          duracaoMinutos: 15,
          objetivo: 'Associar quantidade numérica a agrupamentos concretos.',
          passos: [
            'Separar tampinhas em dois potes por cor.',
            'Contar em voz alta até 10 tocando cada peça.',
            'Comparar qual pote tem mais unidades.',
          ],
          materiais: ['10 tampinhas coloridas', '2 potes pequenos'],
          versaoAdaptadaPei: 'Iniciar com até 5 unidades usando bandeja com nichos numerados.',
          bncc: ['EI03ET07', 'EF01MA01'],
          metaPeiSugerida: 'Pareamento e contagem com material concreto',
          aprovadaRede: false,
          enviadasTurma: 12,
          feitasEmCasa: 9,
        ),
      ];

  void aprovar(String id) {
    state = [
      for (final a in state) if (a.id == id) a.copyWith(aprovadaRede: true) else a,
    ];
  }

  void enviarParaTurma(String id) {
    state = [
      for (final a in state)
        if (a.id == id) a.copyWith(enviadasTurma: a.enviadasTurma + 1) else a,
    ];
  }

  void adicionar(AtividadeBiblioteca nova) {
    state = [nova, ...state];
  }
}
