import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../dominio/plano_aula.dart';

final planosAulaProvider = NotifierProvider<PlanosAulaNotifier, List<PlanoAula>>(
  PlanosAulaNotifier.new,
);

/// Planos de aula semanais com envio para aprovação da coordenação e vínculo ao Diário.
class PlanosAulaNotifier extends Notifier<List<PlanoAula>> {
  @override
  List<PlanoAula> build() => const [
        PlanoAula(
          id: 'pa-1',
          escolaNome: 'EMEF Prof.ª Clara Carvalho Ferreira',
          turmaNome: '3º ano B',
          componente: 'Matemática',
          semana: 'Semana 23/11 a 27/11',
          professorNome: 'Prof.ª Adriana Silva',
          objetivos: 'Resolver situações-problema do cotidiano envolvendo adição e subtração com reagrupamento.',
          bncc: ['EF03MA05'],
          conteudo: 'Sistema de numeração decimal e problemas com troco.',
          metodologia: 'Material dourado em duplas produtivas e registro no caderno.',
          avaliacao: 'Resolução de 3 desafios práticos com apoio visual.',
          adaptacaoPei: 'Material concreto já separado, enunciados em blocos curtos e apoio visual na carteira.',
          status: StatusPlanoAula.aprovado,
        ),
        PlanoAula(
          id: 'pa-2',
          escolaNome: 'EMEF Prof.ª Clara Carvalho Ferreira',
          turmaNome: '3º ano B',
          componente: 'Língua Portuguesa',
          semana: 'Semana 30/11 a 04/12',
          professorNome: 'Prof.ª Adriana Silva',
          objetivos: 'Produzir bilhetes e pequenos avisos reconhecendo destinatário e finalidade.',
          bncc: ['EF03LP01', 'EF03LP08'],
          conteudo: 'Gênero textual bilhete e leitura compartilhada.',
          metodologia: 'Roda de leitura com cartões ilustrados e escrita orientada.',
          avaliacao: 'Produção em dupla com revisão coletiva no quadro.',
          adaptacaoPei: 'Banco de palavras com pictogramas para escolha e montagem de frase.',
          status: StatusPlanoAula.aguardandoAprovacao,
        ),
        PlanoAula(
          id: 'pa-3',
          escolaNome: 'EMEIF Marli Benetoli',
          turmaNome: '5º ano A',
          componente: 'Ciências',
          semana: 'Semana 30/11 a 04/12',
          professorNome: 'Prof. Marcos Vinícius Cardoso',
          objetivos: 'Compreender adaptações de fauna local do noroeste paulista.',
          bncc: ['EF03CI04'],
          conteudo: 'Cadeias alimentares e equilíbrio ambiental.',
          metodologia: 'Observação guiada no pátio e cartaz colaborativo.',
          avaliacao: 'Apresentação oral em grupo.',
          adaptacaoPei: 'Guia com imagens de animais e roteiro reduzido de 3 perguntas.',
          status: StatusPlanoAula.devolvido,
          comentarioCoordenacao: 'Detalhar os recursos visuais para o aluno do 5º ano A.',
        ),
      ];

  void adicionar(PlanoAula plano) {
    state = [plano, ...state];
  }

  void aprovar(String id) {
    state = [
      for (final p in state)
        if (p.id == id)
          p.copyWith(status: StatusPlanoAula.aprovado, comentarioCoordenacao: '')
        else
          p,
    ];
  }

  void devolver(String id, String comentario) {
    state = [
      for (final p in state)
        if (p.id == id)
          p.copyWith(status: StatusPlanoAula.devolvido, comentarioCoordenacao: comentario)
        else
          p,
    ];
  }
}
