import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/unidades_demo.dart';
import '../dominio/unidades.dart';
import '../widgets/colunas_grade_extra.dart';

/// 029 · Almoxarifado e patrimônio escolar com acurácia 3D, NF-e OCR e etiqueta QR/NFC.
class AlmoxarifadoTela extends ConsumerStatefulWidget {
  const AlmoxarifadoTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Almoxarifado e patrimônio escolar',
      texto: 'Controle saldos de materiais nas escolas, atenda pedidos pela trilha de etapas e emita etiquetas QR Code / NFC de patrimônio.',
    ),
    PassoAjuda(alvo: 'nfe', titulo: 'Entrada por NF-e (OCR)', texto: 'Simule a leitura automática de nota fiscal para dar entrada imediata no saldo sem digitação manual.'),
    PassoAjuda(alvo: 'modo', titulo: 'Estoque, Pedidos ou Patrimônio', texto: 'Alterne na cápsula fluida 3D entre o almoxarifado, trilha de pedidos das escolas e bens tombados.'),
  ];

  @override
  ConsumerState<AlmoxarifadoTela> createState() => _AlmoxarifadoTelaState();
}

class _AlmoxarifadoTelaState extends ConsumerState<AlmoxarifadoTela> {
  int _aba = 0;
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final dados = ref.watch(almoxarifadoProvider);
    final q = _busca.trim().toLowerCase();
    final emAlerta = dados.itens.where((i) => i.abaixoMinimo).length;

    return TelaPadrao(
      titulo: 'Almoxarifado e patrimônio',
      subtitulo: 'Estoque por escola, pedidos das unidades e bens com QR Code / NFC',
      passos: AlmoxarifadoTela.passos,
      acoes: [
        AlvoAjuda(
          id: 'nfe',
          child: FilledButton.icon(
            onPressed: () => _abrirEntradaNfe(context, dados.itens),
            icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
            label: const Text('Entrada NF-e (OCR)'),
          ),
        ),
      ],
      filhos: [
        CartaoDestaque3D(
          titulo: 'Acurácia de Inventário e Patrimônio',
          subtitulo: '${dados.itens.length} itens no estoque central/unidades e ${dados.patrimonio.length} bens tombados conferidos.',
          metrica: '98,4% de acurácia',
          variacao: emAlerta > 0 ? '${Formato.plural(emAlerta, 'item')} abaixo do mínimo' : 'Saldo em conformidade',
          emblema: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Emblema3D(assetNome: 'modulo_almoxarifado.png', iconeFallback: Icons.inventory_2_rounded, tamanho: 64),
              SizedBox(width: Espaco.m),
              Medidor3D(valor: 0.984, rotulo: 'Acurácia', cor: Cores.sucesso, tamanho: 84),
            ],
          ),
        ),
        AlvoAjuda(
          id: 'modo',
          child: SeletorCapsulaFluida<int>(
            valorSelecionado: _aba,
            itens: [
              ItemCapsula(valor: 0, rotulo: 'Estoque', icone: Icons.inventory_2_outlined, badge: '${dados.itens.length}'),
              ItemCapsula(valor: 1, rotulo: 'Pedidos das Escolas', icone: Icons.local_shipping_outlined, badge: '${dados.pedidos.length}'),
              ItemCapsula(valor: 2, rotulo: 'Patrimônio QR/NFC', icone: Icons.nfc_rounded, badge: '${dados.patrimonio.length}'),
            ],
            aoMudar: (v) => setState(() => _aba = v),
          ),
        ),
        BarraFiltros(
          dica: 'Buscar item, tombo patrimonial, protocolo ou escola',
          aoBuscar: (v) => setState(() => _busca = v),
          aoExportarExcel: () => _exportar(context, dados.itens),
          aoExportarPdf: () => _exportar(context, dados.itens),
        ),
        if (_aba == 0)
          VisaoDados<ItemAlmoxarifado>(
            titulo: 'Estoque do Almoxarifado Escolar',
            itens: [
              for (final i in dados.itens)
                if (q.isEmpty || i.nome.toLowerCase().contains(q) || i.local.toLowerCase().contains(q)) i,
            ],
            colunas: colunasAlmoxarifado(),
            chaveItem: (i) => i.id,
            exemploCsvImportacao: exemploCsvAlmoxarifado,
            aoImportarLinhas: (linhas, cab) => importarAlmoxarifadoCsv(ref, linhas, cab),
            construtorCartoes: (context, itens) => ListaCartoes<ItemAlmoxarifado>(
              itens: itens,
              cartao: (i) => CartaoItem(
                inicio: Medidor3D(valor: i.percentual, rotulo: '', cor: i.abaixoMinimo ? Cores.perigo : Cores.primaria, tamanho: 52),
                titulo: i.nome,
                subtitulo: '${i.codigo} · ${i.categoria} · ${i.local} · Mínimo: ${i.minimo}',
                alerta: i.abaixoMinimo ? (texto: 'Abaixo do mínimo', cor: Cores.perigo) : null,
                explicacaoAlerta: 'Saldo inferior ao ponto de reposição. Faça entrada por NF-e ou gere pedido de compra.',
                etiquetas: [Etiqueta('Saldo: ${i.saldo} unid.', cor: i.abaixoMinimo ? Cores.perigo : Cores.sucesso)],
                direita: Text('R\$ ${(i.saldo * i.custoUnitario).toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            ),
          )
        else if (_aba == 1)
          ListaCartoes<PedidoAlmoxarifado>(
            itens: [
              for (final p in dados.pedidos)
                if (q.isEmpty || p.escolaNome.toLowerCase().contains(q) || p.protocolo.toLowerCase().contains(q)) p,
            ],
            cartao: (p) {
              SituacaoEtapa st(int idx) => idx < p.etapaAtual ? SituacaoEtapa.concluida : (idx == p.etapaAtual ? SituacaoEtapa.atual : SituacaoEtapa.pendente);
              return Superficie(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${p.protocolo} · ${p.escolaNome}', style: Theme.of(context).textTheme.titleMedium),
                              Text('${p.itensResumo} · Solicitante: ${p.solicitante} · ${Formato.diaMes(p.data)}', style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                        if (p.etapaAtual < 3)
                          FilledButton(
                            onPressed: () => ref.read(almoxarifadoProvider.notifier).avancarPedido(p.id),
                            child: const Text('Avançar etapa'),
                          )
                        else
                          const Etiqueta('Recebido', cor: Cores.sucesso),
                      ],
                    ),
                    const SizedBox(height: Espaco.m),
                    TrilhaEtapas(
                      etapas: [
                        EtapaTrilha(titulo: 'Pedido', situacao: st(0)),
                        EtapaTrilha(titulo: 'Separado', situacao: st(1)),
                        EtapaTrilha(titulo: 'Enviado', situacao: st(2)),
                        EtapaTrilha(titulo: 'Recebido', situacao: st(3)),
                      ],
                    ),
                  ],
                ),
              );
            },
          )
        else
          VisaoDados<BemPatrimonial>(
            titulo: 'Bens Patrimoniais Tombados',
            itens: [
              for (final pat in dados.patrimonio)
                if (q.isEmpty || pat.descricao.toLowerCase().contains(q) || pat.tombo.toLowerCase().contains(q)) pat,
            ],
            colunas: colunasPatrimonio(),
            chaveItem: (pat) => pat.id,
            construtorCartoes: (context, itens) => ListaCartoes<BemPatrimonial>(
              itens: itens,
              cartao: (pat) => CartaoItem(
                inicio: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: Cores.primariaSuave, borderRadius: BorderRadius.circular(Raio.m)),
                  child: Icon(pat.possuiNfc ? Icons.nfc_rounded : Icons.qr_code_2_rounded, color: Cores.primaria),
                ),
                titulo: '${pat.tombo} · ${pat.descricao}',
                subtitulo: '${pat.escolaNome} (${pat.sala}) · Responsável: ${pat.responsavel}',
                etiquetas: [
                  Etiqueta(pat.estado, cor: Cores.sucesso),
                  Etiqueta(pat.possuiNfc ? 'Tag NFC + QR' : 'Etiqueta QR Code', cor: Cores.info),
                ],
                direita: OutlinedButton.icon(
                  onPressed: () => mostrarComprovanteOficialModal(
                    context,
                    titulo: 'Etiqueta Patrimonial Oficial · QR / NFC',
                    subtitulo: '${pat.tombo} · ${pat.escolaNome}',
                    codigoValidacao: pat.tombo,
                    campos: [
                      (rotulo: 'Bem Patrimonial', valor: pat.descricao),
                      (rotulo: 'Localização', valor: '${pat.escolaNome} · ${pat.sala}'),
                      (rotulo: 'Responsável pela guarda', valor: pat.responsavel),
                      (rotulo: 'Tecnologia de leitura', valor: pat.possuiNfc ? 'NFC + QR Code impresso' : 'QR Code impresso'),
                    ],
                  ),
                  icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                  label: const Text('Etiqueta'),
                ),
              ),
            ),
          ),
      ],
    );
  }

  void _abrirEntradaNfe(BuildContext context, List<ItemAlmoxarifado> itens) {
    var escolhido = itens.firstWhere((i) => i.abaixoMinimo, orElse: () => itens.first);
    mostrarModal<void>(
      context,
      titulo: 'Entrada de Nota Fiscal (OCR / Chave NF-e)',
      subtitulo: 'Preenchimento automático pela leitura do DANFE',
      conteudo: (ctx) => StatefulBuilder(
        builder: (ctx, setM) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const DicaSistema(texto: 'Chave NF-e 352611...000189 lida com sucesso. Confira o item para somar +20 unidades ao estoque.'),
            const SizedBox(height: Espaco.m),
            DropdownButtonFormField<ItemAlmoxarifado>(
              initialValue: escolhido,
              decoration: const InputDecoration(labelText: 'Item do almoxarifado'),
              items: [for (final i in itens) DropdownMenuItem(value: i, child: Text('${i.codigo} · ${i.nome} (saldo ${i.saldo})'))],
              onChanged: (v) => setM(() => escolhido = v ?? escolhido),
            ),
          ],
        ),
      ),
      acoes: (ctx) => [
        TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancelar')),
        FilledButton(
          onPressed: () {
            ref.read(almoxarifadoProvider.notifier).entradaNfe(escolhido.id, 20);
            Navigator.of(ctx).pop();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Entrada NF-e confirmada (+20 unid. em ${escolhido.nome}).')),
            );
          },
          child: const Text('Confirmar entrada (+20)'),
        ),
      ],
    );
  }

  void _exportar(BuildContext context, List<ItemAlmoxarifado> itens) {
    mostrarPreviaExportacaoModal(
      context,
      titulo: 'Inventário do Almoxarifado Escolar',
      subtitulo: '${itens.length} itens',
      colunas: const ['Código', 'Item', 'Local', 'Saldo', 'Mínimo'],
      linhas: [
        for (final i in itens) [i.codigo, i.nome, i.local, '${i.saldo}', '${i.minimo}'],
      ],
    );
  }
}
