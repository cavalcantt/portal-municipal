import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/modelos.dart';
import '../widgets/comum.dart';

enum FiltroAlunos {
  todos('Todos'),
  infrequentes('Abaixo da frequência'),
  bolsa('Bolsa Família em risco'),
  inclusao('Inclusão'),
  transporte('Transporte escolar');

  const FiltroAlunos(this.rotulo);
  final String rotulo;
}

/// Todos os alunos da rede, com busca e filtros (inclusive a busca ativa).
class AlunosTela extends ConsumerStatefulWidget {
  const AlunosTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Alunos da rede', texto: 'A lista de todos os alunos matriculados nas escolas municipais.'),
    PassoAjuda(alvo: 'busca', titulo: 'Buscar', texto: 'Digite parte do nome do aluno ou do responsável.'),
    PassoAjuda(
      alvo: 'filtros',
      titulo: 'Filtros prontos',
      texto: '"Abaixo da frequência" lista quem precisa de busca ativa. "Bolsa Família em risco" '
          'mostra só as famílias que podem perder o benefício.',
    ),
    PassoAjuda(alvo: 'lista', titulo: 'Ficha do aluno', texto: 'Toque num aluno para ver a ficha: escola, turma, responsável, frequência e inclusão.'),
  ];

  @override
  ConsumerState<AlunosTela> createState() => _AlunosTelaState();
}

class _AlunosTelaState extends ConsumerState<AlunosTela> {
  String _busca = '';
  FiltroAlunos? _filtro;
  int _limite = 60;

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
    final lista = [
      for (final a in rede.alunos)
        if (switch (filtro) {
              FiltroAlunos.todos => true,
              FiltroAlunos.infrequentes => a.infrequente(hoje),
              FiltroAlunos.bolsa => a.infrequente(hoje) && a.bolsaFamilia,
              FiltroAlunos.inclusao => a.inclusao != null,
              FiltroAlunos.transporte => a.transporte,
            } &&
            (busca.isEmpty || a.nome.toLowerCase().contains(busca) || a.responsavel.toLowerCase().contains(busca)))
          a,
    ];
    if (filtro == FiltroAlunos.infrequentes || filtro == FiltroAlunos.bolsa) {
      lista.sort((a, b) => a.frequencia.compareTo(b.frequencia));
    }
    final t = Theme.of(context).textTheme;
    return TelaPadrao(
      titulo: 'Alunos',
      subtitulo: '${Formato.inteiro(lista.length)} de ${Formato.inteiro(rede.totalAlunos)} alunos',
      passos: AlunosTela.passos,
      filhos: [
        AlvoAjuda(
          id: 'busca',
          child: TextField(
            decoration: const InputDecoration(prefixIcon: Icon(Icons.search_rounded), hintText: 'Buscar aluno ou responsável'),
            onChanged: (v) => setState(() {
              _busca = v;
              _limite = 60;
            }),
          ),
        ),
        AlvoAjuda(
          id: 'filtros',
          child: Wrap(
            spacing: Espaco.p,
            runSpacing: Espaco.p,
            children: [
              for (final f in FiltroAlunos.values)
                ChoiceChip(
                  label: Text(f.rotulo),
                  selected: filtro == f,
                  onSelected: (_) => setState(() {
                    _filtro = f;
                    _limite = 60;
                  }),
                ),
            ],
          ),
        ),
        AlvoAjuda(
          id: 'lista',
          child: Superficie(
            child: Column(
              children: [
                TabelaDados<Aluno>(
                  linhas: lista.take(_limite).toList(),
                  aoTocar: (a) => _ficha(context, a),
                  vazio: const EstadoVazio(titulo: 'Nenhum aluno', texto: 'Troque o filtro ou a busca.', icone: Icons.search_off_rounded),
                  colunas: [
                    ColunaTabela('Aluno', flex: 3, (a) => NomeComAvatar(a.nome, sub: 'Resp.: ${a.responsavel}')),
                    ColunaTabela('Escola e turma', flex: 3, (a) => Text(
                      '${rede.turma(a.turmaId).nome} · ${rede.escola(a.escolaId).nome.replaceFirst(RegExp(r'^(EMEB|Creche) '), '')}',
                      style: t.bodySmall,
                      overflow: TextOverflow.ellipsis,
                    )),
                    ColunaTabela('Frequência', alinharDireita: true, (a) => Etiqueta(Formato.porcento(a.frequencia), cor: corFrequencia(a.frequencia))),
                    ColunaTabela('Situação', flex: 2, alinharDireita: true, (a) => Wrap(
                      spacing: 4,
                      alignment: WrapAlignment.end,
                      children: [
                        if (a.inclusao != null) Etiqueta(a.inclusao!.condicao.rotulo, cor: Cores.inclusao),
                        if (a.bolsaFamilia) const Etiqueta('Bolsa Família', cor: Cores.info),
                        if (a.transporte) const Etiqueta('Transporte', cor: Cores.textoSuave),
                      ],
                    )),
                  ],
                ),
                if (lista.length > _limite)
                  Padding(
                    padding: const EdgeInsets.only(top: Espaco.g),
                    child: OutlinedButton(
                      onPressed: () => setState(() => _limite += 60),
                      child: Text('Mostrar mais (${Formato.inteiro(lista.length - _limite)} restantes)'),
                    ),
                  ),
              ],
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
        children: [SizedBox(width: 150, child: Text(r, style: t.bodySmall)), Expanded(child: Text(v, style: t.bodyMedium))],
      ),
    );
    showDialog<void>(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(Espaco.g),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Espaco.gg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NomeComAvatar(a.nome, sub: '${a.idadeEm(rede.hoje)} anos'),
                const SizedBox(height: Espaco.g),
                linha('Escola', rede.escola(a.escolaId).nome),
                linha('Turma', '${rede.turma(a.turmaId).nome} · ${rede.turma(a.turmaId).turno.rotulo}'),
                linha('Responsável', a.responsavel),
                linha('Frequência no ano', Formato.porcento(a.frequencia)),
                if (a.media != null) linha('Média do bimestre', Formato.decimal(a.media!)),
                linha('Bolsa Família', a.bolsaFamilia ? 'Sim (mínimo ${Formato.porcento(a.minimoBolsaFamilia(rede.hoje), casas: 0)})' : 'Não'),
                linha('Transporte escolar', a.transporte ? 'Sim' : 'Não'),
                if (i != null) ...[
                  const Divider(height: Espaco.gg),
                  Text('Educação inclusiva', style: t.titleMedium),
                  linha('Condição', '${i.condicao.rotulo}${i.temLaudo ? ' · com laudo' : ' · sem laudo'}'),
                  linha('PEI', i.temPei ? 'Em andamento · ${Formato.porcento(i.evolucaoPei, casas: 0)} das metas' : 'Ainda não tem'),
                  linha('Plano da saúde (PTI)', i.ptiSaude ?? 'Não recebido'),
                  linha('Apoio', [if (i.profissionalApoio) 'Profissional de apoio', if (i.aee) 'AEE'].join(' · ').ifVazio('—')),
                ],
                const SizedBox(height: Espaco.g),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Fechar')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

extension on String {
  String ifVazio(String alternativa) => isEmpty ? alternativa : this;
}
