import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/pessoas_demo.dart';
import '../dominio/pessoas_rh.dart';
import '../widgets/comum.dart';

/// 022 · Controle de frequência dos servidores, atestados por OCR e Ficha 100.
class PontoServidoresTela extends ConsumerStatefulWidget {
  const PontoServidoresTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Frequência dos servidores e Ficha 100',
      texto: 'Acompanhe o ponto mensal, valide atestados médicos lidos por OCR e emita a Ficha 100 oficial antes de imprimir.',
    ),
    PassoAjuda(alvo: 'ocr', titulo: 'Protocolar atestado com OCR', texto: 'Toque no botão principal para simular a leitura automática de CID, CRM e dias de afastamento.'),
    PassoAjuda(alvo: 'modo', titulo: 'Ficha 100 ou Atestados', texto: 'Use a cápsula fluida 3D para alternar entre o resumo anual da Ficha 100 e os protocolos de atestado.'),
    PassoAjuda(alvo: 'lista', titulo: 'Prévia Ficha 100', texto: 'Gere a prévia oficial com QR Code de qualquer servidor diretamente pelo cartão.'),
  ];

  @override
  ConsumerState<PontoServidoresTela> createState() => _PontoServidoresTelaState();
}

class _PontoServidoresTelaState extends ConsumerState<PontoServidoresTela> {
  int _aba = 0;
  int _rapido = 0;
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final dados = ref.watch(pontoServidoresProvider);
    final hoje = ref.watch(hojeProvider);
    final q = _busca.trim().toLowerCase();

    final regs = [
      for (final r in dados.registros)
        if ((_rapido == 0 ||
                (_rapido == 1 && r.atestadoPendente) ||
                (_rapido == 2 && r.faltasInjustificadas > 0)) &&
            (q.isEmpty || r.servidorNome.toLowerCase().contains(q) || r.codigo.toLowerCase().contains(q)))
          r,
    ];
    final atestados = [
      for (final a in dados.atestados)
        if (q.isEmpty || a.servidorNome.toLowerCase().contains(q) || a.protocolo.toLowerCase().contains(q)) a,
    ];

    final pendentes = dados.atestados.where((a) => a.status != 'Deferido').length;

    return TelaPadrao(
      titulo: 'Frequência dos servidores & Ficha 100',
      subtitulo: 'Ponto docente e administrativo · protocolo de atestados por OCR',
      passos: PontoServidoresTela.passos,
      acoes: [
        AlvoAjuda(
          id: 'ocr',
          child: FilledButton.icon(
            onPressed: () => _protocolarAtestadoOcr(context, hoje),
            icon: const Icon(Icons.document_scanner_outlined, size: 18),
            label: const Text('Protocolar atestado (OCR)'),
          ),
        ),
      ],
      filhos: [
        Grade(
          filhos: [
              CartaoIndicador(rotulo: 'Servidores em exercício', valor: '${dados.registros.length}', detalhe: 'ponto consolidado', icone: Icons.how_to_reg_outlined, cor: Cores.primaria),
              const CartaoIndicador(rotulo: 'Pontualidade média', valor: '98,1%', variacao: '↑ 0,6%', detalhe: 'mês corrente', icone: Icons.verified_outlined, cor: Cores.sucesso),
              CartaoIndicador(rotulo: 'Atestados pendentes', valor: '$pendentes', detalhe: 'lidos por OCR', icone: Icons.medical_information_outlined, cor: pendentes > 0 ? Cores.alerta : Cores.sucesso),
            CartaoIndicador(rotulo: 'Fichas 100 prontas', valor: '${dados.registros.length}', detalhe: 'exercício ${hoje.year}', icone: Icons.description_outlined, cor: Cores.info),
          ],
        ),
        AlvoAjuda(
          id: 'modo',
          child: SeletorCapsulaFluida<int>(
            valorSelecionado: _aba,
            itens: [
              ItemCapsula(valor: 0, rotulo: 'Frequência & Ficha 100', icone: Icons.fact_check_outlined, badge: '${dados.registros.length}'),
              ItemCapsula(valor: 1, rotulo: 'Protocolo Atestados (OCR)', icone: Icons.document_scanner_outlined, badge: '${dados.atestados.length}'),
            ],
            aoMudar: (v) => setState(() => _aba = v),
          ),
        ),
        BarraFiltros(
          dica: 'Buscar servidor, matrícula ou protocolo',
          aoBuscar: (v) => setState(() => _busca = v),
          rapidos: const [FiltroRapido('Todos'), FiltroRapido('Atestado pendente'), FiltroRapido('Com falta injustificada')],
          rapidoAtual: _rapido,
          aoMudarRapido: (i) => setState(() => _rapido = i),
          aoExportarExcel: () => _exportar(context, regs),
          aoExportarPdf: () => _exportar(context, regs),
        ),
        AlvoAjuda(
          id: 'lista',
          child: _aba == 0
              ? ListaCartoes<RegistroFrequenciaServidor>(
                  itens: regs,
                  vazio: const EstadoVazio(titulo: 'Nenhum servidor encontrado', texto: 'Ajuste os filtros aplicados.'),
                  cartao: (r) => CartaoItem(
                    inicio: Iniciais(r.servidorNome, cor: Cores.primaria),
                    titulo: r.servidorNome,
                    subtitulo: '${r.codigo} · ${r.cargo} · ${r.escolaNome}',
                    alerta: r.atestadoPendente ? (texto: 'Atestado pendente', cor: Cores.alerta) : null,
                    explicacaoAlerta: 'Há um atestado protocolado via OCR aguardando validação da chefia.',
                    etiquetas: [
                      Etiqueta('${r.diasTrabalhados} dias trabalhados', cor: Cores.sucesso),
                      Etiqueta('${r.faltasAbonadas} abon. / ${r.faltasJustificadas} just.', cor: Cores.info),
                      if (r.faltasInjustificadas > 0) Etiqueta('${r.faltasInjustificadas} injustificada(s)', cor: Cores.perigo),
                    ],
                    direita: OutlinedButton.icon(
                      onPressed: () => _abrirFicha100(context, r, hoje),
                      icon: const Icon(Icons.preview_outlined, size: 18),
                      label: const Text('Ficha 100'),
                    ),
                  ),
                )
              : ListaCartoes<AtestadoProtocolo>(
                  itens: atestados,
                  vazio: const EstadoVazio(titulo: 'Sem atestados', texto: 'Nenhum protocolo registrado.'),
                  cartao: (a) => CartaoItem(
                    inicio: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(color: Cores.infoSuave, borderRadius: BorderRadius.circular(Raio.m)),
                      child: const Icon(Icons.document_scanner_rounded, color: Cores.info),
                    ),
                    titulo: '${a.protocolo} · ${a.servidorNome}',
                    subtitulo: '${a.cid} · ${a.crm} · ${a.dias} dia(s) a partir de ${Formato.data(a.dataInicio)}',
                    alerta: a.status != 'Deferido' ? (texto: a.status, cor: Cores.alerta) : null,
                    etiquetas: [
                      if (a.validadoOcr) const Etiqueta('Lido via OCR', cor: Cores.sucesso, icone: Icons.auto_awesome_outlined),
                      Etiqueta(a.status, cor: a.status == 'Deferido' ? Cores.sucesso : Cores.alerta),
                    ],
                    direita: a.status != 'Deferido'
                        ? FilledButton(
                            onPressed: () => ref.read(pontoServidoresProvider.notifier).deferirAtestado(a.id),
                            child: const Text('Deferir'),
                          )
                        : null,
                  ),
                ),
        ),
      ],
    );
  }

  void _abrirFicha100(BuildContext context, RegistroFrequenciaServidor r, DateTime hoje) {
    mostrarComprovanteOficialModal(
      context,
      titulo: 'Ficha 100 · Apuração Anual de Frequência',
      subtitulo: '${r.servidorNome} (${r.codigo}) · Exercício ${hoje.year}',
      codigoValidacao: 'F100-${r.codigo}-${hoje.year}',
      campos: [
        (rotulo: 'Servidor(a)', valor: r.servidorNome),
        (rotulo: 'Cargo / Unidade', valor: '${r.cargo} · ${r.escolaNome}'),
        (rotulo: 'Efetivo exercício', valor: '${r.diasTrabalhados} dias'),
        (rotulo: 'Faltas abonadas / just.', valor: '${r.faltasAbonadas} / ${r.faltasJustificadas}'),
        (rotulo: 'Faltas injustificadas', valor: '${r.faltasInjustificadas}'),
        (rotulo: 'Taxa de assiduidade', valor: Formato.porcento(r.pontualidade)),
      ],
      resumoIA: 'Assiduidade em ${Formato.porcento(r.pontualidade)}. Dados aptos para contagem de tempo de serviço e evolução funcional.',
    );
  }

  Future<void> _protocolarAtestadoOcr(BuildContext context, DateTime hoje) async {
    final servidorCtrl = TextEditingController();
    final cidCtrl = TextEditingController();
    final crmCtrl = TextEditingController();
    var lidoOcr = false;

    await mostrarModal<void>(
      context,
      titulo: 'Protocolar Atestado Médico (OCR)',
      subtitulo: 'Envie a imagem ou execute a extração automática de campos',
      conteudo: (ctx) => StatefulBuilder(
        builder: (ctx, setM) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            OutlinedButton.icon(
              onPressed: () => setM(() {
                lidoOcr = true;
                servidorCtrl.text = 'Profª Adriana Aparecida Silva';
                cidCtrl.text = 'M54.2 (Cervicalgia)';
                crmCtrl.text = 'CRM-SP 165.330';
              }),
              icon: const Icon(Icons.auto_awesome_rounded),
              label: Text(lidoOcr ? 'Campos preenchidos pelo OCR!' : 'Simular leitura OCR da imagem'),
            ),
            const SizedBox(height: Espaco.m),
            TextField(controller: servidorCtrl, decoration: const InputDecoration(labelText: 'Servidor(a)')),
            const SizedBox(height: Espaco.p),
            TextField(controller: cidCtrl, decoration: const InputDecoration(labelText: 'CID-10 extraído')),
            const SizedBox(height: Espaco.p),
            TextField(controller: crmCtrl, decoration: const InputDecoration(labelText: 'Registro CRM')),
          ],
        ),
      ),
      acoes: (ctx) => [
        TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancelar')),
        FilledButton(
          onPressed: () {
            ref.read(pontoServidoresProvider.notifier).adicionarAtestado(
                  AtestadoProtocolo(
                    id: 'at-${DateTime.now().millisecondsSinceEpoch}',
                    protocolo: 'AT-${hoje.year}/${100 + ref.read(pontoServidoresProvider).atestados.length}',
                    servidorNome: servidorCtrl.text.trim().isEmpty ? 'Profª Adriana Aparecida Silva' : servidorCtrl.text.trim(),
                    cid: cidCtrl.text.trim().isEmpty ? 'Z00.0' : cidCtrl.text.trim(),
                    crm: crmCtrl.text.trim().isEmpty ? 'CRM-SP 165.330' : crmCtrl.text.trim(),
                    dias: 2,
                    dataInicio: hoje,
                    validadoOcr: lidoOcr,
                    status: 'Aguardando deferimento',
                  ),
                );
            Navigator.of(ctx).pop();
          },
          child: const Text('Protocolar'),
        ),
      ],
    );
    servidorCtrl.dispose();
    cidCtrl.dispose();
    crmCtrl.dispose();
  }

  void _exportar(BuildContext context, List<RegistroFrequenciaServidor> regs) {
    mostrarPreviaExportacaoModal(
      context,
      titulo: 'Relatório Mensal de Frequência (Servidores)',
      subtitulo: '${regs.length} servidores',
      colunas: const ['Matrícula', 'Servidor', 'Unidade', 'Trabalhados', 'Assiduidade'],
      linhas: [
        for (final r in regs) [r.codigo, r.servidorNome, r.escolaNome, '${r.diasTrabalhados}d', Formato.porcento(r.pontualidade)],
      ],
    );
  }
}
