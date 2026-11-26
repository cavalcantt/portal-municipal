import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/comunidade_dados_demo.dart';
import '../dominio/comunidade_dados.dart';

/// 035 · Comunicação escolar, eventos com credencial QR, reunião de pais e APM.
class ComunicacaoTela extends ConsumerStatefulWidget {
  const ComunicacaoTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Comunicação e eventos escolares',
      texto: 'Envie avisos direto para o aplicativo da família com confirmação de leitura, organize reuniões de pais, APM e inscrições com credencial QR.',
    ),
    PassoAjuda(alvo: 'enviar', titulo: 'Novo comunicado', texto: 'Envie um recado segmentado em passos com entrega imediata no app da família.'),
    PassoAjuda(alvo: 'modo', titulo: 'Comunicados, Eventos e APM', texto: 'Alterne na cápsula fluida 3D para gerenciar avisos, eventos escolares e assembleias da APM.'),
  ];

  @override
  ConsumerState<ComunicacaoTela> createState() => _ComunicacaoTelaState();
}

class _ComunicacaoTelaState extends ConsumerState<ComunicacaoTela> {
  int _aba = 0;
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final dados = ref.watch(comunicacaoProvider);
    final hoje = ref.watch(hojeProvider);
    final q = _busca.trim().toLowerCase();

    final coms = [
      for (final c in dados.comunicados)
        if ((_aba == 0 || (_aba == 2 && c.apm)) &&
            (q.isEmpty || c.titulo.toLowerCase().contains(q) || c.publicoAlvo.toLowerCase().contains(q)))
          c,
    ];
    final evts = [
      for (final e in dados.eventos)
        if (q.isEmpty || e.titulo.toLowerCase().contains(q) || e.escolaNome.toLowerCase().contains(q)) e,
    ];

    final enviadosTotal = dados.comunicados.fold(0, (a, c) => a + c.enviados);
    final lidosTotal = dados.comunicados.fold(0, (a, c) => a + c.lidos);
    final taxaLeitura = enviadosTotal == 0 ? 1.0 : lidosTotal / enviadosTotal;

    return TelaPadrao(
      titulo: 'Comunicação, eventos e APM',
      subtitulo: 'Mensagens instantâneas no app da família, reunião de pais e inscrições QR Code',
      passos: ComunicacaoTela.passos,
      acoes: [
        AlvoAjuda(
          id: 'enviar',
          child: FilledButton.icon(
            onPressed: () => _novoComunicado(context, hoje),
            icon: const Icon(Icons.campaign_outlined, size: 18),
            label: const Text('Novo comunicado'),
          ),
        ),
      ],
      filhos: [
        Grade(
          filhos: [
            CartaoIndicador(rotulo: 'Taxa de leitura (App Família)', valor: Formato.porcento(taxaLeitura), variacao: '↑ 8% vs papel', detalhe: '$lidosTotal de $enviadosTotal lidos', icone: Icons.mark_chat_read_outlined, cor: Cores.sucesso),
            CartaoIndicador(rotulo: 'Eventos e reuniões', valor: '${dados.eventos.length}', detalhe: 'com inscrição QR Code', icone: Icons.event_available_outlined, cor: Cores.primaria),
            CartaoIndicador(rotulo: 'Avisos APM ativos', valor: '${dados.comunicados.where((c) => c.apm).length}', detalhe: 'assembleias e PDDE', icone: Icons.groups_outlined, cor: Cores.inclusao),
          ],
        ),
        AlvoAjuda(
          id: 'modo',
          child: SeletorCapsulaFluida<int>(
            valorSelecionado: _aba,
            itens: [
              ItemCapsula(valor: 0, rotulo: 'Comunicados (App)', icone: Icons.notifications_active_outlined, badge: '${dados.comunicados.length}'),
              ItemCapsula(valor: 1, rotulo: 'Eventos & Reuniões', icone: Icons.celebration_outlined, badge: '${dados.eventos.length}'),
              ItemCapsula(valor: 2, rotulo: 'APM', icone: Icons.handshake_outlined, badge: '${dados.comunicados.where((c) => c.apm).length}'),
            ],
            aoMudar: (v) => setState(() => _aba = v),
          ),
        ),
        BarraFiltros(
          dica: 'Buscar comunicado, evento, reunião ou escola',
          aoBuscar: (v) => setState(() => _busca = v),
          aoExportarExcel: () => _exportar(context, coms),
          aoExportarPdf: () => _exportar(context, coms),
        ),
        if (_aba != 1)
          ListaCartoes<ComunicadoRede>(
            itens: coms,
            vazio: const EstadoVazio(titulo: 'Nenhum comunicado', texto: 'Envie uma nova mensagem para o app das famílias.'),
            cartao: (c) => CartaoItem(
              inicio: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: Cores.primariaSuave, borderRadius: BorderRadius.circular(Raio.m)),
                child: Icon(c.apm ? Icons.groups_outlined : Icons.phone_android_rounded, color: Cores.primaria),
              ),
              titulo: c.titulo,
              subtitulo: '${c.codigo} · Público: ${c.publicoAlvo} · ${Formato.diaMes(c.data)}\n${c.mensagem}',
              etiquetas: [
                Etiqueta('${c.lidos}/${c.enviados} lidos no app (${Formato.porcento(c.taxaLeitura, casas: 0)})', cor: Cores.sucesso),
                if (c.apm) const Etiqueta('APM Escolar', cor: Cores.inclusao),
              ],
              detalhe: BarraProgresso(valor: c.taxaLeitura, cor: Cores.sucesso),
            ),
          )
        else
          ListaCartoes<EventoComunidade>(
            itens: evts,
            cartao: (e) => CartaoItem(
              inicio: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: Cores.inclusaoSuave, borderRadius: BorderRadius.circular(Raio.m)),
                child: Icon(e.reuniaoPais ? Icons.family_restroom_rounded : Icons.local_activity_outlined, color: Cores.inclusao),
              ),
              titulo: e.titulo,
              subtitulo: '${e.escolaNome} · ${e.local} · ${Formato.data(e.data)} · ${e.inscritos}/${e.vagas} inscritos',
              etiquetas: [
                Etiqueta(e.codigo, cor: Cores.primaria),
                if (e.reuniaoPais) const Etiqueta('Reunião de Pais', cor: Cores.info),
              ],
              direita: e.confirmadoUsuario
                  ? OutlinedButton.icon(
                      onPressed: () => _abrirCredencial(context, e),
                      icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                      label: const Text('Credencial QR'),
                    )
                  : FilledButton.icon(
                      onPressed: () {
                        ref.read(comunicacaoProvider.notifier).confirmarInscricaoEvento(e.id);
                        _abrirCredencial(context, e);
                      },
                      icon: const Icon(Icons.how_to_reg_rounded, size: 18),
                      label: const Text('Inscrever'),
                    ),
            ),
          ),
      ],
    );
  }

  void _abrirCredencial(BuildContext context, EventoComunidade e) {
    mostrarComprovanteOficialModal(
      context,
      titulo: 'Credencial de Entrada · Evento Escolar',
      subtitulo: '${e.codigo} · ${e.titulo}',
      codigoValidacao: 'PASS-${e.codigo}',
      campos: [
        (rotulo: 'Evento / Reunião', valor: e.titulo),
        (rotulo: 'Local', valor: '${e.escolaNome} (${e.local})'),
        (rotulo: 'Data', valor: Formato.data(e.data)),
        (rotulo: 'Credencial', valor: 'Liberada para leitura QR na portaria'),
      ],
    );
  }

  Future<void> _novoComunicado(BuildContext context, DateTime hoje) async {
    final titCtrl = TextEditingController();
    final msgCtrl = TextEditingController();
    await mostrarCadastroEmPassos(
      context,
      titulo: 'Enviar Comunicado ao App da Família',
      preenchimentoRapido: () {
        titCtrl.text = 'Semana da Leitura e Café Literário com as Famílias';
        msgCtrl.text = 'Convidamos os responsáveis para a roda de leitura na próxima sexta-feira às 8h30.';
      },
      passos: [
        PassoCadastro(
          titulo: 'Conteúdo do aviso',
          construir: (_) => Column(
            children: [
              TextField(controller: titCtrl, decoration: const InputDecoration(labelText: 'Assunto do comunicado')),
              const SizedBox(height: Espaco.m),
              TextField(controller: msgCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Mensagem aos responsáveis')),
            ],
          ),
        ),
      ],
      aoConcluir: () async {
        ref.read(comunicacaoProvider.notifier).enviarComunicado(
              ComunicadoRede(
                id: 'cm-${DateTime.now().millisecondsSinceEpoch}',
                codigo: 'COM-${hoje.year}-${50 + ref.read(comunicacaoProvider).comunicados.length}',
                titulo: titCtrl.text.trim().isEmpty ? 'Comunicado Geral da Secretaria' : titCtrl.text.trim(),
                mensagem: msgCtrl.text.trim().isEmpty ? 'Verifique os horários atualizados no app.' : msgCtrl.text.trim(),
                publicoAlvo: 'Toda a rede municipal',
                data: hoje,
                enviados: 1243,
                lidos: 142,
                apm: false,
              ),
            );
      },
    );
    titCtrl.dispose();
    msgCtrl.dispose();
  }

  void _exportar(BuildContext context, List<ComunicadoRede> lista) {
    mostrarPreviaExportacaoModal(
      context,
      titulo: 'Histórico de Comunicados às Famílias',
      subtitulo: '${lista.length} avisos enviados',
      colunas: const ['Código', 'Assunto', 'Público', 'Lidos', 'Data'],
      linhas: [
        for (final c in lista) [c.codigo, c.titulo, c.publicoAlvo, '${c.lidos}/${c.enviados}', Formato.data(c.data)],
      ],
    );
  }
}
