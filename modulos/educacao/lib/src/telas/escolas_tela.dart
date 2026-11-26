import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/modelos.dart';
import '../widgets/comum.dart';

/// Escolas da rede, com ocupação das vagas, frequência e média.
class EscolasTela extends ConsumerStatefulWidget {
  const EscolasTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Escolas da rede', texto: 'Todas as unidades municipais: creches, pré-escolas e escolas de ensino fundamental.'),
    PassoAjuda(alvo: 'tipos', titulo: 'Filtrar por tipo', texto: 'Escolha um tipo para ver só as creches, só a pré-escola ou só o fundamental.'),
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

  @override
  Widget build(BuildContext context) {
    final rede = ref.watch(redeProvider);
    final t = Theme.of(context).textTheme;
    final escolas = [for (final e in rede.escolas) if (_tipo == null || e.tipo == _tipo) e];
    return TelaPadrao(
      titulo: 'Escolas',
      subtitulo: '${rede.escolas.length} unidades · ${Formato.inteiro(rede.totalAlunos)} alunos',
      passos: EscolasTela.passos,
      filhos: [
        AlvoAjuda(
          id: 'tipos',
          child: Wrap(
            spacing: Espaco.p,
            children: [
              ChoiceChip(label: const Text('Todas'), selected: _tipo == null, onSelected: (_) => setState(() => _tipo = null)),
              for (final tipo in TipoEscola.values)
                ChoiceChip(
                  label: Text(tipo.descricao),
                  selected: _tipo == tipo,
                  onSelected: (_) => setState(() => _tipo = tipo),
                ),
            ],
          ),
        ),
        AlvoAjuda(
          id: 'lista',
          child: Superficie(
            child: TabelaDados<Escola>(
              linhas: escolas,
              aoTocar: (e) => _abrirTurmas(context, e),
              colunas: [
                ColunaTabela('Escola', flex: 4, (e) => NomeComAvatar(e.nome, sub: '${e.tipo.sigla} · ${e.bairro} · ${e.diretor}')),
                ColunaTabela('Alunos', (e) => Text(Formato.inteiro(rede.alunosDa(e.id).length))),
                ColunaTabela('Vagas ocupadas', flex: 2, (e) {
                  final o = rede.ocupacaoDa(e.id);
                  return Row(
                    children: [
                      Expanded(child: BarraProgresso(valor: o, cor: o >= 1 ? Cores.perigo : Cores.primaria)),
                      const SizedBox(width: Espaco.p),
                      Text(Formato.porcento(o, casas: 0), style: t.bodySmall),
                    ],
                  );
                }),
                ColunaTabela('Frequência', alinharDireita: true, (e) {
                  final f = rede.frequenciaDa(e.id);
                  return Etiqueta(Formato.porcento(f), cor: corFrequencia(f));
                }),
                ColunaTabela('Média', alinharDireita: true, (e) {
                  final m = rede.mediaNotasDa(e.id);
                  return m == null ? Text('—', style: t.bodySmall) : Etiqueta(Formato.decimal(m), cor: corMedia(m));
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _abrirTurmas(BuildContext context, Escola e) {
    final rede = ref.read(redeProvider);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: Cores.superficie,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: .7,
        builder: (context, rolagem) => ListView(
          controller: rolagem,
          padding: const EdgeInsets.fromLTRB(Espaco.gg, 0, Espaco.gg, Espaco.gg),
          children: [
            Text(e.nome, style: Theme.of(context).textTheme.titleLarge),
            Text('${e.bairro} · Direção: ${e.diretor} · ${e.telefone}', style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: Espaco.g),
            TabelaDados<Turma>(
              linhas: rede.turmasDa(e.id),
              colunas: [
                ColunaTabela('Turma', flex: 2, (t) => Text(t.nome, style: const TextStyle(fontWeight: FontWeight.w600))),
                ColunaTabela('Turno', (t) => Text(t.turno.rotulo)),
                ColunaTabela('Professor(a)', flex: 2, (t) => Text(t.professor)),
                ColunaTabela('Alunos', alinharDireita: true, (t) => Text('${rede.alunosDaTurma(t.id).length}/${t.vagas}')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
