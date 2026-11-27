import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/escopo.dart';
import '../dados/providers.dart';
import '../dominio/modelos.dart';
import '../dominio/rede.dart';
import '../widgets/colunas_grade.dart';
import '../widgets/comum.dart';
import '../widgets/novo_pedido.dart';

String _curto(String nome) => nome.replaceFirst(RegExp(r'^(EMEF|EMEIF|EMEB|EMEI|Creche) (Municipal )?'), '');

/// Vagas e matrícula: fila da creche e da pré-escola, com matrícula automática.
class VagasTela extends ConsumerStatefulWidget {
  const VagasTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Vagas e matrícula',
      texto: 'A família pede a vaga pelo app ou na Secretaria e o pedido entra nesta fila. Sem fila no balcão e sem papel.',
    ),
    PassoAjuda(alvo: 'novo', titulo: 'Novo pedido', texto: 'Cadastre um pedido em 4 passos. "Preenchimento rápido" completa os campos para você só revisar.'),
    PassoAjuda(
      alvo: 'automatica',
      titulo: 'Matrícula automática',
      texto: 'Um toque e o sistema procura vaga para cada criança: primeiro quem tem prioridade legal, depois por '
          'ordem de pedido. Busca turma da idade da criança, primeiro no mesmo bairro.',
    ),
    PassoAjuda(alvo: 'filtros', titulo: 'Buscar e filtrar', texto: 'Busque pelo nome (Ctrl K), escolha o período do pedido e filtre por situação ou bairro.'),
    PassoAjuda(
      alvo: 'fila',
      titulo: 'Prioridade e matrícula',
      texto: 'A etiqueta "Prioridade legal" pulsa nos pedidos que entram na frente da fila (passe o mouse para ver o motivo). '
          'Com "Vaga encontrada", confira a escola e toque em "Matricular". A família recebe o aviso no app.',
    ),
  ];

  @override
  ConsumerState<VagasTela> createState() => _VagasTelaState();
}

class _VagasTelaState extends ConsumerState<VagasTela> {
  String _busca = '';
  int _rapido = 0;
  Periodo? _periodo;
  Map<String, Set<String>> _multi = {};
  String _ordenacao = 'Prioridade e data';

  @override
  Widget build(BuildContext context) {
    final rede = ref.watch(redeProvider);
    final fila = ref.watch(filaVagasProvider);
    final t = Theme.of(context).textTheme;
    final periodo = _periodo ?? Periodo.atalhos(rede.hoje).last;
    final bairros = {for (final e in rede.escolas) e.bairro}.toList()..sort();
    int conta(SituacaoPedido s) => fila.where((p) => p.situacao == s).length;
    final rapidos = [
      (rotulo: 'Todos', filtro: (PedidoVaga _) => true),
      (rotulo: 'Aguardando vaga', filtro: (PedidoVaga p) => p.situacao == SituacaoPedido.aguardando),
      (rotulo: 'Vaga encontrada', filtro: (PedidoVaga p) => p.situacao == SituacaoPedido.encaixado),
      (rotulo: 'Com prioridade', filtro: (PedidoVaga p) => p.prioridade != null),
    ];
    final busca = _busca.toLowerCase();
    final soBairros = _multi['Bairro'] ?? const <String>{};
    final lista = [
      for (final p in fila)
        if (rapidos[_rapido].filtro(p) &&
            periodo.contem(p.pedidoEm) &&
            (soBairros.isEmpty || soBairros.contains(p.bairro)) &&
            (busca.isEmpty ||
                p.crianca.toLowerCase().contains(busca) ||
                p.codigo.toLowerCase().contains(busca) ||
                p.responsavel.toLowerCase().contains(busca)))
          p,
    ];

    switch (_ordenacao) {
      case 'Data do pedido (mais recente)':
        lista.sort((a, b) => b.pedidoEm.compareTo(a.pedidoEm));
      case 'Data do pedido (mais antiga)':
        lista.sort((a, b) => a.pedidoEm.compareTo(b.pedidoEm));
      case 'Nome da criança (A-Z)':
        lista.sort((a, b) => a.crianca.compareTo(b.crianca));
      case 'Código / Protocolo':
        lista.sort((a, b) => a.codigo.compareTo(b.codigo));
      case 'Bairro':
        lista.sort((a, b) => a.bairro.compareTo(b.bairro));
      case 'Prioridade e data':
      default:
        lista.sort((a, b) {
          final s = a.situacao.index.compareTo(b.situacao.index);
          if (s != 0) return -s;
          if ((a.prioridade != null) != (b.prioridade != null)) return a.prioridade != null ? -1 : 1;
          return a.pedidoEm.compareTo(b.pedidoEm);
        });
    }

    return TelaPadrao(
      titulo: 'Vagas e matrícula',
      subtitulo: 'Creche e pré-escola · ${fila.length} pedidos',
      passos: VagasTela.passos,
      acoes: [
        AlvoAjuda(
          id: 'novo',
          child: OutlinedButton.icon(
            onPressed: () async {
              final p = await novoPedidoDeVaga(context, bairros: bairros, hoje: rede.hoje);
              if (p != null) ref.read(filaVagasProvider.notifier).adicionar(p);
            },
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text('Novo pedido'),
          ),
        ),
        if (ref.watch(escopoProvider).podeRodarMatricula)
          AlvoAjuda(
            id: 'automatica',
            child: FilledButton.icon(
              onPressed: conta(SituacaoPedido.aguardando) == 0
                  ? null
                  : () {
                      final n = ref.read(filaVagasProvider.notifier).encaixar();
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(n == 0
                            ? 'Nenhuma vaga livre para os pedidos da fila.'
                            : '$n crianças ganharam vaga. Confira e confirme a matrícula.'),
                      ));
                    },
              icon: const Icon(Icons.auto_fix_high_rounded, size: 18),
              label: const Text('Matrícula automática'),
            ),
          ),
      ],
      filhos: [
        Grade(
          filhos: [
            CartaoIndicador(rotulo: 'Aguardando vaga', valor: '${conta(SituacaoPedido.aguardando)}', icone: Icons.hourglass_top_rounded, cor: Cores.alerta),
            CartaoIndicador(rotulo: 'Vaga encontrada', valor: '${conta(SituacaoPedido.encaixado)}', icone: Icons.task_alt_rounded, cor: Cores.info),
            CartaoIndicador(rotulo: 'Matriculados', valor: '${conta(SituacaoPedido.matriculado)}', icone: Icons.how_to_reg_outlined, cor: Cores.sucesso),
            CartaoIndicador(
              rotulo: 'Com prioridade legal',
              valor: '${fila.where((p) => p.prioridade != null && p.situacao == SituacaoPedido.aguardando).length}',
              detalhe: 'aguardando',
              icone: Icons.priority_high_rounded,
              cor: Cores.perigo,
            ),
          ],
        ),
        AlvoAjuda(
          id: 'filtros',
          child: BarraFiltros(
            dica: 'Buscar criança ou responsável',
            aoBuscar: (v) => setState(() => _busca = v),
            hoje: rede.hoje,
            periodo: periodo,
            aoMudarPeriodo: (p) => setState(() => _periodo = p),
            rapidos: [for (final r in rapidos) FiltroRapido(r.rotulo)],
            rapidoAtual: _rapido,
            aoMudarRapido: (i) => setState(() => _rapido = i),
            grupos: [GrupoFiltro('Bairro', bairros)],
            selecionados: _multi,
            aoMudarSelecionados: (m) => setState(() => _multi = m),
            opcoesOrdenacao: const [
              'Prioridade e data',
              'Data do pedido (mais recente)',
              'Data do pedido (mais antiga)',
              'Nome da criança (A-Z)',
              'Código / Protocolo',
              'Bairro',
            ],
            ordenacaoAtual: _ordenacao,
            aoMudarOrdenacao: (o) => setState(() => _ordenacao = o),
            aoExportarExcel: () => _exportarPedidos(context, lista, rede, formato: 'Excel'),
            aoExportarPdf: () => _exportarPedidos(context, lista, rede, formato: 'PDF'),
          ),
        ),
        AlvoAjuda(
          id: 'fila',
          child: VisaoDados<PedidoVaga>(
            titulo: 'Fila de Vagas da Creche e Pré-Escola',
            itens: lista,
            colunas: colunasVagas(rede, rede.hoje),
            chaveItem: (p) => p.id,
            exemploCsvImportacao: exemploCsvVagas,
            aoImportarLinhas: (linhas, cab) => importarVagasCsv(ref, rede.hoje, linhas, cab),
            construtorCartoes: (context, itens) => ListaCartoes<PedidoVaga>(
              itens: itens,
              vazio: const EstadoVazio(titulo: 'Nenhum pedido', texto: 'Troque o período, o filtro ou a busca.', icone: Icons.search_off_rounded),
              cartao: (p) => CartaoItem(
                inicio: Iniciais(p.crianca),
                titulo: p.crianca,
                subtitulo: '${p.codigo} · Resp.: ${p.responsavel} · ${p.bairro} · pedido em ${Formato.data(p.pedidoEm)}'
                    '${p.prioridade == null ? '' : ' · prioridade: ${p.prioridade}'}',
                alerta: p.prioridade != null && p.situacao == SituacaoPedido.aguardando
                    ? (texto: 'Prioridade legal', cor: Cores.perigo)
                    : null,
                explicacaoAlerta: p.prioridade == null ? null : 'Prioridade: ${p.prioridade}. Entra na frente da fila na matrícula automática.',
                direita: switch (p.situacao) {
                  SituacaoPedido.aguardando => Text('Aguardando vaga', style: t.bodySmall),
                  SituacaoPedido.matriculado => Text('Matriculado em ${_curto(rede.escola(p.escolaSugeridaId!).nome)}', style: t.bodySmall?.copyWith(color: Cores.sucesso, fontWeight: FontWeight.w600)),
                  SituacaoPedido.encaixado => Wrap(
                    spacing: Espaco.m,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(_curto(rede.escola(p.escolaSugeridaId!).nome), style: t.bodySmall),
                      FilledButton(onPressed: () => ref.read(filaVagasProvider.notifier).matricular(p.id), child: const Text('Matricular')),
                    ],
                  ),
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _exportarPedidos(BuildContext context, List<PedidoVaga> pedidos, RedeEducacao rede, {required String formato}) {
    mostrarPreviaExportacaoModal(
      context,
      titulo: 'Fila de Vagas da Creche e Pré-Escola',
      subtitulo: '${pedidos.length} pedidos selecionados · Formato: $formato',
      colunas: const ['Protocolo', 'Criança', 'Nascimento', 'Responsável', 'Bairro', 'Data do Pedido', 'Situação', 'Prioridade'],
      linhas: [
        for (final p in pedidos)
          [
            p.codigo,
            p.crianca,
            Formato.data(p.nascimento),
            p.responsavel,
            p.bairro,
            Formato.data(p.pedidoEm),
            p.situacao.rotulo,
            p.prioridade ?? 'Sem prioridade',
          ],
      ],
      aoBaixarExcel: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Planilha Excel da Fila de Vagas gerada com sucesso.')),
        );
      },
      aoBaixarPdf: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Relatório PDF da Fila de Vagas baixado com sucesso.')),
        );
      },
    );
  }
}
