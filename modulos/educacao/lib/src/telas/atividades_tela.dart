import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/atividades_rede_demo.dart';
import '../dados/escopo.dart';
import '../dominio/atividades_rede.dart';

/// Biblioteca única de atividades compartilhada entre Portal, App do Professor e EducaIn Família.
class AtividadesBibliotecaTela extends ConsumerStatefulWidget {
  const AtividadesBibliotecaTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Biblioteca única de atividades',
      texto: 'Catálogo compartilhado entre Portal da Prefeitura, App do Professor e EducaIn Família. '
          'Cada atividade traz a versão comum para a turma e a versão adaptada para alunos com PEI.',
    ),
    PassoAjuda(alvo: 'filtros', titulo: 'Filtrar por área ou BNCC', texto: 'Busque por tema, meta do PEI ou habilidade BNCC e filtre as atividades adaptadas.'),
    PassoAjuda(alvo: 'lista', titulo: 'Enviar e acompanhar', texto: 'Veja quantas famílias já concluíram em casa no EducaIn Família e aprove atividades da rede.'),
  ];

  @override
  ConsumerState<AtividadesBibliotecaTela> createState() => _AtividadesBibliotecaTelaState();
}

class _AtividadesBibliotecaTelaState extends ConsumerState<AtividadesBibliotecaTela> {
  int _rapido = 0;
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final atividades = ref.watch(atividadesRedeProvider);
    final escopo = ref.watch(escopoProvider);
    final t = Theme.of(context).textTheme;
    final q = _busca.trim().toLowerCase();

    final filtradas = [
      for (final a in atividades)
        if ((_rapido == 0 ||
                (_rapido == 1 && a.aprovadaRede) ||
                (_rapido == 2 && !a.aprovadaRede) ||
                (_rapido == 3 && a.area == AreaAtividade.regulacao)) &&
            (q.isEmpty ||
                a.titulo.toLowerCase().contains(q) ||
                a.area.rotulo.toLowerCase().contains(q) ||
                a.bncc.any((b) => b.toLowerCase().contains(q)) ||
                a.metaPeiSugerida.toLowerCase().contains(q)))
          a,
    ];

    final aprovadas = atividades.where((a) => a.aprovadaRede).length;
    final concluidasCasa = atividades.fold(0, (s, a) => s + a.feitasEmCasa);
    final enviadas = atividades.fold(0, (s, a) => s + a.enviadasTurma);

    return TelaPadrao(
      titulo: 'Biblioteca de atividades',
      subtitulo: 'Catálogo único com versão regular e versão adaptada PEI · sincronizado com EducaIn Família',
      passos: AtividadesBibliotecaTela.passos,
      filhos: [
        Grade(
          filhos: [
            CartaoIndicador(rotulo: 'Atividades na rede', valor: '${atividades.length}', detalhe: '$aprovadas aprovadas', icone: Icons.local_library_outlined, cor: Cores.primaria),
            CartaoIndicador(rotulo: 'Adaptadas para PEI', valor: '${atividades.length}', detalhe: 'com passos curtos', icone: Icons.diversity_1_outlined, cor: Cores.inclusao),
            CartaoIndicador(rotulo: 'Enviadas às turmas', valor: '$enviadas', detalhe: 'pelo portal e professor', icone: Icons.send_outlined, cor: Cores.info),
            CartaoIndicador(rotulo: 'Feitas em casa', valor: '$concluidasCasa', detalhe: 'retorno no EducaIn Família', icone: Icons.home_outlined, cor: Cores.sucesso),
          ],
        ),
        AlvoAjuda(
          id: 'filtros',
          child: BarraFiltros(
            dica: 'Buscar atividade, habilidade BNCC ou meta do PEI',
            aoBuscar: (v) => setState(() => _busca = v),
            rapidos: const [
              FiltroRapido('Todas'),
              FiltroRapido('Aprovadas'),
              FiltroRapido('Aguardando aprovação'),
              FiltroRapido('Regulação / TEA'),
            ],
            rapidoAtual: _rapido,
            aoMudarRapido: (i) => setState(() => _rapido = i),
          ),
        ),
        AlvoAjuda(
          id: 'lista',
          child: ListaCartoes<AtividadeBiblioteca>(
            itens: filtradas,
            vazio: const EstadoVazio(titulo: 'Nenhuma atividade', texto: 'Ajuste o filtro ou a busca por BNCC.'),
            cartao: (a) => CartaoItem(
              inicio: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Color.lerp(Cores.superficie, a.area.cor, 0.14),
                  borderRadius: BorderRadius.circular(Raio.m),
                ),
                child: Icon(a.area.icone, color: a.area.cor),
              ),
              titulo: a.titulo,
              subtitulo: '${a.area.rotulo} · ${a.faixaEtaria} · ${a.duracaoMinutos} min · ${a.bncc.join(', ')}\n'
                  'Versão adaptada PEI: ${a.versaoAdaptadaPei}',
              alerta: a.aprovadaRede ? null : (texto: 'Aguardando aprovação', cor: Cores.alerta),
              explicacaoAlerta: 'Atividade cadastrada para revisão da coordenação antes de liberar para toda a rede.',
              etiquetas: [
                Etiqueta('${a.feitasEmCasa}/${a.enviadasTurma} feitas em casa', cor: Cores.sucesso),
                Etiqueta(a.metaPeiSugerida, cor: Cores.inclusao),
              ],
              direita: Wrap(
                spacing: Espaco.p,
                children: [
                  if (!a.aprovadaRede && escopo.podeAprovarPlanoAula)
                    OutlinedButton(
                      onPressed: () => ref.read(atividadesRedeProvider.notifier).aprovar(a.id),
                      child: const Text('Aprovar'),
                    ),
                  FilledButton.tonal(
                    onPressed: () {
                      ref.read(atividadesRedeProvider.notifier).enviarParaTurma(a.id);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Atividade "${a.titulo}" enviada para a turma e EducaIn Família.')),
                      );
                    },
                    child: const Text('Enviar'),
                  ),
                ],
              ),
              onTap: () => mostrarModal<void>(
                context,
                titulo: a.titulo,
                subtitulo: '${a.area.rotulo} · ${a.faixaEtaria} · BNCC: ${a.bncc.join(', ')}',
                conteudo: (_) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Objetivo: ${a.objetivo}', style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: Espaco.m),
                    Text('Passos curtos (${a.passos.length})', style: t.titleSmall),
                    const SizedBox(height: Espaco.p),
                    for (var i = 0; i < a.passos.length; i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text('${i + 1}. ${a.passos[i]}'),
                      ),
                    const SizedBox(height: Espaco.m),
                    Aviso(
                      titulo: 'Adaptação automática para aluno com PEI',
                      texto: a.versaoAdaptadaPei,
                      cor: Cores.inclusao,
                      icone: Icons.diversity_1_outlined,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
