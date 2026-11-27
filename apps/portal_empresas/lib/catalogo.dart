import 'package:compras/compras.dart';
import 'package:estoque/estoque.dart';
import 'package:identificacao/identificacao.dart';
import 'package:nucleo/nucleo.dart';

/// Módulos que já existem no portal das empresas. Módulo novo entra aqui.
final catalogoModulos = <ModuloId, DefinicaoModulo>{
  ModuloId.almoxarifado: moduloEstoque,
  ModuloId.identificacao: moduloIdentificacao,
  ModuloId.compras: moduloCompras,
  // Financeiro: escondido por enquanto (o código fica em modulos/financeiro).
};

/// Texto do "disponível para contratar".
const descricaoModulos = {
  ModuloId.almoxarifado: 'Saldo por local e lote, baixa do kit por serviço, inventário pelo celular e validade.',
  ModuloId.identificacao: 'Placas com NFC e QR que abrem a entrada, a saída e a contagem direto no celular.',
  ModuloId.compras: 'Cotação com fornecedores pelo WhatsApp e mapa comparativo de preços.',
  ModuloId.financeiro: 'Contas a pagar e a receber, fluxo de caixa, mensalidades dos planos e resultado por serviço.',
};
