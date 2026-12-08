import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../dominio/leitura.dart';

/// Etiquetas QR para imprimir e colar: uma por item (no produto ou na caixa)
/// e uma por endereço de prateleira. Lendo a etiqueta, o sistema já sabe o
/// que é e abre a entrada, a saída ou a ficha.
class EtiquetasTela extends ConsumerStatefulWidget {
  const EtiquetasTela({super.key});

  static const passos = [
    PassoAjuda(titulo: 'Etiquetas QR', texto: 'Imprima e cole: no produto (ou na caixa) e na frente de cada prateleira. Lendo a etiqueta com a câmera, o sistema abre o item na hora.'),
    PassoAjuda(alvo: 'tipo', titulo: 'Itens ou prateleiras', texto: 'A etiqueta do item leva o código (número) e a descrição. A da prateleira leva o estoque e o endereço (A-1).'),
    PassoAjuda(alvo: 'grade', titulo: 'Imprimir', texto: 'Filtre o que quer, depois use Imprimir do navegador (Ctrl P). Cada etiqueta tem o tamanho de um cartão pequeno.'),
  ];

  @override
  ConsumerState<EtiquetasTela> createState() => _EtiquetasTelaState();
}

class _EtiquetasTelaState extends ConsumerState<EtiquetasTela> {
  int _tipo = 0;
  String _busca = '';
  String? _local;

  @override
  Widget build(BuildContext context) {
    final cad = ref.watch(cadastrosProvider);
    final locais = [
      for (final l in cad.locaisAtivos)
        if (l.temPrateleiras) l,
    ];
    final local = locais.where((l) => l.codigo == _local).firstOrNull ?? (locais.isEmpty ? null : locais.first);
    final itens = [
      for (final i in cad.itens)
        if (i.ativo && RegrasCadastro.corresponde(i, _busca)) i,
    ];

    return TelaPadrao(
      titulo: 'Etiquetas QR',
      subtitulo: 'Para colar nos itens e nas prateleiras e ler com a câmera',
      passos: EtiquetasTela.passos,
      filhos: [
        AlvoAjuda(
          id: 'tipo',
          child: SeletorCapsulaFluida<int>(
            valorSelecionado: _tipo,
            itens: [
              ItemCapsula(valor: 0, rotulo: 'Itens', icone: Icons.inventory_2_outlined, badge: '${itens.length}'),
              ItemCapsula(valor: 1, rotulo: 'Prateleiras', icone: Icons.shelves, badge: '${local?.enderecos.length ?? 0}'),
            ],
            aoMudar: (v) => setState(() => _tipo = v),
          ),
        ),
        if (_tipo == 0)
          BarraFiltros(dica: 'Buscar item pelo número ou descrição', aoBuscar: (v) => setState(() => _busca = v))
        else if (locais.isNotEmpty)
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: local?.codigo,
            decoration: const InputDecoration(labelText: 'Estoque'),
            items: [for (final l in locais) DropdownMenuItem(value: l.codigo, child: Text(l.rotulo))],
            onChanged: (v) => setState(() => _local = v),
          ),
        AlvoAjuda(
          id: 'grade',
          child: Wrap(
            spacing: Espaco.m,
            runSpacing: Espaco.m,
            children: _tipo == 0
                ? [for (final i in itens) _Etiqueta(dado: Leitura.qrItem(i.codigo), grande: i.codigo, texto: i.descricao, rodape: i.categoria.nome)]
                : [
                    if (local != null)
                      for (final e in local.enderecos)
                        _Etiqueta(dado: Leitura.qrEndereco(local.codigo, e), grande: e, texto: local.nome, rodape: 'Corredor ${e.split('-').first} · nível ${e.split('-').last}'),
                  ],
          ),
        ),
      ],
    );
  }
}

class _Etiqueta extends StatelessWidget {
  const _Etiqueta({required this.dado, required this.grande, required this.texto, required this.rodape});
  final String dado;
  final String grande;
  final String texto;
  final String rodape;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Semantics(
      label: 'Etiqueta $grande, $texto',
      child: Container(
        width: 280,
        padding: const EdgeInsets.all(Espaco.m),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(Raio.m), boxShadow: Sombras.leve),
        child: Row(
          children: [
            QrImageView(data: dado, size: 96, padding: EdgeInsets.zero),
            const SizedBox(width: Espaco.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(grande, style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
                  Text(texto, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                  Text(rodape, style: t.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
