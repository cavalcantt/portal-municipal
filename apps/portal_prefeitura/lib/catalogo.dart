import 'package:educacao/educacao.dart';
import 'package:nucleo/nucleo.dart';

/// Módulos que já existem nesta versão do portal. Módulo novo entra aqui
/// (e só aqui): o menu e as rotas saem da definição dele.
final catalogoModulos = <ModuloId, DefinicaoModulo>{
  ModuloId.educacao: moduloEducacao,
};

/// Texto do "disponível para contratar" de cada módulo ainda não liberado.
const descricaoModulos = {
  ModuloId.educacao: 'Rede de ensino, matrícula automática, frequência e educação inclusiva.',
  ModuloId.saude: 'Atendimento, agenda e o plano terapêutico ligado à escola e à família.',
  ModuloId.assistenciaSocial: 'CRAS, CadÚnico e acompanhamento das famílias.',
  ModuloId.compras: 'Licitações, cesta de preços, empenhos e ateste de notas.',
  ModuloId.almoxarifado: 'Estoque, pedidos das unidades e patrimônio.',
  ModuloId.protocolo: 'Processos digitais, anexos, OCR e assinatura digital.',
};
