import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/modelos.dart';
import '../dominio/rendimento.dart';
import '../widgets/comum.dart';
import '../widgets/previa_historico_modal.dart';

/// Tela de acompanhamento do rendimento escolar, fechamento de médias e emissão de histórico.
class RendimentoTela extends ConsumerStatefulWidget {
  const RendimentoTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Rendimento e histórico escolar',
      texto: 'Controle das médias bimestrais, notas curriculares e fechamento acadêmico '
          'dos alunos da rede municipal de ensino fundamental.',
    ),
    PassoAjuda(
      alvo: 'indicadores',
      titulo: 'Indicadores acadêmicos',
      texto: 'Monitore a média global da rede, total de alunos com desempenho satisfatório '
          'e casos de atenção por nota ou baixa frequência.',
    ),
    PassoAjuda(
      alvo: 'filtros',
      titulo: 'Filtros e pesquisa',
      texto: 'Busque alunos pelo nome, filtre alunos abaixo da média (6,0) ou selecione '
          'escolas específicas no multifiltro.',
    ),
    PassoAjuda(
      alvo: 'lista',
      titulo: 'Emissão de histórico escolar',
      texto: 'Toque em "Ver histórico" para abrir a prévia oficial do histórico com leitura '
          'pedagógica pelo sistema, código de validação digital e exportação para impressão ou PDF.',
    ),
  ];

  @override
  ConsumerState<RendimentoTela> createState() => _RendimentoTelaState();
}

class _RendimentoTelaState extends ConsumerState<RendimentoTela> {
  String _busca = '';
  int _rapido = 0;
  Map<String, Set<String>> _multi = {};

  @override
  Widget build(BuildContext context) {
    final rede = ref.watch(redeProvider);
    final t = Theme.of(context).textTheme;

    // Filtra apenas alunos com média ou do fundamental
    final alunosFundamental = rede.alunos.where((a) => a.media != null).toList();
    final escolas = [for (final e in rede.escolas) e.nome]..sort();

    final abaixoMedia = alunosFundamental.where((a) => a.media! < 6.0).length;
    final aprovados = alunosFundamental.where((a) => a.media! >= 6.0 && a.frequencia >= .75).length;
    final mediaRede = rede.mediaNotasRede ?? 7.0;

    final rapidos = [
      (rotulo: 'Todos', filtro: (Aluno _) => true),
      (rotulo: 'Abaixo de 6,0', filtro: (Aluno a) => a.media != null && a.media! < 6.0),
      (rotulo: 'Frequência < 75%', filtro: (Aluno a) => a.frequencia < .75),
      (rotulo: 'Desempenho pleno (≥ 8,0)', filtro: (Aluno a) => a.media != null && a.media! >= 8.0),
    ];

    final busca = _busca.toLowerCase();
    final soEscolas = _multi['Escola'] ?? const <String>{};

    final filtrados = [
      for (final a in alunosFundamental)
        if (rapidos[_rapido].filtro(a) &&
            (soEscolas.isEmpty || soEscolas.contains(rede.escola(a.escolaId).nome)) &&
            (busca.isEmpty ||
                a.nome.toLowerCase().contains(busca) ||
                a.responsavel.toLowerCase().contains(busca) ||
                rede.escola(a.escolaId).nome.toLowerCase().contains(busca)))
          a,
    ]..sort((a, b) => (a.media ?? 0).compareTo(b.media ?? 0));

    return TelaPadrao(
      titulo: 'Rendimento e histórico',
      subtitulo: 'Fechamento acadêmico · ${alunosFundamental.length} alunos do fundamental',
      passos: RendimentoTela.passos,
      filhos: [
        AlvoAjuda(
          id: 'indicadores',
          child: Grade(
            filhos: [
              CartaoIndicador(
                rotulo: 'Média geral da rede',
                valor: Formato.decimal(mediaRede),
                detalhe: 'mínimo exigido: 6,0',
                icone: Icons.school_outlined,
                cor: corMedia(mediaRede),
              ),
              CartaoIndicador(
                rotulo: 'Desempenho satisfatório',
                valor: '$aprovados',
                detalhe: 'aprovados / em curso regular',
                icone: Icons.verified_outlined,
                cor: Cores.sucesso,
              ),
              CartaoIndicador(
                rotulo: 'Abaixo da média',
                valor: '$abaixoMedia',
                detalhe: 'necessitam de recuperação',
                icone: Icons.warning_amber_rounded,
                cor: abaixoMedia > 0 ? Cores.alerta : Cores.sucesso,
              ),
              CartaoIndicador(
                rotulo: 'Frequência irregular',
                valor: '${alunosFundamental.where((a) => a.frequencia < .75).length}',
                detalhe: 'risco de retenção',
                icone: Icons.person_off_outlined,
                cor: Cores.perigo,
              ),
            ],
          ),
        ),
        AlvoAjuda(
          id: 'filtros',
          child: BarraFiltros(
            dica: 'Buscar aluno, responsável ou escola',
            aoBuscar: (v) => setState(() => _busca = v),
            hoje: rede.hoje,
            rapidos: [for (final r in rapidos) FiltroRapido(r.rotulo)],
            rapidoAtual: _rapido,
            aoMudarRapido: (i) => setState(() => _rapido = i),
            grupos: [GrupoFiltro('Escola', escolas)],
            selecionados: _multi,
            aoMudarSelecionados: (m) => setState(() => _multi = m),
          ),
        ),
        AlvoAjuda(
          id: 'lista',
          child: ListaCartoes<Aluno>(
            itens: filtrados,
            vazio: const EstadoVazio(
              titulo: 'Nenhum aluno encontrado',
              texto: 'Ajuste os filtros de pesquisa ou os critérios selecionados.',
              icone: Icons.school_outlined,
            ),
            cartao: (a) => CartaoItem(
              inicio: Iniciais(a.nome, cor: a.media != null ? corMedia(a.media!) : Cores.primaria),
              titulo: a.nome,
              subtitulo: '${rede.turma(a.turmaId).nome} · ${rede.escola(a.escolaId).nome} · Resp.: ${a.responsavel}',
              alerta: (a.media != null && a.media! < 6.0)
                  ? (texto: 'Média ${Formato.decimal(a.media!)}', cor: Cores.alerta)
                  : (a.frequencia < .75 ? (texto: 'Frequência crítica', cor: Cores.perigo) : null),
              explicacaoAlerta: (a.media != null && a.media! < 6.0)
                  ? 'O aluno está com rendimento abaixo de 6,0 e necessita de reforço/recuperação.'
                  : 'Frequência de ${Formato.porcento(a.frequencia)} está abaixo do mínimo legal de 75%.',
              etiquetas: [
                if (a.media != null)
                  Etiqueta('Média: ${Formato.decimal(a.media!)}', cor: corMedia(a.media!)),
                Etiqueta('Presença: ${Formato.porcento(a.frequencia)}', cor: corFrequencia(a.frequencia)),
                if (a.bolsaFamilia) const Etiqueta('Bolsa Família', cor: Cores.alerta),
              ],
              detalhe: Text(
                a.media != null && a.media! >= 6.0
                    ? 'Situação acadêmica regular com rendimento satisfatório no ano letivo.'
                    : 'Encaminhamento pedagógico sugerido: plano de estudos e recuperação paralela.',
                style: t.bodySmall?.copyWith(color: Cores.textoFraco),
              ),
              direita: FilledButton.tonalIcon(
                onPressed: () {
                  final hist = gerarHistoricoDoAluno(a, rede);
                  mostrarPreviaHistoricoModal(context, historico: hist);
                },
                icon: const Icon(Icons.history_edu_outlined, size: 16),
                label: const Text('Histórico escolar'),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
