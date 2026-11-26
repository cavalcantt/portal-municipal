import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/modelos.dart';
import '../dominio/rede.dart';
import '../widgets/comum.dart';
import '../widgets/novo_aluno_modal.dart';

/// Filtros rápidos (no máximo 4). O resto fica no multifiltro.
enum FiltroAlunos {
  todos('Todos'),
  infrequentes('Abaixo da frequência'),
  bolsa('Bolsa Família em risco'),
  inclusao('Inclusão');

  const FiltroAlunos(this.rotulo);
  final String rotulo;
}

String _curto(String nome) => nome.replaceFirst(RegExp(r'^(EMEB|Creche) '), '');

/// Todos os alunos da rede, com busca e filtros (inclusive a busca ativa).
class AlunosTela extends ConsumerStatefulWidget {
  const AlunosTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Alunos da rede', texto: 'A lista de todos os alunos matriculados nas escolas municipais.'),
    PassoAjuda(
      alvo: 'filtros',
      titulo: 'Buscar e filtrar',
      texto:
          'Digite parte do nome do aluno ou do responsável (atalho: Ctrl K). "Abaixo da frequência" lista '
          'quem precisa de busca ativa. Em "Filtros" você escolhe escolas, condições e transporte.',
    ),
    PassoAjuda(
      alvo: 'lista',
      titulo: 'Alertas e ficha do aluno',
      texto: 'A etiqueta que pulsa no canto do cartão é um alerta: "Abaixo da frequência" ou "Bolsa Família em risco". '
          'Passe o mouse nela para ver o motivo. Toque no aluno para abrir a ficha.',
    ),
  ];

  @override
  ConsumerState<AlunosTela> createState() => _AlunosTelaState();
}

class _AlunosTelaState extends ConsumerState<AlunosTela> {
  String _busca = '';
  FiltroAlunos? _filtro;
  Map<String, Set<String>> _multi = {};
  String _ordenacao = 'Nome (A-Z)';

  FiltroAlunos get _filtroAtual {
    if (_filtro != null) return _filtro!;
    final q = GoRouterState.of(context).uri.queryParameters['filtro'];
    return FiltroAlunos.values.firstWhere((f) => f.name == q, orElse: () => FiltroAlunos.todos);
  }

  @override
  Widget build(BuildContext context) {
    final rede = ref.watch(redeProvider);
    final hoje = rede.hoje;
    final filtro = _filtroAtual;
    final busca = _busca.toLowerCase();
    final escolas = _multi['Escola'] ?? const <String>{};
    final situacao = _multi['Situação'] ?? const <String>{};
    final condicoes = _multi['Condição'] ?? const <String>{};
    bool passa(Aluno a) {
      final rapido = switch (filtro) {
        FiltroAlunos.todos => true,
        FiltroAlunos.infrequentes => a.infrequente(hoje),
        FiltroAlunos.bolsa => a.infrequente(hoje) && a.bolsaFamilia,
        FiltroAlunos.inclusao => a.inclusao != null,
      };
      if (!rapido) return false;
      if (escolas.isNotEmpty && !escolas.contains(_curto(rede.escola(a.escolaId).nome))) return false;
      if (situacao.contains('Usa transporte escolar') && !a.transporte) return false;
      if (situacao.contains('Recebe Bolsa Família') && !a.bolsaFamilia) return false;
      final semCondicao = a.inclusao == null || !condicoes.contains(a.inclusao!.condicao.rotulo);
      if (condicoes.isNotEmpty && semCondicao) return false;
      return busca.isEmpty ||
          a.nome.toLowerCase().contains(busca) ||
          a.codigo.toLowerCase().contains(busca) ||
          a.responsavel.toLowerCase().contains(busca);
    }

    final lista = [
      for (final a in rede.alunos)
        if (passa(a)) a,
    ];

    switch (_ordenacao) {
      case 'Nome (Z-A)':
        lista.sort((a, b) => b.nome.compareTo(a.nome));
      case 'Data de nascimento (mais recente)':
        lista.sort((a, b) => b.nascimento.compareTo(a.nascimento));
      case 'Data de nascimento (mais antiga)':
        lista.sort((a, b) => a.nascimento.compareTo(b.nascimento));
      case 'Código (RA)':
        lista.sort((a, b) => a.codigo.compareTo(b.codigo));
      case 'Frequência':
        lista.sort((a, b) => a.frequencia.compareTo(b.frequencia));
      case 'Nome (A-Z)':
      default:
        if (filtro == FiltroAlunos.infrequentes || filtro == FiltroAlunos.bolsa) {
          lista.sort((a, b) => a.frequencia.compareTo(b.frequencia));
        } else {
          lista.sort((a, b) => a.nome.compareTo(b.nome));
        }
    }
    final t = Theme.of(context).textTheme;
    return TelaPadrao(
      titulo: 'Alunos',
      subtitulo: '${Formato.inteiro(lista.length)} de ${Formato.inteiro(rede.totalAlunos)} alunos',
      passos: AlunosTela.passos,
      acoes: [
        FilledButton.icon(
          onPressed: () async {
            final novo = await novoAlunoModal(
              context,
              escolas: rede.escolas,
              turmas: rede.turmas,
              hoje: rede.hoje,
            );
            if (novo != null) {
              ref.read(redeProvider.notifier).adicionarAluno(novo);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Aluno ${novo.nome} cadastrado com sucesso.')),
                );
              }
            }
          },
          icon: const Icon(Icons.person_add_alt_1_rounded, size: 18),
          label: const Text('Novo aluno'),
        ),
      ],
      filhos: [
        AlvoAjuda(
          id: 'filtros',
          child: BarraFiltros(
            dica: 'Buscar aluno ou responsável',
            aoBuscar: (v) => setState(() => _busca = v),
            rapidos: [
              for (final f in FiltroAlunos.values)
                FiltroRapido(
                  f.rotulo,
                  contagem: switch (f) {
                    FiltroAlunos.todos => null,
                    FiltroAlunos.infrequentes => rede.infrequentes.length,
                    FiltroAlunos.bolsa => rede.bolsaFamiliaEmRisco.length,
                    FiltroAlunos.inclusao => rede.inclusao.length,
                  },
                ),
            ],
            rapidoAtual: filtro.index,
            aoMudarRapido: (i) => setState(() => _filtro = FiltroAlunos.values[i]),
            grupos: [
              GrupoFiltro('Escola', [for (final e in rede.escolas) _curto(e.nome)]),
              const GrupoFiltro('Situação', ['Usa transporte escolar', 'Recebe Bolsa Família']),
              GrupoFiltro('Condição', [for (final c in rede.inclusaoPorCondicao.keys) c.rotulo]),
            ],
            selecionados: _multi,
            aoMudarSelecionados: (m) => setState(() => _multi = m),
            opcoesOrdenacao: const [
              'Nome (A-Z)',
              'Nome (Z-A)',
              'Data de nascimento (mais recente)',
              'Data de nascimento (mais antiga)',
              'Código (RA)',
              'Frequência',
            ],
            ordenacaoAtual: _ordenacao,
            aoMudarOrdenacao: (o) => setState(() => _ordenacao = o),
            aoExportarExcel: () => _exportarAlunos(context, lista, rede, formato: 'Excel'),
            aoExportarPdf: () => _exportarAlunos(context, lista, rede, formato: 'PDF'),
          ),
        ),
        AlvoAjuda(
          id: 'lista',
          child: ListaCartoes<Aluno>(
            itens: lista,
            vazio: const EstadoVazio(
              titulo: 'Nenhum aluno',
              texto: 'Troque o filtro ou a busca.',
              icone: Icons.search_off_rounded,
            ),
            cartao: (a) => CartaoItem(
              inicio: Iniciais(a.nome),
              titulo: '${a.codigo} · ${a.nome}',
              subtitulo:
                  '${rede.turma(a.turmaId).nome} · ${rede.escola(a.escolaId).nome.replaceFirst(RegExp(r'^(EMEB|Creche) '), '')} · Resp.: ${a.responsavel}',
              alerta: !a.infrequente(hoje)
                  ? null
                  : a.bolsaFamilia
                  ? (texto: 'Bolsa Família em risco', cor: Cores.perigo)
                  : (texto: 'Abaixo da frequência', cor: Cores.alerta),
              explicacaoAlerta: 'Frequência de ${Formato.porcento(a.frequencia)}, abaixo do mínimo de '
                  '${Formato.porcento(a.minimoBolsaFamilia(hoje), casas: 0)}. A escola precisa fazer a busca ativa.',
              etiquetas: [
                if (a.inclusao != null) Etiqueta(a.inclusao!.condicao.rotulo, cor: Cores.inclusao),
                if (a.bolsaFamilia) const Etiqueta('Bolsa Família', cor: Cores.info),
                if (a.transporte)
                  const Etiqueta('Transporte', cor: Cores.textoSuave, icone: Icons.directions_bus_outlined),
              ],
              direita: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    Formato.porcento(a.frequencia),
                    style: t.titleMedium?.copyWith(color: corFrequencia(a.frequencia)),
                  ),
                  Text('frequência', style: t.bodySmall),
                ],
              ),
              onTap: () => _ficha(context, a),
            ),
          ),
        ),
      ],
    );
  }

  void _ficha(BuildContext context, Aluno a) {
    final rede = ref.read(redeProvider);
    final t = Theme.of(context).textTheme;
    final i = a.inclusao;
    Widget linha(String r, String v) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 150, child: Text(r, style: t.bodySmall)),
          Expanded(child: Text(v, style: t.bodyMedium)),
        ],
      ),
    );
    mostrarModal<void>(
      context,
      titulo: a.nome,
      subtitulo: '${a.idadeEm(rede.hoje)} anos · ${rede.escola(a.escolaId).nome}',
      acoes: (context) => [FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Fechar'))],
      conteudo: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          linha('Escola', rede.escola(a.escolaId).nome),
          linha('Turma', '${rede.turma(a.turmaId).nome} · ${rede.turma(a.turmaId).turno.rotulo}'),
          linha('Responsável', a.responsavel),
          linha('Frequência no ano', Formato.porcento(a.frequencia)),
          if (a.media != null) linha('Média do bimestre', Formato.decimal(a.media!)),
          linha(
            'Bolsa Família',
            a.bolsaFamilia ? 'Sim (mínimo ${Formato.porcento(a.minimoBolsaFamilia(rede.hoje), casas: 0)})' : 'Não',
          ),
          linha('Transporte escolar', a.transporte ? 'Sim' : 'Não'),
          if (i != null) ...[
            const Divider(height: Espaco.gg),
            Text('Educação inclusiva', style: t.titleMedium),
            linha('Condição', '${i.condicao.rotulo}${i.temLaudo ? ' · com laudo' : ' · sem laudo'}'),
            linha(
              'PEI',
              i.temPei ? 'Em andamento · ${Formato.porcento(i.evolucaoPei, casas: 0)} das metas' : 'Ainda não tem',
            ),
            linha('Plano da saúde (PTI)', i.ptiSaude ?? 'Não recebido'),
            linha(
              'Apoio',
              [if (i.profissionalApoio) 'Profissional de apoio', if (i.aee) 'AEE'].join(' · ').ifVazio('—'),
            ),
          ],
        ],
      ),
    );
  }

  void _exportarAlunos(BuildContext context, List<Aluno> alunos, RedeEducacao rede, {required String formato}) {
    mostrarPreviaExportacaoModal(
      context,
      titulo: 'Listagem Geral de Alunos',
      subtitulo: '${alunos.length} alunos selecionados · Formato: $formato',
      colunas: const ['Código / RA', 'Nome do Aluno', 'Nascimento', 'Escola', 'Turma', 'Responsável', 'Frequência'],
      linhas: [
        for (final a in alunos)
          [
            a.codigo,
            a.nome,
            Formato.data(a.nascimento),
            rede.escola(a.escolaId).nome,
            rede.turma(a.turmaId).nome,
            a.responsavel,
            Formato.porcento(a.frequencia),
          ],
      ],
      aoBaixarExcel: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Planilha Excel (CSV) gerada com sucesso.')),
        );
      },
      aoBaixarPdf: () {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Documento PDF enviado para download.')),
        );
      },
    );
  }
}

extension on String {
  String ifVazio(String alternativa) => isEmpty ? alternativa : this;
}
