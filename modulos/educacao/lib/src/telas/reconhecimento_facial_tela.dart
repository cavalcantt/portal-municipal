import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/comunidade_dados_demo.dart';
import '../dominio/comunidade_dados.dart';
import '../widgets/comum.dart';

/// 039 · Reconhecimento facial e registro automático de frequência na portaria (LGPD menores).
class ReconhecimentoFacialTela extends ConsumerStatefulWidget {
  const ReconhecimentoFacialTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Reconhecimento facial na portaria (LGPD)',
      texto: 'Registra a presença automática na entrada da escola somente para alunos com consentimento expresso do responsável. '
          'Quem não autorizar continua usando a carteirinha QR Code.',
    ),
    PassoAjuda(alvo: 'lgpd', titulo: 'Garantia LGPD & ECA', texto: 'Nenhum template facial é capturado ou processado sem termo ativo assinado pelo responsável.'),
    PassoAjuda(alvo: 'modo', titulo: 'Portaria ou Consentimentos', texto: 'Alterne na cápsula fluida 3D entre o painel da portaria e a gestão de autorizações das famílias.'),
  ];

  @override
  ConsumerState<ReconhecimentoFacialTela> createState() => _ReconhecimentoFacialTelaState();
}

class _ReconhecimentoFacialTelaState extends ConsumerState<ReconhecimentoFacialTela> {
  int _aba = 0;
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final alunos = ref.watch(facialProvider);
    final hoje = ref.watch(hojeProvider);
    final q = _busca.trim().toLowerCase();

    final filtrados = [
      for (final a in alunos)
        if ((_aba != 1 || !a.consentimentoLgpd) &&
            (q.isEmpty || a.alunoNome.toLowerCase().contains(q) || a.ra.toLowerCase().contains(q)))
          a,
    ];
    final autorizados = alunos.where((a) => a.consentimentoLgpd).length;
    final presentes = alunos.where((a) => a.ultimaEntrada != null).length;

    return TelaPadrao(
      titulo: 'Reconhecimento facial e portaria',
      subtitulo: 'Presença automática na entrada com aviso à família e proteção LGPD para menores',
      passos: ReconhecimentoFacialTela.passos,
      filhos: [
        const AlvoAjuda(
          id: 'lgpd',
          child: Aviso(
            titulo: 'Conformidade LGPD (Art. 14 · Crianças e Adolescentes)',
            texto: 'A biometria facial é optativa e exige consentimento explícito do responsável legal no app da família. Sem aceite ativo, a leitura utiliza apenas QR Code.',
            cor: Cores.info,
            icone: Icons.privacy_tip_outlined,
          ),
        ),
        Grade(
          filhos: [
            CartaoIndicador(rotulo: 'Consentimento LGPD ativo', valor: '$autorizados de ${alunos.length}', detalhe: 'autorizados pelos pais', icone: Icons.verified_user_outlined, cor: Cores.sucesso),
            CartaoIndicador(rotulo: 'Entradas hoje', valor: '$presentes', detalhe: 'presença lançada no diário', icone: Icons.face_retouching_natural_rounded, cor: Cores.primaria),
            CartaoIndicador(rotulo: 'Alternativa QR Code', valor: '${alunos.length - autorizados}', detalhe: 'sem biometria facial', icone: Icons.qr_code_2_rounded, cor: Cores.info),
          ],
        ),
        AlvoAjuda(
          id: 'modo',
          child: SeletorCapsulaFluida<int>(
            valorSelecionado: _aba,
            itens: [
              ItemCapsula(valor: 0, rotulo: 'Portaria em Tempo Real', icone: Icons.sensors_rounded, badge: '$presentes'),
              ItemCapsula(valor: 1, rotulo: 'Sem Biometria (QR)', icone: Icons.qr_code_outlined, badge: '${alunos.length - autorizados}'),
              ItemCapsula(valor: 2, rotulo: 'Termos LGPD', icone: Icons.gavel_outlined, badge: '${alunos.length}'),
            ],
            aoMudar: (v) => setState(() => _aba = v),
          ),
        ),
        BarraFiltros(
          dica: 'Buscar aluno, RA ou responsável',
          aoBuscar: (v) => setState(() => _busca = v),
          aoExportarExcel: () => _exportar(context, filtrados),
          aoExportarPdf: () => _exportar(context, filtrados),
        ),
        ListaCartoes<RegistroFacialAluno>(
          itens: filtrados,
          vazio: const EstadoVazio(titulo: 'Nenhum aluno nesta lista', texto: 'Todos os alunos filtrados estão exibidos.'),
          cartao: (a) => CartaoItem(
            inicio: Iniciais(a.alunoNome, cor: a.consentimentoLgpd ? Cores.sucesso : Cores.info),
            titulo: '${a.alunoNome} (${a.ra})',
            subtitulo: '${a.escolaNome} · ${a.turmaNome} · Resp.: ${a.responsavel}'
                '${a.metodoUltimoRegistro != null ? '\nÚltimo registro: ${a.metodoUltimoRegistro}' : '\nAguardando entrada hoje'}',
            etiquetas: [
              Etiqueta(
                a.consentimentoLgpd ? 'Consentimento LGPD ativo' : 'Somente QR Code',
                cor: a.consentimentoLgpd ? Cores.sucesso : Cores.info,
                icone: a.consentimentoLgpd ? Icons.face_outlined : Icons.qr_code_2_rounded,
              ),
              if (a.ultimaEntrada != null) const Etiqueta('Presente hoje', cor: Cores.primaria),
            ],
            direita: _aba == 2
                ? Switch(
                    value: a.consentimentoLgpd,
                    onChanged: (_) => ref.read(facialProvider.notifier).alternarConsentimento(a.id),
                  )
                : FilledButton.icon(
                    onPressed: () {
                      ref.read(facialProvider.notifier).simularEntradaPortaria(a.id, hoje);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            a.consentimentoLgpd
                                ? 'Entrada facial confirmada para ${a.alunoNome} e aviso enviado à família!'
                                : 'Entrada por QR Code confirmada (sem biometria) para ${a.alunoNome}.',
                          ),
                        ),
                      );
                    },
                    icon: Icon(a.consentimentoLgpd ? Icons.face_rounded : Icons.qr_code_scanner_rounded, size: 18),
                    label: Text(a.consentimentoLgpd ? 'Ler rosto' : 'Ler QR'),
                  ),
          ),
        ),
      ],
    );
  }

  void _exportar(BuildContext context, List<RegistroFacialAluno> lista) {
    mostrarPreviaExportacaoModal(
      context,
      titulo: 'Registro de Entradas e Consentimentos LGPD',
      subtitulo: '${lista.length} alunos',
      colunas: const ['RA', 'Aluno', 'Escola', 'Consentimento LGPD', 'Último Registro'],
      linhas: [
        for (final a in lista) [a.ra, a.alunoNome, a.escolaNome, a.consentimentoLgpd ? 'Autorizado' : 'Somente QR', a.metodoUltimoRegistro ?? 'Pendente'],
      ],
    );
  }
}
