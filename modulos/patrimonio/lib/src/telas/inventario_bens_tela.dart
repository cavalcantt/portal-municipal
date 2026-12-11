import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/bem.dart';
import '../widgets/celular_patrimonio.dart';

/// Inventário do patrimônio, filial por filial: ler a plaqueta (ou digitar o
/// número) de cada bem que está lá. O que sobrar sem leitura é procurado.
class InventarioBensTela extends ConsumerStatefulWidget {
  const InventarioBensTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Inventário', texto: 'Uma volta pela filial conferindo os bens. Comece escolhendo a filial.'),
    PassoAjuda(alvo: 'ler', titulo: 'Ler a plaqueta', texto: 'Leia o QR da plaqueta com o leitor ou digite o número (PAT-000012 ou só 12) e confirme.'),
    PassoAjuda(alvo: 'faltam', titulo: 'O que falta', texto: 'Os bens da filial ainda não conferidos neste inventário. Se procurou e não achou, toque em "Não achei": o bem fica marcado em vermelho.'),
  ];

  @override
  ConsumerState<InventarioBensTela> createState() => _InventarioBensTelaState();
}

class _InventarioBensTelaState extends ConsumerState<InventarioBensTela> {
  String? _filial;
  final _leitura = TextEditingController();

  /// Quando começou o inventário: conta como conferido o que foi lido depois.
  final _inicio = DateTime.now();

  @override
  void dispose() {
    _leitura.dispose();
    super.dispose();
  }

  void _ler(List<Bem> daFilial) {
    final numero = RegrasPatrimonio.numeroDoTexto(_leitura.text);
    final bem = daFilial.where((b) => b.numero == numero).firstOrNull;
    final outro = ref.read(bensProvider).where((b) => b.numero == numero).firstOrNull;
    final msg = switch ((numero, bem, outro)) {
      (null, _, _) => 'Número não reconhecido.',
      (_, null, null) => '$numero não existe no cadastro.',
      (_, null, final Bem o) => '$numero está cadastrado em ${o.lugar.filial} · ${o.lugar.sala}. Transfira o bem se ele mudou de lugar.',
      (_, final Bem b, _) => () {
        ref.read(bensProvider.notifier).conferir(b.numero);
        return '${b.numero} conferido: ${b.descricao}.';
      }(),
    };
    _leitura.clear();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    // celular: a versão no padrão do estoque (mesmas regras)
    if (MediaQuery.sizeOf(context).width < Quebra.celular) return const InventarioBensCelular();
    final grupo = ref.watch(empresasGrupoProvider);
    final filial = _filial ?? grupo.central;
    final daFilial = [for (final b in ref.watch(bensProvider)) if (b.ativo && b.lugar.filial == filial) b];
    bool conferido(Bem b) => b.conferidoEm != null && !b.conferidoEm!.isBefore(_inicio);
    final faltam = [for (final b in daFilial) if (!conferido(b)) b]..sort((a, b) => a.lugar.sala.compareTo(b.lugar.sala));
    final feitos = daFilial.length - faltam.length;

    return TelaPadrao(
      titulo: 'Inventário de bens',
      subtitulo: 'Conferir, filial por filial, se cada bem está onde o cadastro diz',
      passos: InventarioBensTela.passos,
      filhos: [
        Secao(
          titulo: 'Filial',
          subtitulo: '$feitos de ${daFilial.length} conferidos neste inventário',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<String>(
                isExpanded: true,
                initialValue: filial,
                decoration: const InputDecoration(labelText: 'Filial'),
                items: [for (final p in grupo.pontosApoio) DropdownMenuItem(value: p, child: Text(p))],
                onChanged: (v) => setState(() => _filial = v),
              ),
              const SizedBox(height: Espaco.m),
              LinearProgressIndicator(value: daFilial.isEmpty ? 0 : feitos / daFilial.length, minHeight: 8, borderRadius: BorderRadius.circular(Raio.total)),
            ],
          ),
        ),
        AlvoAjuda(
          id: 'ler',
          child: Secao(
            titulo: 'Ler a plaqueta',
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _leitura,
                    autofocus: true,
                    onSubmitted: (_) => _ler(daFilial),
                    decoration: const InputDecoration(labelText: 'QR ou número do patrimônio', prefixIcon: Icon(Icons.qr_code_scanner_rounded)),
                  ),
                ),
                const SizedBox(width: Espaco.m),
                FilledButton(onPressed: () => _ler(daFilial), child: const Text('Conferir')),
              ],
            ),
          ),
        ),
        AlvoAjuda(
          id: 'faltam',
          child: Secao(
            titulo: 'Faltam conferir',
            subtitulo: Formato.plural(faltam.length, 'bem', 'bens'),
            child: faltam.isEmpty
                ? const EstadoVazio(titulo: 'Filial conferida', texto: 'Todos os bens desta filial foram lidos neste inventário.', icone: Icons.task_alt_rounded)
                : ListaCartoes<Bem>(
                    itens: faltam,
                    cartao: (b) => CartaoItem(
                      inicio: Icon(b.categoria.icone, color: Theme.of(context).colorScheme.primary),
                      titulo: '${b.numero} · ${b.descricao}',
                      subtitulo: '${b.lugar.sala} · ${b.lugar.responsavel}',
                      alerta: b.naoEncontrado ? (texto: 'Não encontrado', cor: Cores.perigo) : null,
                      explicacaoAlerta: b.naoEncontrado ? 'Já marcado como não encontrado.' : null,
                      onTap: () => context.go('/patrimonio/bem?n=${b.numero}'),
                      // os botões ficam embaixo: no celular não cabem ao lado do texto
                      detalhe: Wrap(
                        alignment: WrapAlignment.end,
                        spacing: Espaco.p,
                        children: [
                          TextButton(onPressed: () => ref.read(bensProvider.notifier).marcarNaoEncontrado(b.numero), child: const Text('Não achei')),
                          FilledButton.tonal(onPressed: () => ref.read(bensProvider.notifier).conferir(b.numero), child: const Text('Achei')),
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
