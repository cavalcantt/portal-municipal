import 'package:cadastros/cadastros.dart';

/// Sobre o que a pessoa perguntou ao assistente do estoque.
enum AssuntoPergunta {
  falta('O que está faltando?'),
  valor('Quanto tenho em estoque hoje?'),
  validade('O que está vencendo?'),
  parado('O que está parado?'),
  hoje('O que saiu hoje?'),
  item('Quanto tem de um material'),
  resumo('Resumo do estoque');

  const AssuntoPergunta(this.texto);

  /// Pergunta pronta, para oferecer como atalho na tela.
  final String texto;
}

/// O que a pergunta quis dizer: o assunto e, quando citado, o material.
typedef LeituraPergunta = ({AssuntoPergunta assunto, String? item, bool entendeu});

/// Lê a pergunta em português e diz do que ela trata. É regra pura: a tela
/// pega isto e monta a resposta com os números de agora.
LeituraPergunta interpretarPergunta(String pergunta, Cadastros cadastros) {
  final p = semAcento(pergunta.toLowerCase());
  if (p.trim().isEmpty) return (assunto: AssuntoPergunta.resumo, item: null, entendeu: false);

  final item = acharItemNaPergunta(p, cadastros);
  // "quanto tem de cimento?" — material citado pelo nome vem antes de tudo
  if (item != null && _tem(p, ['quanto', 'tem', 'saldo', 'onde', 'estoque de'])) {
    return (assunto: AssuntoPergunta.item, item: item.codigo, entendeu: true);
  }
  if (_tem(p, ['falta', 'faltando', 'repor', 'comprar', 'acabou', 'acabando', 'abaixo do minimo', 'minimo'])) {
    return (assunto: AssuntoPergunta.falta, item: null, entendeu: true);
  }
  if (_tem(p, ['vencer', 'vencendo', 'vencido', 'validade', 'vence'])) {
    return (assunto: AssuntoPergunta.validade, item: null, entendeu: true);
  }
  if (_tem(p, ['parado', 'sem giro', 'encalhado', 'nao sai'])) {
    return (assunto: AssuntoPergunta.parado, item: null, entendeu: true);
  }
  // "quanto tenho hoje" é valor, não movimento do dia: o dia só vale quando
  // a pergunta fala de entrada, saída ou lançamento
  if (_tem(p, ['quanto', 'valor', 'vale', 'dinheiro', 'total', 'em estoque'])) {
    return (assunto: AssuntoPergunta.valor, item: null, entendeu: true);
  }
  if (_tem(p, ['saiu', 'entrou', 'movimento', 'lancamento'])) {
    return (assunto: AssuntoPergunta.hoje, item: null, entendeu: true);
  }
  // material citado solto só conta em pergunta curta ("papel sulfite"):
  // numa frase comprida a palavra pode ser coincidência
  if (item != null && p.trim().split(RegExp(r'\s+')).length <= 4) {
    return (assunto: AssuntoPergunta.item, item: item.codigo, entendeu: true);
  }
  return (assunto: AssuntoPergunta.resumo, item: null, entendeu: false);
}

/// Acha o material citado na pergunta pela palavra mais específica do nome.
ItemCadastro? acharItemNaPergunta(String pergunta, Cadastros cadastros) {
  // palavra inteira, nunca pedaço: senão "parado" casa com o "para" de um
  // material e a pergunta vira outra coisa
  final ditas = semAcento(pergunta.toLowerCase()).split(RegExp(r'[^a-z0-9]+')).toSet();
  ItemCadastro? achado;
  var maior = 0;
  for (final i in cadastros.itens) {
    for (final palavra in semAcento(i.descricao.toLowerCase()).split(RegExp(r'[^a-z0-9]+'))) {
      if (palavra.length < 4 || !ditas.contains(palavra)) continue;
      if (palavra.length > maior) {
        maior = palavra.length;
        achado = i;
      }
    }
  }
  return achado;
}

bool _tem(String texto, List<String> palavras) => palavras.any(texto.contains);

/// Tira os acentos para comparar o que a pessoa digitou.
String semAcento(String s) => s
    .replaceAll(RegExp('[áàãâ]'), 'a')
    .replaceAll(RegExp('[éê]'), 'e')
    .replaceAll('í', 'i')
    .replaceAll(RegExp('[óôõ]'), 'o')
    .replaceAll('ú', 'u')
    .replaceAll('ç', 'c');
