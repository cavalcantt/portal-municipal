import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/unidades_demo.dart';
import '../dominio/unidades.dart';
import '../widgets/colunas_grade_extra.dart';

/// 031 · Avaliação de qualidade dos serviços escolares com ranking e pesquisa rápida.
class QualidadeServicosTela extends ConsumerStatefulWidget {
  const QualidadeServicosTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Qualidade dos serviços',
      texto: 'Coleta avaliações curtas de diretores, famílias e conselhos sobre merenda, transporte, infraestrutura e suporte de TI.',
    ),
    PassoAjuda(alvo: 'ranking', titulo: 'Ranking dos serviços', texto: 'Compare rapidamente a satisfação por serviço para priorizar melhorias na rede.'),
    PassoAjuda(alvo: 'avaliar', titulo: 'Nova avaliação', texto: 'Registre uma nova resposta pelo formulário curto com cálculo imediato da média.'),
  ];

  @override
  ConsumerState<QualidadeServicosTela> createState() => _QualidadeServicosTelaState();
}

class _QualidadeServicosTelaState extends ConsumerState<QualidadeServicosTela> {
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final avaliacoes = ref.watch(qualidadeServicosProvider);
    final hoje = ref.watch(hojeProvider);
    final q = _busca.trim().toLowerCase();

    final filtradas = [
      for (final a in avaliacoes)
        if (q.isEmpty || a.servico.toLowerCase().contains(q) || a.escolaNome.toLowerCase().contains(q) || a.comentario.toLowerCase().contains(q)) a,
    ];

    final mediaGeral = avaliacoes.isEmpty ? 0.0 : avaliacoes.fold(0.0, (s, a) => s + a.nota) / avaliacoes.length;
    final porServico = <String, List<double>>{};
    for (final a in avaliacoes) {
      (porServico[a.servico] ??= []).add(a.nota);
    }

    return TelaPadrao(
      titulo: 'Qualidade dos serviços',
      subtitulo: 'Avaliação contínua das unidades, conselhos e famílias sobre os serviços da Secretaria',
      passos: QualidadeServicosTela.passos,
      acoes: [
        AlvoAjuda(
          id: 'avaliar',
          child: FilledButton.icon(
            onPressed: () => _novaAvaliacao(context, hoje),
            icon: const Icon(Icons.star_rate_rounded, size: 18),
            label: const Text('Registrar avaliação'),
          ),
        ),
      ],
      filhos: [
        CartaoDestaque3D(
          titulo: 'Índice Geral de Satisfação da Rede',
          subtitulo: 'Baseado em ${avaliacoes.length} avaliações recentes entre escolas urbanas e rurais.',
          metrica: '${Formato.decimal(mediaGeral)} / 5,0',
          variacao: '90% positivas',
          cor: Cores.sucesso,
          emblema: Medidor3D(valor: mediaGeral / 5.0, rotulo: 'Satisfação', cor: Cores.sucesso, tamanho: 92),
        ),
        const BlocoLeituraIA(
          resumo: 'Merenda Escolar e Transporte lideram o ranking acima de 4,7/5,0. '
              'Manutenção Predial concentra as observações de melhoria por conta de reparos de cobertura.',
          nivel: NivelLeituraIA.baixo,
        ),
        AlvoAjuda(
          id: 'ranking',
          child: Secao(
            titulo: 'Ranking por serviço municipal',
            child: BarrasHorizontais(
              larguraRotulo: 165,
              itens: [
                for (final e in porServico.entries)
                  () {
                    final m = e.value.reduce((a, b) => a + b) / e.value.length;
                    return ItemGrafico(
                      e.key,
                      m / 5.0,
                      texto: '${Formato.decimal(m)}/5',
                      cor: m >= 4.5 ? Cores.sucesso : Cores.alerta,
                    );
                  }(),
              ],
            ),
          ),
        ),
        BarraFiltros(
          dica: 'Buscar serviço, escola ou comentário',
          aoBuscar: (v) => setState(() => _busca = v),
          aoExportarExcel: () => _exportar(context, filtradas),
          aoExportarPdf: () => _exportar(context, filtradas),
        ),
        VisaoDados<AvaliacaoQualidadeServico>(
          titulo: 'Avaliações de Qualidade dos Serviços',
          itens: filtradas,
          colunas: colunasQualidade(),
          chaveItem: (a) => a.id,
          construtorCartoes: (context, itens) => ListaCartoes<AvaliacaoQualidadeServico>(
            itens: itens,
            vazio: const EstadoVazio(titulo: 'Nenhuma avaliação', texto: 'Sem respostas neste filtro.'),
            cartao: (a) => CartaoItem(
              inicio: const CircleAvatar(backgroundColor: Cores.alertaSuave, child: Icon(Icons.star_rounded, color: Cores.alerta)),
              titulo: '${a.servico} · ${a.escolaNome}',
              subtitulo: '"${a.comentario}" — ${a.avaliador} · ${Formato.data(a.data)}',
              direita: Etiqueta('${Formato.decimal(a.nota)} ★', cor: a.nota >= 4.5 ? Cores.sucesso : Cores.alerta),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _novaAvaliacao(BuildContext context, DateTime hoje) async {
    var servico = 'Merenda Escolar';
    var nota = 5.0;
    final comCtrl = TextEditingController();
    await mostrarModal<void>(
      context,
      titulo: 'Registrar avaliação curta',
      subtitulo: 'Pesquisa de qualidade em 1 passo',
      conteudo: (ctx) => StatefulBuilder(
        builder: (ctx, setM) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              initialValue: servico,
              decoration: const InputDecoration(labelText: 'Serviço avaliado'),
              items: const [
                DropdownMenuItem(value: 'Merenda Escolar', child: Text('Merenda Escolar')),
                DropdownMenuItem(value: 'Transporte Escolar', child: Text('Transporte Escolar')),
                DropdownMenuItem(value: 'Suporte de TI', child: Text('Suporte de TI')),
                DropdownMenuItem(value: 'Manutenção Predial', child: Text('Manutenção Predial')),
              ],
              onChanged: (v) => setM(() => servico = v ?? servico),
            ),
            const SizedBox(height: Espaco.m),
            Text('Nota atribuída: ${Formato.decimal(nota)} ★', style: const TextStyle(fontWeight: FontWeight.w700)),
            Slider(value: nota, min: 1, max: 5, divisions: 8, onChanged: (v) => setM(() => nota = v)),
            TextField(controller: comCtrl, decoration: const InputDecoration(labelText: 'Comentário breve')),
          ],
        ),
      ),
      acoes: (ctx) => [
        TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancelar')),
        FilledButton(
          onPressed: () {
            ref.read(qualidadeServicosProvider.notifier).adicionar(
                  AvaliacaoQualidadeServico(
                    id: 'q-${DateTime.now().millisecondsSinceEpoch}',
                    servico: servico,
                    escolaNome: 'EMEF Clara Carvalho',
                    nota: nota,
                    avaliador: 'Gestão / Comunidade',
                    comentario: comCtrl.text.trim().isEmpty ? 'Atendimento satisfatório e dentro do prazo.' : comCtrl.text.trim(),
                    data: hoje,
                  ),
                );
            Navigator.of(ctx).pop();
          },
          child: const Text('Enviar avaliação'),
        ),
      ],
    );
    comCtrl.dispose();
  }

  void _exportar(BuildContext context, List<AvaliacaoQualidadeServico> lista) {
    mostrarPreviaExportacaoModal(
      context,
      titulo: 'Avaliação de Qualidade dos Serviços',
      subtitulo: '${lista.length} avaliações',
      colunas: const ['Serviço', 'Unidade', 'Nota', 'Avaliador', 'Data'],
      linhas: [
        for (final a in lista) [a.servico, a.escolaNome, Formato.decimal(a.nota), a.avaliador, Formato.data(a.data)],
      ],
    );
  }
}
