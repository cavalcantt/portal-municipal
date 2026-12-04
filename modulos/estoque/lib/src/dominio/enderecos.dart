/// Onde um material fica guardado: o item, o local e a posição na prateleira.
///
/// A chave é o par item e local, não o item sozinho: o mesmo fluido fica numa
/// posição do almoxarifado e em outra da sala de preparo, e a etiqueta da
/// prateleira precisa dizer a verdade nos dois lugares.
typedef EnderecoItem = ({String item, String local, String endereco});

/// As perguntas que as telas fazem ao endereçamento. Ficam aqui, fora da
/// tela, porque todas elas fazem as mesmas três ou quatro.
extension Enderecamento on List<EnderecoItem> {
  /// O que está guardado nesta posição. Cada posição guarda um item só.
  String? itemEm(String local, String? endereco) {
    if (endereco == null) return null;
    for (final e in this) {
      if (e.local == local && e.endereco == endereco) return e.item;
    }
    return null;
  }

  /// Onde o item fica neste local.
  EnderecoItem? doItemNo(String item, String local) {
    for (final e in this) {
      if (e.item == item && e.local == local) return e;
    }
    return null;
  }

  /// A posição do item neste local, só o código da prateleira.
  String? prateleiraDe(String item, String local) => doItemNo(item, local)?.endereco;

  /// Todas as posições do item, em todos os locais.
  List<EnderecoItem> doItem(String item) => [
    for (final e in this)
      if (e.item == item) e,
  ];

  /// A posição do item no local preferido; não tendo, a primeira que existir.
  /// É o que a tela usa quando o lançamento não diz de onde sai.
  EnderecoItem? melhorPara(String item, String localPreferido) => doItemNo(item, localPreferido) ?? doItem(item).firstOrNull;

  /// As posições já ocupadas num local.
  Set<String> ocupadosEm(String local) => {
    for (final e in this)
      if (e.local == local) e.endereco,
  };

  /// Posição → item, de um local. É o que os mapas desenham.
  Map<String, String> porEndereco(String local) => {
    for (final e in this)
      if (e.local == local) e.endereco: e.item,
  };
}
