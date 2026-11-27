import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/escopo.dart';
import '../dados/providers.dart';
import '../dominio/modelos.dart';
import '../widgets/colunas_grade.dart';
import '../widgets/comum.dart';

/// Escolas da rede, com ocupação das vagas, frequência e média.
class EscolasTela extends ConsumerStatefulWidget {
  const EscolasTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Escolas da rede', texto: 'Todas as unidades municipais: creches, pré-escolas e escolas de ensino fundamental.'),
    PassoAjuda(alvo: 'tipos', titulo: 'Buscar e filtrar', texto: 'Busque pelo nome, bairro ou diretor (Ctrl K) e escolha o tipo: creche, pré-escola ou fundamental.'),
    PassoAjuda(
      alvo: 'lista',
      titulo: 'Ocupação e frequência',
      texto: 'A barra mostra quanto das vagas está ocupado. Escola com 100% não tem vaga: '
          'a matrícula automática procura outra perto. Toque na escola para ver as turmas.',
    ),
  ];

  @override
  ConsumerState<EscolasTela> createState() => _EscolasTelaState();
}

class _EscolasTelaState extends ConsumerState<EscolasTela> {
  TipoEscola? _tipo;
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final rede = ref.watch(escopoProvider).redeVisivel;
    final t = Theme.of(context).textTheme;
    final b = _busca.toLowerCase();
    final escolas = [
      for (final e in rede.escolas)
        if ((_tipo == null || e.tipo == _tipo) && (b.isEmpty || '${e.nome} ${e.bairro} ${e.diretor}'.toLowerCase().contains(b))) e,
    ];
    return TelaPadrao(
      titulo: 'Escolas',
      subtitulo: '${rede.escolas.length} unidades · ${Formato.inteiro(rede.totalAlunos)} alunos',
      passos: EscolasTela.passos,
      filhos: [
        AlvoAjuda(
          id: 'tipos',
          child: BarraFiltros(
            dica: 'Buscar escola, bairro ou diretor',
            aoBuscar: (v) => setState(() => _busca = v),
            rapidos: [
              const FiltroRapido('Todas'),
              for (final tipo in TipoEscola.values) FiltroRapido(tipo.descricao.split(' (').first),
            ],
            rapidoAtual: _tipo == null ? 0 : _tipo!.index + 1,
            aoMudarRapido: (i) => setState(() => _tipo = i == 0 ? null : TipoEscola.values[i - 1]),
          ),
        ),
        AlvoAjuda(
          id: 'lista',
          child: VisaoDados<Escola>(
            titulo: 'Unidades Escolares',
            itens: escolas,
            colunas: colunasEscolas(rede),
            chaveItem: (e) => e.id,
            aoTocarItem: (e) => _abrirTurmas(context, e),
            construtorCartoes: (context, itens) => ListaCartoes<Escola>(
              itens: itens,
              cartao: (e) {
                final o = rede.ocupacaoDa(e.id);
                final f = rede.frequenciaDa(e.id);
                final m = rede.mediaNotasDa(e.id);
                return CartaoItem(
                  inicio: Iniciais(e.nome.replaceFirst(RegExp(r'^(EMEF|EMEIF|EMEB|EMEI|Creche) (Municipal |Prof\.ª |Prof\. |Dr\. |Dona )?'), '')),
                  titulo: e.nome,
                  subtitulo: '${e.tipo.descricao} · ${e.bairro} · Direção: ${e.diretor}',
                  etiquetas: [
                    Etiqueta('${Formato.inteiro(rede.alunosDa(e.id).length)} alunos', cor: Cores.primaria),
                    Etiqueta('Frequência ${Formato.porcento(f)}', cor: corFrequencia(f)),
                    if (m != null) Etiqueta('Média ${Formato.decimal(m)}', cor: corMedia(m)),
                  ],
                  direita: SizedBox(
                    width: 150,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(o >= 1 ? 'Sem vagas' : 'Vagas ${Formato.porcento(o, casas: 0)} ocupadas', style: t.bodySmall),
                        const SizedBox(height: 6),
                        BarraProgresso(valor: o, cor: o >= 1 ? Cores.perigo : Cores.primaria),
                      ],
                    ),
                  ),
                  onTap: () => _abrirTurmas(context, e),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  void _abrirTurmas(BuildContext context, Escola e) {
    final rede = ref.read(redeProvider);
    mostrarModal<void>(
      context,
      titulo: e.nome,
      subtitulo: '${e.bairro} · Direção: ${e.diretor} · ${e.telefone}',
      acoes: (context) => [FilledButton(onPressed: () => Navigator.pop(context), child: const Text('Fechar'))],
      conteudo: (context) {
        final t = Theme.of(context).textTheme;
        return ListaCartoes<Turma>(
          itens: rede.turmasDa(e.id),
          cartao: (tu) {
            final n = rede.alunosDaTurma(tu.id).length;
            return CartaoItem(
              inicio: Iniciais(tu.nome),
              titulo: tu.nome,
              subtitulo: '${tu.turno.rotulo} · ${tu.professor}',
              direita: SizedBox(
                width: 130,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('$n de ${tu.vagas} vagas', style: t.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    BarraProgresso(valor: n / tu.vagas, cor: n >= tu.vagas ? Cores.perigo : Cores.primaria),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
