import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/motor.dart';
import '../dominio/servicos.dart';
import 'apoio.dart';

/// Cartão de um serviço, no jeito dos apps de entrega: número grande, o kit,
/// a situação no canto, a trilha com todas as etapas numa linha só e a caixa
/// 3D ao lado. Embaixo, quando abriu e quanto de material foi.
class CartaoServico extends ConsumerWidget {
  const CartaoServico({super.key, required this.atendimento, required this.kit});
  final Atendimento atendimento;
  final KitServico? kit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = atendimento;
    final t = Theme.of(context).textTheme;
    final cad = ref.watch(cadastrosProvider);
    final concluido = a.etapa == EtapaAtendimento.concluido;
    final itens = kit?.linhas.length ?? 0;
    final forma = itens > 6 ? FormaCaixa3D.palete : (itens > 3 ? FormaCaixa3D.pilha : FormaCaixa3D.caixa);

    final situacao = !a.kitBaixado
        ? const EtiquetaAlerta('Sem baixa', cor: Cores.alerta, explicacao: 'O material ainda não saiu do estoque no sistema. Toque em "Baixar kit inteiro".')
        : Etiqueta(concluido ? 'Concluído' : a.etapa.rotulo, cor: concluido ? Cores.sucesso : Theme.of(context).colorScheme.primary);

    return Superficie(
      onTap: a.kitBaixado || kit == null ? null : () => confirmarBaixaKit(context, ref, a, kit!),
      padding: const EdgeInsets.fromLTRB(Espaco.g + 2, Espaco.g, Espaco.g, Espaco.g),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a.codigo, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800, letterSpacing: -.3)),
                    const SizedBox(height: 2),
                    Text('${kit?.nome ?? a.kit} · ${a.familia}', style: t.bodySmall),
                  ],
                ),
              ),
              const SizedBox(width: Espaco.p),
              situacao,
            ],
          ),
          const SizedBox(height: Espaco.g),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TrilhaPontos(
                      etapas: [for (final e in EtapaAtendimento.values) e.rotulo],
                      atual: a.etapa.index,
                      concluida: concluido,
                      iconeAtual: a.kitBaixado ? Icons.local_shipping_outlined : Icons.inventory_2_outlined,
                    ),
                    const SizedBox(height: Espaco.m),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _Ponta(titulo: Formato.data(a.abertura), texto: 'Aberto · ${nomeLocal(cad, a.sala)}'),
                        ),
                        const SizedBox(width: Espaco.p),
                        Expanded(
                          child: _Ponta(
                            titulo: a.kitBaixado ? Formato.moeda(a.custoBaixado!, casas: 0) : '$itens itens',
                            texto: a.kitBaixado ? 'Material baixado' : 'No kit, saem juntos',
                            direita: true,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Espaco.m),
              Caixa3D(forma: forma, tamanho: 76),
            ],
          ),
          if (!concluido) ...[
            const SizedBox(height: Espaco.m),
            if (!a.kitBaixado && kit != null)
              FilledButton.icon(onPressed: () => confirmarBaixaKit(context, ref, a, kit!), icon: const Icon(Icons.inventory_2_outlined, size: 18), label: const Text('Baixar kit inteiro'))
            else if (a.kitBaixado)
              OutlinedButton.icon(
                onPressed: () => ref.read(atendimentosProvider.notifier).avancar(a.codigo),
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                label: Text('Avançar para ${EtapaAtendimento.values[a.etapa.index + 1].rotulo.toLowerCase()}'),
              ),
          ],
        ],
      ),
    );
  }
}

class _Ponta extends StatelessWidget {
  const _Ponta({required this.titulo, required this.texto, this.direita = false});
  final String titulo;
  final String texto;
  final bool direita;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final alinhar = direita ? TextAlign.right : TextAlign.left;
    return Column(
      crossAxisAlignment: direita ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          titulo,
          textAlign: alinhar,
          style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        Text(texto, textAlign: alinhar, style: t.bodySmall),
      ],
    );
  }
}

/// Baixa do kit inteiro de uma vez: o pop-up mostra todos os itens juntos,
/// de qual lote cada um sai e o custo. Se faltar algo, nada sai.
Future<void> confirmarBaixaKit(BuildContext context, WidgetRef ref, Atendimento a, KitServico kit) async {
  final motor = ref.read(motorProvider);
  final cad = ref.read(cadastrosProvider);
  final local = ref.read(configuracaoProvider).localPadrao;
  final hoje = DateTime.now();
  final faltas = kit.faltas(motor, local: local, hoje: hoje);
  final baixou = await mostrarCartaoAcao<bool>(
    context,
    construir: (ctx) {
      final t = Theme.of(ctx).textTheme;
      return ConteudoCartaoAcao(
        ilustracao: Caixa3D(forma: kit.linhas.length > 6 ? FormaCaixa3D.palete : FormaCaixa3D.pilha, tamanho: 92),
        titulo: faltas.isEmpty ? 'Baixar o kit de ${a.codigo}' : 'Falta material no kit',
        texto: faltas.isEmpty
            ? '${kit.linhas.length} itens de ${kit.nome} saem juntos de ${nomeLocal(cad, local)}. Cada um sai do lote que vence primeiro.'
            : 'Nada vai sair até o material chegar. Peça a compra ou transfira de outro local.',
        miolo: Container(
          padding: const EdgeInsets.symmetric(horizontal: Espaco.g, vertical: Espaco.p),
          decoration: BoxDecoration(color: Cores.fundo, borderRadius: BorderRadius.circular(Raio.g)),
          child: Column(
            children: [
              for (final (i, l) in kit.linhas.indexed) ...[
                if (i > 0) const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: Espaco.p + 2),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(cad.item(l.item)?.descricao ?? l.item, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                            Text(_lotes(motor, l, local, hoje), style: t.bodySmall),
                          ],
                        ),
                      ),
                      const SizedBox(width: Espaco.m),
                      Text(
                        quantidadeCurta(cad, l.item, l.quantidade),
                        style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w800, color: faltas.any((f) => f.item == l.item) ? Cores.perigo : Cores.texto),
                      ),
                    ],
                  ),
                ),
              ],
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: Espaco.m),
                child: Row(
                  children: [
                    Expanded(child: Text('Custo de material', style: t.bodyMedium)),
                    Text(Formato.moeda(kit.custo(motor)), style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
            ],
          ),
        ),
        principal: faltas.isEmpty ? 'Baixar os ${kit.linhas.length} itens' : 'Falta ${faltas.length == 1 ? '1 item' : '${faltas.length} itens'}',
        aoPrincipal: faltas.isEmpty ? () => Navigator.pop(ctx, true) : null,
        secundario: 'Cancelar',
      );
    },
  );
  if (baixou != true || !context.mounted) return;
  ref.read(atendimentosProvider.notifier).baixarKit(a.codigo);
  await mostrarSucessoCaixa(
    context,
    forma: FormaCaixa3D.palete,
    titulo: 'Kit baixado!',
    texto: '${kit.linhas.length} itens saíram do estoque de uma vez. ${a.codigo} agora está em "${EtapaAtendimento.kitSeparado.rotulo}".',
    principal: 'Pronto',
  );
}

String _lotes(MotorEstoque m, LinhaKit l, String local, DateTime hoje) {
  try {
    final lotes = m.escolherLotes(l.item, local, l.quantidade, hoje: hoje).map((x) => x.lote).whereType<String>().toSet();
    return lotes.isEmpty ? 'Sai do saldo do local' : 'Lote ${lotes.join(', ')}';
  } on SaldoInsuficiente {
    return 'Sem saldo suficiente';
  }
}
