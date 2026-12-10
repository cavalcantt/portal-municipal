/// Cadastros que mais de um módulo usa: itens (sempre com código e descrição),
/// fornecedores, locais de estoque e setores. Também guarda os eventos de
/// integração (ex.: Compras recebeu um pedido e o Estoque dá a entrada).
///
/// Também tem as telas desses cadastros, que cada módulo põe no próprio menu.
///
/// Regra: este pacote não conhece módulo nenhum. Os módulos é que leem dele.
library;

export 'src/dados/catalogo_demo.dart' show CatalogoDemo;
export 'src/dados/empresas_demo.dart' show empresasGrupoProvider, EmpresasGrupoNotifier;
export 'src/dados/providers.dart';
export 'src/dominio/codigos.dart';
export 'src/dominio/empresas.dart';
export 'src/dominio/integracao.dart';
export 'src/dominio/modelos.dart';
export 'src/telas/categorias_tela.dart';
export 'src/telas/formulario.dart';
export 'src/telas/formulario_item.dart';
export 'src/telas/locais_tela.dart';
export 'src/telas/setores_tela.dart';
export 'src/telas/unidades_tela.dart';
