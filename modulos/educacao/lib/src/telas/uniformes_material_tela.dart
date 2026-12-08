import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/apoio_aluno_demo.dart';
import '../dominio/apoio_aluno.dart';
import '../widgets/comum.dart';

/// 027 · Uniformes e material escolar com controle por kits e entrega validada por QR Code.
class UniformesMaterialTela extends ConsumerStatefulWidget {
  const UniformesMaterialTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Uniformes e material escolar',
      texto: 'Acompanhe o saldo de conjuntos e kits didáticos e confirme a entrega nominal para cada família com QR Code.',
    ),
    PassoAjuda(alvo: 'modo', titulo: 'Uniformes, Material ou Entregas', texto: 'Alterne na cápsula fluida 3D entre estoque por etapa e entregas individuais por aluno.'),
    PassoAjuda(alvo: 'lista', titulo: 'Confirmar via QR Code', texto: 'Toque em "Entregar QR" para registrar a retirada e abrir o recibo autenticado.'),
  ];

  @override
  ConsumerState<UniformesMaterialTela> createState() => _UniformesMaterialTelaState();
}

class _UniformesMaterialTelaState extends ConsumerState<UniformesMaterialTela> {
  int _aba = 0;
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final dados = ref.watch(uniformesProvider);
    final hoje = ref.watch(hojeProvider);
    final q = _busca.trim().toLowerCase();

    final totalMeta = dados.kits.fold(0, (a, k) => a + k.metaAlunos);
    final totalEntregues = dados.kits.fold(0, (a, k) => a + k.entregues);
    final coberturaGeral = totalMeta == 0 ? 1.0 : totalEntregues / totalMeta;

    return TelaPadrao(
      titulo: 'Uniformes e material escolar',
      subtitulo: 'Distribuição nominal por etapa escolar com confirmação por QR Code',
      passos: UniformesMaterialTela.passos,
      filhos: [
        CartaoDestaque3D(
          titulo: 'Distribuição de Kits na Rede Municipal',
          subtitulo: '$totalEntregues de $totalMeta conjuntos e kits escolares entregues às famílias em ${hoje.year}.',
          metrica: '${Formato.porcento(coberturaGeral, casas: 0)} entregues',
          variacao: 'Meta 100% no 1º bimestre',
          emblema: Medidor3D(valor: coberturaGeral, rotulo: 'Entregues', cor: Cores.primaria, tamanho: 92),
        ),
        AlvoAjuda(
          id: 'modo',
          child: SeletorCapsulaFluida<int>(
            valorSelecionado: _aba,
            itens: [
              ItemCapsula(valor: 0, rotulo: 'Uniformes', icone: Icons.checkroom_outlined, badge: '${dados.kits.where((k) => !k.materialEscolar).length}'),
              ItemCapsula(valor: 1, rotulo: 'Material Escolar', icone: Icons.backpack_outlined, badge: '${dados.kits.where((k) => k.materialEscolar).length}'),
              ItemCapsula(valor: 2, rotulo: 'Entregas QR Code', icone: Icons.qr_code_scanner_rounded, badge: '${dados.entregas.length}'),
            ],
            aoMudar: (v) => setState(() => _aba = v),
          ),
        ),
        BarraFiltros(
          dica: 'Buscar kit, aluno, escola ou protocolo',
          aoBuscar: (v) => setState(() => _busca = v),
          aoExportarExcel: () => _exportar(context, dados.entregas),
          aoExportarPdf: () => _exportar(context, dados.entregas),
        ),
        AlvoAjuda(
          id: 'lista',
          child: _aba < 2
              ? ListaCartoes<ItemKitUniforme>(
                  itens: [
                    for (final k in dados.kits)
                      if (k.materialEscolar == (_aba == 1) && (q.isEmpty || k.nome.toLowerCase().contains(q) || k.etapa.toLowerCase().contains(q))) k,
                  ],
                  cartao: (k) => CartaoItem(
                    inicio: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(color: Cores.primariaSuave, borderRadius: BorderRadius.circular(Raio.m)),
                      child: Icon(k.materialEscolar ? Icons.menu_book_outlined : Icons.checkroom_rounded, color: Cores.primaria),
                    ),
                    titulo: k.nome,
                    subtitulo: '${k.codigo} · ${k.etapa} · Estoque reserva: ${k.estoqueDisponivel} unid.',
                    etiquetas: [Etiqueta('${k.entregues}/${k.metaAlunos} alunos atendidos', cor: Cores.sucesso)],
                    detalhe: BarraProgresso(valor: k.cobertura, cor: Cores.primaria),
                  ),
                )
              : ListaCartoes<EntregaKitAluno>(
                  itens: [
                    for (final e in dados.entregas)
                      if (q.isEmpty || e.alunoNome.toLowerCase().contains(q) || e.escolaNome.toLowerCase().contains(q)) e,
                  ],
                  cartao: (e) => CartaoItem(
                    inicio: Iniciais(e.alunoNome, cor: e.entregue ? Cores.sucesso : Cores.alerta),
                    titulo: e.alunoNome,
                    subtitulo: '${e.escolaNome} · ${e.itens} · Tam/Perfil: ${e.tamanho}',
                    alerta: e.entregue ? null : (texto: 'Retirada pendente', cor: Cores.alerta),
                    etiquetas: [
                      Etiqueta(e.protocolo, cor: Cores.primaria),
                      Etiqueta(e.entregue ? 'Entregue ${Formato.diaMes(e.dataEntrega ?? hoje)}' : 'Aguardando QR Code', cor: e.entregue ? Cores.sucesso : Cores.alerta),
                    ],
                    direita: e.entregue
                        ? OutlinedButton.icon(
                            onPressed: () => _abrirComprovante(context, e, hoje),
                            icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                            label: const Text('Recibo'),
                          )
                        : FilledButton.icon(
                            onPressed: () {
                              ref.read(uniformesProvider.notifier).confirmarEntregaQr(e.id, hoje);
                              _abrirComprovante(context, e.copyWith(entregue: true, dataEntrega: hoje), hoje);
                            },
                            icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                            label: const Text('Entregar QR'),
                          ),
                  ),
                ),
        ),
      ],
    );
  }

  void _abrirComprovante(BuildContext context, EntregaKitAluno e, DateTime hoje) {
    mostrarComprovanteOficialModal(
      context,
      titulo: 'Recibo de Entrega · Uniforme e Material',
      subtitulo: '${e.protocolo} · ${e.alunoNome}',
      codigoValidacao: 'KIT-${e.protocolo}',
      campos: [
        (rotulo: 'Aluno(a)', valor: e.alunoNome),
        (rotulo: 'Escola', valor: e.escolaNome),
        (rotulo: 'Kits entregues', valor: e.itens),
        (rotulo: 'Data da retirada', valor: Formato.data(e.dataEntrega ?? hoje)),
      ],
      resumoIA: 'Entrega conferida com leitura de QR Code do responsável, garantindo transparência e baixa automática no estoque escolar.',
    );
  }

  void _exportar(BuildContext context, List<EntregaKitAluno> entregas) {
    mostrarPreviaExportacaoModal(
      context,
      titulo: 'Entregas de Uniformes e Material Escolar',
      subtitulo: '${entregas.length} registros',
      colunas: const ['Protocolo', 'Aluno', 'Escola', 'Itens', 'Situação'],
      linhas: [
        for (final e in entregas) [e.protocolo, e.alunoNome, e.escolaNome, e.itens, e.entregue ? 'Entregue' : 'Pendente'],
      ],
    );
  }
}
