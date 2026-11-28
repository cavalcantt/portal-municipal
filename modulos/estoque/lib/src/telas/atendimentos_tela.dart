import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/servicos.dart';
import '../widgets/cartao_servico.dart';

/// Atendimentos: cada serviço com o kit do plano. Baixar o kit tira tudo do
/// estoque de uma vez e grava o custo do serviço.
class AtendimentosTela extends ConsumerStatefulWidget {
  const AtendimentosTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Atendimentos', texto: 'Cada serviço usa o kit do plano contratado. Ao baixar o kit, todos os itens saem do estoque juntos e o custo do serviço fica gravado.'),
    PassoAjuda(
      alvo: 'filtros',
      titulo: 'Em andamento primeiro',
      texto: 'A etiqueta "Sem baixa" pulsa nos serviços que ainda não tiraram o material do estoque: até a baixa, o saldo do sistema fica maior que o real.',
    ),
    PassoAjuda(
      alvo: 'lista',
      titulo: 'Trilha e baixa do kit',
      texto: 'A linha de pontos mostra todas as etapas de uma vez: aberto, kit separado, velório e concluído. "Baixar kit inteiro" mostra todos os itens juntos e de qual lote cada um sai, e tira tudo do estoque num toque só. Se faltar algo, nada é baixado e o sistema diz o que falta.',
    ),
  ];

  @override
  ConsumerState<AtendimentosTela> createState() => _AtendimentosTelaState();
}

class _AtendimentosTelaState extends ConsumerState<AtendimentosTela> {
  String _busca = '';
  int _rapido = 0;

  @override
  Widget build(BuildContext context) {
    final todos = ref.watch(atendimentosProvider);
    final kits = ref.watch(kitsProvider);
    final config = ref.watch(configuracaoProvider);
    final q = RegrasCadastro.normalizar(_busca.trim());
    KitServico? kit(String c) => kits.where((k) => k.codigo == c).firstOrNull;

    final lista = [
      for (final a in todos)
        if ((q.isEmpty || RegrasCadastro.normalizar('${a.codigo} ${a.familia} ${kit(a.kit)?.nome}').contains(q)) &&
            switch (_rapido) {
              1 => !a.kitBaixado,
              2 => a.etapa != EtapaAtendimento.concluido,
              3 => a.etapa == EtapaAtendimento.concluido,
              _ => true,
            })
          a,
    ];
    final mes = todos.where((a) => a.kitBaixado && DateTime.now().difference(a.abertura).inDays < 30).toList();
    final custoMedio = mes.isEmpty ? 0.0 : mes.fold(0.0, (s, a) => s + a.custoBaixado!) / mes.length;
    final receita = mes.fold(0.0, (s, a) => s + (kit(a.kit)?.precoVenda ?? 0));
    final custo = mes.fold(0.0, (s, a) => s + a.custoBaixado!);

    if (!config.usaServicos) {
      return TelaPadrao(
        titulo: config.servicos,
        passos: AtendimentosTela.passos,
        filhos: const [EstadoVazio(titulo: 'Baixa por serviço desligada', texto: 'Ligue em Configurações do estoque se a organização consome kits por serviço.', icone: Icons.toggle_off_outlined)],
      );
    }
    return TelaPadrao(
      titulo: config.servicos,
      subtitulo: 'Baixa do ${config.kit.toLowerCase()} de cada ${config.servico.toLowerCase()} e o custo de material',
      passos: AtendimentosTela.passos,
      filhos: [
        Grade(
          maxColunas: 3,
          larguraMinima: 220,
          filhos: [
            CartaoIndicador(rotulo: 'Serviços em 30 dias', valor: Formato.inteiro(mes.length), icone: Icons.assignment_outlined, detalhe: 'Com o kit baixado'),
            CartaoIndicador(rotulo: 'Custo médio de material', valor: Formato.moeda(custoMedio, casas: 0), icone: Icons.calculate_outlined, detalhe: 'Por serviço, pelo custo médio'),
            CartaoIndicador(
              rotulo: 'Material sobre o valor',
              valor: receita == 0 ? '-' : Formato.porcento(custo / receita),
              icone: Icons.pie_chart_outline_rounded,
              detalhe: 'Quanto do preço dos planos vai em material',
            ),
          ],
        ),
        AlvoAjuda(
          id: 'filtros',
          child: BarraFiltros(
            dica: 'Buscar atendimento, família ou plano',
            aoBuscar: (v) => setState(() => _busca = v),
            rapidos: [
              FiltroRapido('Todos', contagem: todos.length),
              FiltroRapido('Sem baixa', contagem: todos.where((a) => !a.kitBaixado).length),
              FiltroRapido('Em andamento', contagem: todos.where((a) => a.etapa != EtapaAtendimento.concluido).length),
              const FiltroRapido('Concluídos'),
            ],
            rapidoAtual: _rapido,
            aoMudarRapido: (v) => setState(() => _rapido = v),
          ),
        ),
        AlvoAjuda(
          id: 'lista',
          child: ListaCartoes<Atendimento>(
            itens: lista,
            porPagina: 20,
            vazio: const EstadoVazio(titulo: 'Nenhum atendimento', texto: 'Mude a busca ou o filtro.'),
            cartao: (a) => CartaoServico(atendimento: a, kit: kit(a.kit)),
          ),
        ),
      ],
    );
  }
}
