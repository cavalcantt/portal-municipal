import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/pessoas_demo.dart';
import '../dominio/pessoas_rh.dart';
import '../widgets/comum.dart';

/// 023 · Processo seletivo externo, cadastro reserva e concurso de remoção.
class SelecaoRemocaoTela extends ConsumerStatefulWidget {
  const SelecaoRemocaoTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Seleção, cadastro reserva e remoção',
      texto: 'Gerencie editais de seleção temporária, banco de professores eventuais e remoção interna com classificação automática e convocação oficial.',
    ),
    PassoAjuda(alvo: 'modo', titulo: 'Alternar certame', texto: 'Escolha entre Processo Seletivo, Cadastro Reserva (Eventuais) e Concurso de Remoção.'),
    PassoAjuda(alvo: 'lista', titulo: 'Convocação oficial', texto: 'Toque em "Convocar" no próximo classificado para emitir o Termo de Convocação com QR Code.'),
  ];

  @override
  ConsumerState<SelecaoRemocaoTela> createState() => _SelecaoRemocaoTelaState();
}

class _SelecaoRemocaoTelaState extends ConsumerState<SelecaoRemocaoTela> {
  ModalidadeCertame _modalidade = ModalidadeCertame.seletivo;
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final todos = ref.watch(selecaoRemocaoProvider);
    final q = _busca.trim().toLowerCase();

    final filtrados = [
      for (final c in todos)
        if (c.modalidade == _modalidade &&
            (q.isEmpty || c.nome.toLowerCase().contains(q) || c.cargo.toLowerCase().contains(q)))
          c,
    ]..sort((a, b) => b.pontuacaoFinal.compareTo(a.pontuacaoFinal));

    return TelaPadrao(
      titulo: 'Seleção, cadastro reserva e remoção',
      subtitulo: 'Classificação automática, banco de eventuais e convocações oficiais',
      passos: SelecaoRemocaoTela.passos,
      filhos: [
        const TrilhaEtapas(
          etapas: [
            EtapaTrilha(titulo: 'Edital publicado', subtitulo: 'Guararapes/SP', situacao: SituacaoEtapa.concluida),
            EtapaTrilha(titulo: 'Provas e títulos', subtitulo: 'Somados', situacao: SituacaoEtapa.concluida),
            EtapaTrilha(titulo: 'Convocação', subtitulo: 'Em chamada', situacao: SituacaoEtapa.atual, data: 'Ativo'),
            EtapaTrilha(titulo: 'Exercício na unidade', subtitulo: 'Lotação', situacao: SituacaoEtapa.pendente),
          ],
        ),
        AlvoAjuda(
          id: 'modo',
          child: SeletorCapsulaFluida<ModalidadeCertame>(
            valorSelecionado: _modalidade,
            itens: const [
              ItemCapsula(valor: ModalidadeCertame.seletivo, rotulo: 'Processo Seletivo', icone: Icons.fact_check_outlined),
              ItemCapsula(valor: ModalidadeCertame.reserva, rotulo: 'Cadastro Reserva', icone: Icons.people_outline_rounded),
              ItemCapsula(valor: ModalidadeCertame.remocao, rotulo: 'Concurso Remoção', icone: Icons.transfer_within_a_station_rounded),
            ],
            aoMudar: (m) => setState(() => _modalidade = m),
          ),
        ),
        BarraFiltros(
          dica: 'Buscar candidato, inscrição ou cargo',
          aoBuscar: (v) => setState(() => _busca = v),
          aoExportarExcel: () => _exportar(context, filtrados),
          aoExportarPdf: () => _exportar(context, filtrados),
        ),
        AlvoAjuda(
          id: 'lista',
          child: ListaCartoes<CandidatoCertame>(
            itens: filtrados,
            vazio: const EstadoVazio(titulo: 'Nenhum candidato', texto: 'Sem inscritos para o filtro selecionado.'),
            cartao: (c) {
              final cor = c.status == SituacaoCandidato.convocado ? Cores.sucesso : Cores.primaria;
              return CartaoItem(
                inicio: Iniciais(c.nome, cor: cor),
                titulo: c.nome,
                subtitulo: '${c.inscricao} · ${c.cargo} · Destino: ${c.escolaDestino}',
                etiquetas: [
                  Etiqueta('Prova: ${Formato.decimal(c.notaProva)}', cor: Cores.info),
                  Etiqueta('Títulos: ${Formato.decimal(c.notaTitulos)}', cor: Cores.inclusao),
                  Etiqueta(c.status.rotulo, cor: cor),
                ],
                direita: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${Formato.decimal(c.pontuacaoFinal)} pts', style: const TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(width: Espaco.m),
                    if (c.status == SituacaoCandidato.classificado)
                      FilledButton(
                        onPressed: () {
                          ref.read(selecaoRemocaoProvider.notifier).convocar(c.id);
                          _abrirTermoConvocacao(context, c.copyWith(status: SituacaoCandidato.convocado));
                        },
                        child: const Text('Convocar'),
                      )
                    else
                      OutlinedButton.icon(
                        onPressed: () => _abrirTermoConvocacao(context, c),
                        icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                        label: const Text('Edital'),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  void _abrirTermoConvocacao(BuildContext context, CandidatoCertame c) {
    mostrarComprovanteOficialModal(
      context,
      titulo: 'Termo de Convocação · ${c.modalidade.rotulo}',
      subtitulo: 'Inscrição ${c.inscricao} · ${c.nome}',
      codigoValidacao: 'CONV-${c.inscricao}',
      campos: [
        (rotulo: 'Candidato(a)', valor: c.nome),
        (rotulo: 'Cargo / Função', valor: c.cargo),
        (rotulo: 'Pontuação Final', valor: '${Formato.decimal(c.pontuacaoFinal)} pontos'),
        (rotulo: 'Unidade de Destino', valor: c.escolaDestino),
      ],
      resumoIA: 'Ordem rigorosa de classificação respeitada para garantia de lisura e auditoria do Tribunal de Contas.',
    );
  }

  void _exportar(BuildContext context, List<CandidatoCertame> itens) {
    mostrarPreviaExportacaoModal(
      context,
      titulo: 'Classificação Final · ${_modalidade.rotulo}',
      subtitulo: '${itens.length} candidatos classificados',
      colunas: const ['Inscrição', 'Nome', 'Cargo', 'Pontuação', 'Situação'],
      linhas: [
        for (final c in itens) [c.inscricao, c.nome, c.cargo, Formato.decimal(c.pontuacaoFinal), c.status.rotulo],
      ],
    );
  }
}
