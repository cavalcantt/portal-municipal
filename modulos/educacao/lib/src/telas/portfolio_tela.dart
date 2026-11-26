import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/portfolio_demo.dart';
import '../dominio/portfolio.dart';

/// 018 · Portfólio Infantil (BNCC): registros por Campo de Experiência e leitura imersiva.
class PortfolioTela extends ConsumerStatefulWidget {
  const PortfolioTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Portfólio Infantil (BNCC)',
      texto: 'Registros ilustrados do desenvolvimento na creche e pré-escola organizados pelos cinco Campos de Experiência da BNCC.',
    ),
    PassoAjuda(alvo: 'resumo', titulo: 'Cobertura BNCC', texto: 'Acompanhe quantos registros foram publicados e o envolvimento das famílias.'),
    PassoAjuda(alvo: 'modo', titulo: 'Mural ou cobertura', texto: 'Use a cápsula fluida 3D para alternar entre o mural de atividades e o gráfico de cobertura por campo.'),
    PassoAjuda(alvo: 'filtros', titulo: 'Filtrar e cadastrar', texto: 'Pesquise por criança ou habilidade BNCC, ou toque em "Novo registro" para incluir uma vivência em passos.'),
  ];

  @override
  ConsumerState<PortfolioTela> createState() => _PortfolioTelaState();
}

class _PortfolioTelaState extends ConsumerState<PortfolioTela> {
  int _visao = 0;
  int _rapido = 0;
  String _busca = '';
  String _ordenacao = 'Mais recentes';
  Map<String, Set<String>> _multi = {};

  @override
  Widget build(BuildContext context) {
    final registros = ref.watch(portfolioProvider);
    final hoje = ref.watch(hojeProvider);
    final t = Theme.of(context).textTheme;
    final camposSel = _multi['Campo BNCC'] ?? const <String>{};
    final escolasSel = _multi['Escola'] ?? const <String>{};
    final q = _busca.trim().toLowerCase();

    final filtrados = [
      for (final r in registros)
        if ((_rapido == 0 ||
                (_rapido == 1 && r.compartilhadoFamilia) ||
                (_rapido == 2 && !r.compartilhadoFamilia) ||
                (_rapido == 3 && r.campo == CampoExperienciaBncc.tracosSons)) &&
            (camposSel.isEmpty || camposSel.contains(r.campo.titulo)) &&
            (escolasSel.isEmpty || escolasSel.contains(r.escolaNome)) &&
            (q.isEmpty ||
                r.alunoNome.toLowerCase().contains(q) ||
                r.titulo.toLowerCase().contains(q) ||
                r.habilidadeBncc.toLowerCase().contains(q)))
          r,
    ];

    switch (_ordenacao) {
      case 'Criança (A-Z)':
        filtrados.sort((a, b) => a.alunoNome.compareTo(b.alunoNome));
      case 'Campo BNCC':
        filtrados.sort((a, b) => a.campo.sigla.compareTo(b.campo.sigla));
      case 'Mais recentes':
      default:
        filtrados.sort((a, b) => b.data.compareTo(a.data));
    }

    final cobertura = coberturaPorCampoBncc(registros);
    final maxCampo = cobertura.values.fold(1, (a, b) => a > b ? a : b);
    final camposCobertos = cobertura.values.where((v) => v > 0).length;
    final compartilhados = registros.where((r) => r.compartilhadoFamilia).length;
    final escolas = {for (final r in registros) r.escolaNome}.toList()..sort();

    return TelaPadrao(
      titulo: 'Portfólio Infantil (BNCC)',
      subtitulo: 'Creches e EMEIs · ${registros.length} vivências registradas pelos 5 Campos de Experiência',
      passos: PortfolioTela.passos,
      acoes: [
        FilledButton.icon(
          onPressed: () => _novoRegistro(context, hoje),
          icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
          label: const Text('Novo registro'),
        ),
      ],
      filhos: [
        AlvoAjuda(
          id: 'resumo',
          child: Grade(
            filhos: [
              CartaoIndicador(
                rotulo: 'Registros publicados',
                valor: Formato.inteiro(registros.length),
                variacao: '↑ 18% mês',
                detalhe: 'em ${escolas.length} unidades',
                icone: Icons.auto_awesome_mosaic_outlined,
                cor: Cores.primaria,
              ),
              CartaoIndicador(
                rotulo: 'Campos BNCC ativos',
                valor: '$camposCobertos de 5',
                detalhe: 'equilíbrio curricular',
                icone: Icons.pie_chart_outline_rounded,
                cor: Cores.sucesso,
              ),
              CartaoIndicador(
                rotulo: 'Enviados às famílias',
                valor: Formato.inteiro(compartilhados),
                detalhe: 'no app da família',
                icone: Icons.family_restroom_outlined,
                cor: Cores.inclusao,
              ),
              CartaoIndicador(
                rotulo: 'Pendentes de envio',
                valor: Formato.inteiro(registros.length - compartilhados),
                detalhe: 'aguardando revisão',
                icone: Icons.mark_chat_unread_outlined,
                cor: Cores.alerta,
              ),
            ],
          ),
        ),
        BlocoLeituraIA(
          resumo: 'Os 5 Campos de Experiência da BNCC possuem registros ativos neste bimestre. '
              'Há equilíbrio entre atividades motoras, artísticas e de oralidade, com ${registros.length - compartilhados} registros prontos para liberar às famílias.',
          nivel: (registros.length - compartilhados) > 4 ? NivelLeituraIA.medio : NivelLeituraIA.baixo,
          pontosChave: [
            'Destaque: Traços, sons, cores e formas (${cobertura[CampoExperienciaBncc.tracosSons]} vivências)',
            'Engajamento familiar: ${Formato.porcento(registros.isEmpty ? 0 : compartilhados / registros.length, casas: 0)}',
          ],
        ),
        AlvoAjuda(
          id: 'modo',
          child: SeletorCapsulaFluida<int>(
            valorSelecionado: _visao,
            corDestaque: Cores.inclusao,
            itens: const [
              ItemCapsula(valor: 0, rotulo: 'Mural de Vivências', icone: Icons.grid_view_rounded),
              ItemCapsula(valor: 1, rotulo: 'Cobertura BNCC', icone: Icons.bar_chart_rounded),
            ],
            aoMudar: (v) => setState(() => _visao = v),
          ),
        ),
        AlvoAjuda(
          id: 'filtros',
          child: BarraFiltros(
            dica: 'Buscar criança, vivência ou habilidade BNCC',
            aoBuscar: (v) => setState(() => _busca = v),
            rapidos: const [
              FiltroRapido('Todos'),
              FiltroRapido('No app da família'),
              FiltroRapido('Rascunho escola'),
              FiltroRapido('Artes & Traços'),
            ],
            rapidoAtual: _rapido,
            aoMudarRapido: (i) => setState(() => _rapido = i),
            grupos: [
              GrupoFiltro('Campo BNCC', [for (final c in CampoExperienciaBncc.values) c.titulo]),
              GrupoFiltro('Escola', escolas),
            ],
            selecionados: _multi,
            aoMudarSelecionados: (m) => setState(() => _multi = m),
            opcoesOrdenacao: const ['Mais recentes', 'Criança (A-Z)', 'Campo BNCC'],
            ordenacaoAtual: _ordenacao,
            aoMudarOrdenacao: (o) => setState(() => _ordenacao = o),
            aoExportarExcel: () => _exportar(context, filtrados, 'Excel'),
            aoExportarPdf: () => _exportar(context, filtrados, 'PDF'),
          ),
        ),
        if (_visao == 1)
          Superficie(
            child: LayoutBuilder(
              builder: (_, c) {
                final barras = BarrasHorizontais(
                  larguraRotulo: 220,
                  itens: [
                    for (final campo in CampoExperienciaBncc.values)
                      ItemGrafico(
                        '${campo.sigla} · ${campo.titulo}',
                        (cobertura[campo] ?? 0) / maxCampo,
                        texto: '${cobertura[campo] ?? 0} reg.',
                        cor: campo.cor,
                      ),
                  ],
                );
                final medidor = Medidor3D(
                  valor: camposCobertos / 5,
                  rotulo: 'Cobertura BNCC',
                  subtitulo: '$camposCobertos de 5 campos atendidos',
                  cor: Cores.inclusao,
                );
                if (c.maxWidth < 760) {
                  return Column(children: [medidor, const SizedBox(height: Espaco.g), barras]);
                }
                return Row(
                  children: [
                    medidor,
                    const SizedBox(width: Espaco.xg),
                    Expanded(child: barras),
                  ],
                );
              },
            ),
          )
        else
          ListaCartoes<RegistroPortfolio>(
            itens: filtrados,
            vazio: const EstadoVazio(
              titulo: 'Nenhum registro encontrado',
              texto: 'Ajuste os filtros ou publique uma nova vivência infantil.',
              icone: Icons.auto_stories_outlined,
            ),
            cartao: (r) => CartaoItem(
              inicio: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: r.campo.cor.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(Raio.m),
                ),
                child: Icon(r.campo.icone, color: r.campo.cor, size: 22),
              ),
              titulo: '${r.titulo} · ${r.alunoNome}',
              subtitulo: '${r.escolaNome} (${r.turmaNome}) · ${r.professor} · ${Formato.diaMes(r.data)}',
              alerta: r.compartilhadoFamilia ? null : (texto: 'Aguardando envio', cor: Cores.alerta),
              explicacaoAlerta: 'Registro revisado na creche e pronto para liberar no aplicativo da família.',
              etiquetas: [
                Etiqueta('${r.campo.sigla} · ${r.campo.titulo}', cor: r.campo.cor),
                Etiqueta(r.medalha, cor: Cores.sucesso, icone: Icons.workspace_premium_outlined),
              ],
              direita: Text(r.codigo, style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: Cores.primaria)),
              onTap: () => _abrirLeitorImersivo(context, r),
            ),
          ),
      ],
    );
  }

  void _abrirLeitorImersivo(BuildContext context, RegistroPortfolio r) {
    var escalaFonte = 1.0;
    mostrarModal<void>(
      context,
      titulo: r.titulo,
      subtitulo: '${r.alunoNome} · ${r.turmaNome} · ${Formato.data(r.data)}',
      conteudo: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) {
          final t = Theme.of(ctx).textTheme;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Etiqueta(r.campo.titulo, cor: r.campo.cor, icone: r.campo.icone),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Tamanho do texto: '),
                      IconButton(
                        tooltip: 'Diminuir fonte',
                        onPressed: escalaFonte > 0.9 ? () => setModal(() => escalaFonte -= 0.15) : null,
                        icon: const Icon(Icons.text_decrease_rounded),
                      ),
                      IconButton(
                        tooltip: 'Aumentar fonte',
                        onPressed: escalaFonte < 1.5 ? () => setModal(() => escalaFonte += 0.15) : null,
                        icon: const Icon(Icons.text_increase_rounded),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: Espaco.m),
              Container(
                padding: const EdgeInsets.all(Espaco.gg),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFDF7),
                  borderRadius: BorderRadius.circular(Raio.g),
                  border: Border.all(color: Cores.borda),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.relato, style: t.bodyLarge?.copyWith(fontSize: 15.5 * escalaFonte, height: 1.6)),
                    const SizedBox(height: Espaco.g),
                    Etiqueta('Objetivo BNCC: ${r.habilidadeBncc}', cor: Cores.primaria),
                  ],
                ),
              ),
              const SizedBox(height: Espaco.g),
              CartaoDestaque3D(
                titulo: 'Conquista da criança: ${r.medalha}',
                subtitulo: 'Registrado por ${r.professor} em ${r.escolaNome}',
                cor: Cores.sucesso,
                emblema: const Emblema3D(assetNome: 'sucesso.png', iconeFallback: Icons.emoji_events_rounded, tamanho: 52),
              ),
            ],
          );
        },
      ),
      acoes: (ctx) => [
        TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Fechar')),
        FilledButton.icon(
          onPressed: () {
            ref.read(portfolioProvider.notifier).alternarCompartilhamento(r.id);
            Navigator.of(ctx).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(r.compartilhadoFamilia ? 'Registro ocultado do app.' : 'Enviado para o app da família!')),
            );
          },
          icon: const Icon(Icons.send_rounded, size: 18),
          label: Text(r.compartilhadoFamilia ? 'Já enviado à família' : 'Enviar à família'),
        ),
      ],
    );
  }

  Future<void> _novoRegistro(BuildContext context, DateTime hoje) async {
    var aluno = 'Sofia Andrade Lima';
    var escola = 'Creche Dona Emília';
    var campo = CampoExperienciaBncc.tracosSons;
    final tituloCtrl = TextEditingController();
    final relatoCtrl = TextEditingController();

    final ok = await mostrarCadastroEmPassos(
      context,
      titulo: 'Novo registro no Portfólio',
      subtitulo: 'Educação Infantil · Campos de Experiência BNCC',
      preenchimentoRapido: () {
        tituloCtrl.text = 'Construção de cidade em blocos e papelão';
        relatoCtrl.text = 'Criou pontes e casinhas em grupo, negociando peças e nomeando espaços da escola.';
      },
      passos: [
        PassoCadastro(
          titulo: 'Criança e campo',
          construir: (ctx) => StatefulBuilder(
            builder: (ctx, setS) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: aluno,
                  decoration: const InputDecoration(labelText: 'Criança'),
                  items: const [
                    DropdownMenuItem(value: 'Sofia Andrade Lima', child: Text('Sofia Andrade Lima · Berçário II A')),
                    DropdownMenuItem(value: 'Helena Ribeiro Souza', child: Text('Helena Ribeiro Souza · Pré I A')),
                    DropdownMenuItem(value: 'Pedro Henrique Alves', child: Text('Pedro Henrique Alves · Pré II A')),
                  ],
                  onChanged: (v) => setS(() {
                    aluno = v ?? aluno;
                    escola = aluno.contains('Helena') ? 'EMEI Profª Maria Cecília' : 'Creche Dona Emília';
                  }),
                ),
                const SizedBox(height: Espaco.m),
                DropdownButtonFormField<CampoExperienciaBncc>(
                  initialValue: campo,
                  decoration: const InputDecoration(labelText: 'Campo de Experiência (BNCC)'),
                  items: [
                    for (final c in CampoExperienciaBncc.values)
                      DropdownMenuItem(value: c, child: Text('${c.sigla} · ${c.titulo}')),
                  ],
                  onChanged: (v) => setS(() => campo = v ?? campo),
                ),
              ],
            ),
          ),
        ),
        PassoCadastro(
          titulo: 'Vivência e relato',
          construir: (_) => Column(
            children: [
              TextField(controller: tituloCtrl, decoration: const InputDecoration(labelText: 'Título da atividade')),
              const SizedBox(height: Espaco.m),
              TextField(controller: relatoCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Observação pedagógica')),
            ],
          ),
        ),
        PassoCadastro(
          titulo: 'Revisão',
          construir: (_) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Criança: $aluno ($escola)'),
              Text('Campo: ${campo.sigla} · ${campo.titulo}'),
              Text('Título: ${tituloCtrl.text.isEmpty ? 'Vivência lúdica' : tituloCtrl.text}'),
            ],
          ),
        ),
      ],
      aoConcluir: () async {
        ref.read(portfolioProvider.notifier).adicionar(
              RegistroPortfolio(
                id: 'port-${DateTime.now().millisecondsSinceEpoch}',
                codigo: 'PORT-${200 + ref.read(portfolioProvider).length}',
                alunoId: 'al-novo',
                alunoNome: aluno,
                escolaNome: escola,
                turmaNome: 'Turma A',
                campo: campo,
                titulo: tituloCtrl.text.trim().isEmpty ? 'Vivência de exploração sensorial' : tituloCtrl.text.trim(),
                relato: relatoCtrl.text.trim().isEmpty ? 'Criança participou com entusiasmo da proposta pedagógica.' : relatoCtrl.text.trim(),
                habilidadeBncc: 'EI03${campo.sigla}01 · Participar e expressar vivências no grupo.',
                data: hoje,
                professor: 'Profª Camila Tavares',
                medalha: 'Explorador Criativo',
                compartilhadoFamilia: true,
              ),
            );
      },
    );
    tituloCtrl.dispose();
    relatoCtrl.dispose();
    if (ok == true && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Registro adicionado ao portfólio e enviado à família!')),
      );
    }
  }

  void _exportar(BuildContext context, List<RegistroPortfolio> itens, String formato) {
    mostrarPreviaExportacaoModal(
      context,
      titulo: 'Portfólio Infantil (BNCC)',
      subtitulo: '${itens.length} registros · Formato: $formato',
      colunas: const ['Código', 'Criança', 'Escola', 'Campo BNCC', 'Título', 'Data'],
      linhas: [
        for (final r in itens) [r.codigo, r.alunoNome, r.escolaNome, '${r.campo.sigla} · ${r.campo.titulo}', r.titulo, Formato.data(r.data)],
      ],
    );
  }
}
