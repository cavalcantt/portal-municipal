import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/bem.dart';
import '../widgets/celular_patrimonio.dart';
import '../widgets/formularios_bem.dart';

/// Etiqueta de alerta do bem: o que mais precisa de atenção primeiro.
({String texto, Color cor})? alertaDoBem(Bem b, DateTime hoje) {
  if (!b.ativo) return null;
  if (b.naoEncontrado) return (texto: 'Não encontrado', cor: Cores.perigo);
  if (b.situacao == SituacaoBem.semPlaqueta) return (texto: 'Sem plaqueta', cor: Cores.alerta);
  if (b.precisaConferir(hoje)) return (texto: 'Conferir', cor: Cores.info);
  return null;
}

String explicacaoAlerta(String texto) => switch (texto) {
  'Não encontrado' => 'O último inventário procurou e não achou o bem no lugar cadastrado.',
  'Sem plaqueta' => 'O bem tem número, mas a plaqueta ainda não foi impressa e colada.',
  _ => 'Sem conferência no inventário há mais de um ano.',
};

/// Lista de todos os bens, com busca por número, descrição, sala ou pessoa.
class BensTela extends ConsumerStatefulWidget {
  const BensTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Bens', texto: 'Todos os bens do grupo, de todas as empresas e filiais. Toque no bem para ver a ficha, a plaqueta e o histórico.'),
    PassoAjuda(alvo: 'novo', titulo: 'Novo bem', texto: 'O número de patrimônio (PAT-000001) sai sozinho. Depois é só imprimir a plaqueta com QR e colar no bem.'),
    PassoAjuda(
      alvo: 'lista',
      titulo: 'Alertas',
      texto: '"Sem plaqueta": falta colar a plaqueta. "Conferir": sem inventário há mais de um ano. "Não encontrado": o inventário não achou o bem.',
    ),
  ];

  @override
  ConsumerState<BensTela> createState() => _BensTelaState();
}

class _BensTelaState extends ConsumerState<BensTela> {
  int _rapido = 0;
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    // celular: a versão no padrão do estoque (mesmas regras)
    if (MediaQuery.sizeOf(context).width < Quebra.celular) return const BensCelular();
    final bens = ref.watch(bensProvider);
    final grupo = ref.watch(empresasGrupoProvider);
    final hoje = ref.watch(hojeProvider);
    final q = _busca.trim().toLowerCase();
    final lista = [
      for (final b in bens)
        if (switch (_rapido) {
              1 => b.situacao == SituacaoBem.semPlaqueta,
              2 => b.situacao == SituacaoBem.emManutencao,
              3 => !b.ativo,
              _ => b.ativo,
            } &&
            (q.isEmpty ||
                '${b.numero} ${b.descricao} ${b.lugar.filial} ${b.lugar.sala} ${b.lugar.responsavel} ${grupo.empresa(b.lugar.empresa)?.nome ?? ''} ${b.marca ?? ''}'.toLowerCase().contains(q)))
          b,
    ]..sort((a, b) => a.numero.compareTo(b.numero));
    int contar(bool Function(Bem) f) => bens.where(f).length;

    return TelaPadrao(
      titulo: 'Bens',
      subtitulo: 'Patrimônio das empresas e filiais do grupo',
      passos: BensTela.passos,
      filhos: [
        BarraFiltros(
          dica: 'Buscar por número, bem, sala ou responsável',
          aoBuscar: (v) => setState(() => _busca = v),
          rapidos: [
            FiltroRapido('Ativos', contagem: contar((b) => b.ativo)),
            FiltroRapido('Sem plaqueta', contagem: contar((b) => b.situacao == SituacaoBem.semPlaqueta)),
            FiltroRapido('Em manutenção', contagem: contar((b) => b.situacao == SituacaoBem.emManutencao)),
            FiltroRapido('Baixados', contagem: contar((b) => !b.ativo)),
          ],
          rapidoAtual: _rapido,
          aoMudarRapido: (v) => setState(() => _rapido = v),
        ),
        AlvoAjuda(
          id: 'novo',
          child: BarraAcoesLista(
            contagem: Formato.plural(lista.length, 'bem', 'bens'),
            acoes: [FilledButton.icon(onPressed: () => abrirCadastroBem(context, ref), icon: const Icon(Icons.add_rounded, size: 18), label: const Text('Novo bem'))],
          ),
        ),
        AlvoAjuda(
          id: 'lista',
          child: ListaCartoes<Bem>(
            itens: lista,
            vazio: const EstadoVazio(titulo: 'Nenhum bem', texto: 'Mude o filtro ou a busca.'),
            cartao: (b) {
              final alerta = alertaDoBem(b, hoje);
              return CartaoItem(
                inicio: Icon(b.categoria.icone, color: Theme.of(context).colorScheme.primary),
                titulo: '${b.numero} · ${b.descricao}',
                subtitulo: '${grupo.empresa(b.lugar.empresa)?.nome ?? b.lugar.empresa} · ${b.lugar.filial} · ${b.lugar.sala} · ${b.lugar.responsavel}',
                alerta: alerta,
                explicacaoAlerta: alerta == null ? null : explicacaoAlerta(alerta.texto),
                etiquetas: [
                  Etiqueta(b.situacao.rotulo, cor: b.situacao == SituacaoBem.emUso ? Cores.sucesso : (b.ativo ? Cores.alerta : Cores.textoSuave)),
                  Etiqueta('Hoje vale ${Formato.moeda(b.valorAtual(hoje))}', cor: Cores.textoSuave),
                ],
                onTap: () => context.go('/patrimonio/bem?n=${b.numero}'),
              );
            },
          ),
        ),
      ],
    );
  }
}
