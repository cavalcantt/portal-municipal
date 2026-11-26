import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/pedagogico_demo.dart';
import '../dominio/pedagogico.dart';

/// 034 · Conselhos e comitês escolares organizados em pastas de fichário (WITH ROUND CORNERS) e atas com assinatura.
class ConselhosTela extends ConsumerStatefulWidget {
  const ConselhosTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Conselhos, comitês e atas digitais',
      texto: 'Organize reuniões e deliberações do CAE, CACS-FUNDEB, CME e Conselhos de Escola com assinatura gov.br.',
    ),
    PassoAjuda(alvo: 'pastas', titulo: 'Pastas dos conselhos', texto: 'Toque nas orelhas arredondadas de pasta para filtrar rapidamente as atas de cada colegiado.'),
    PassoAjuda(alvo: 'atas', titulo: 'Assinatura gov.br e QR', texto: 'Assine atas pendentes e visualize a versão oficial autenticada.'),
  ];

  @override
  ConsumerState<ConselhosTela> createState() => _ConselhosTelaState();
}

class _ConselhosTelaState extends ConsumerState<ConselhosTela> {
  int _pasta = 0;
  String _busca = '';

  static const _pastas = [
    ('Todos', 'Todas as atas'),
    ('CAE', 'CAE · Merenda'),
    ('CACS-FUNDEB', 'FUNDEB'),
    ('CME', 'CME · Municipal'),
    ('Conselho de Escola', 'Escolas'),
  ];

  @override
  Widget build(BuildContext context) {
    final atas = ref.watch(conselhosProvider);
    final usuario = ref.watch(usuarioProvider);
    final filtroSigla = _pastas[_pasta].$1;
    final q = _busca.trim().toLowerCase();

    final filtradas = [
      for (final a in atas)
        if ((filtroSigla == 'Todos' || a.conselhoSigla == filtroSigla) &&
            (q.isEmpty || a.titulo.toLowerCase().contains(q) || a.conselhoNome.toLowerCase().contains(q)))
          a,
    ];

    int conta(String sigla) => sigla == 'Todos' ? atas.length : atas.where((a) => a.conselhoSigla == sigla).length;

    return TelaPadrao(
      titulo: 'Conselhos e comitês',
      subtitulo: 'CAE, CACS-FUNDEB, Conselho Municipal e atas com assinatura digital',
      passos: ConselhosTela.passos,
      filhos: [
        AlvoAjuda(
          id: 'pastas',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AbasPastaFichario(
                alturaAba: 44,
                corFundoAtivo: Cores.superficie,
                corLinhaBase: const Color(0xFFCBD5E1),
                indiceSelecionado: _pasta,
                aoSelecionar: (i) => setState(() => _pasta = i),
                itens: [
                  for (final (i, p) in _pastas.indexed)
                    ItemAbaPasta(
                      titulo: p.$2,
                      quantidade: conta(p.$1),
                      cor: i == 0 ? Cores.primaria : Cores.sucesso,
                      icone: IconePasta3D(
                        tamanho: 22,
                        cor: i == 0 ? CorPasta3D.azul : (i.isEven ? CorPasta3D.roxa : CorPasta3D.amarela),
                      ),
                    ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(Espaco.g),
                decoration: BoxDecoration(
                  color: Cores.superficie,
                  borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(Raio.g), bottomRight: Radius.circular(Raio.g)),
                  boxShadow: Sombras.leve,
                ),
                child: BarraFiltros(
                  dica: 'Buscar ata, pauta ou colegiado',
                  aoBuscar: (v) => setState(() => _busca = v),
                  aoExportarExcel: () => _exportar(context, filtradas),
                  aoExportarPdf: () => _exportar(context, filtradas),
                ),
              ),
            ],
          ),
        ),
        AlvoAjuda(
          id: 'atas',
          child: ListaCartoes<AtaConselho>(
            itens: filtradas,
            vazio: const EstadoVazio(titulo: 'Nenhuma ata nesta pasta', texto: 'Selecione outra aba de conselho acima.'),
            cartao: (a) => CartaoItem(
              inicio: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: (a.assinadaDigitalmente ? Cores.sucesso : Cores.alerta).withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(Raio.m),
                ),
                child: Icon(a.assinadaDigitalmente ? Icons.verified_rounded : Icons.draw_outlined, color: a.assinadaDigitalmente ? Cores.sucesso : Cores.alerta),
              ),
              titulo: '${a.protocolo} · ${a.titulo}',
              subtitulo: '${a.conselhoNome} · ${Formato.data(a.data)}\nDeliberação: ${a.deliberacao}',
              alerta: a.assinadaDigitalmente ? null : (texto: 'Assinatura pendente', cor: Cores.alerta),
              explicacaoAlerta: 'Ata lavrada aguardando validação digital gov.br da presidência ou secretaria.',
              etiquetas: [
                Etiqueta(a.conselhoSigla, cor: Cores.primaria),
                Etiqueta(a.assinadaDigitalmente ? 'Assinada: ${a.assinante}' : 'Sem assinatura', cor: a.assinadaDigitalmente ? Cores.sucesso : Cores.alerta),
              ],
              direita: Wrap(
                spacing: Espaco.p,
                children: [
                  if (!a.assinadaDigitalmente)
                    FilledButton.icon(
                      onPressed: () {
                        final nome = usuario?.nome ?? 'Ana Paula Ribeiro';
                        ref.read(conselhosProvider.notifier).assinarAta(a.id, nome);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Ata ${a.protocolo} assinada digitalmente por $nome (gov.br)!')),
                        );
                      },
                      icon: const Icon(Icons.verified_user_outlined, size: 18),
                      label: const Text('Assinar gov.br'),
                    ),
                  OutlinedButton.icon(
                    onPressed: () => _verAtaOficial(context, a),
                    icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                    label: const Text('Ver Ata'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _verAtaOficial(BuildContext context, AtaConselho a) {
    mostrarComprovanteOficialModal(
      context,
      titulo: 'Ata Oficial · ${a.conselhoSigla}',
      subtitulo: '${a.protocolo} · ${a.conselhoNome}',
      codigoValidacao: a.protocolo,
      selo: a.assinadaDigitalmente ? 'Assinado via gov.br' : 'Minuta para assinatura',
      campos: [
        (rotulo: 'Título / Sessão', valor: a.titulo),
        (rotulo: 'Pauta tratada', valor: a.pauta),
        (rotulo: 'Deliberação', valor: a.deliberacao),
        (rotulo: 'Assinatura digital', valor: a.assinante),
      ],
    );
  }

  void _exportar(BuildContext context, List<AtaConselho> atas) {
    mostrarPreviaExportacaoModal(
      context,
      titulo: 'Livro de Atas de Conselhos e Comitês',
      subtitulo: '${atas.length} atas',
      colunas: const ['Protocolo', 'Conselho', 'Título', 'Data', 'Assinatura'],
      linhas: [
        for (final a in atas) [a.protocolo, a.conselhoSigla, a.titulo, Formato.data(a.data), a.assinadaDigitalmente ? 'Assinada' : 'Pendente'],
      ],
    );
  }
}
