import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/comunidade_dados_demo.dart';
import '../dominio/comunidade_dados.dart';

/// 036 · VAAR e Educacenso: auditoria preventiva das condicionalidades federais e SED-SP.
class VaarEducacensoTela extends ConsumerStatefulWidget {
  const VaarEducacensoTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'VAAR e Educacenso (Recurso Federal)',
      texto: 'Confira automaticamente as condicionalidades do Fundeb/VAAR e corrija inconsistências do Censo Escolar e SED-SP antes do fechamento.',
    ),
    PassoAjuda(alvo: 'prontidao', titulo: 'Score de prontidão 3D', texto: 'Acompanhe em tempo real o percentual garantido dos repasses federais.'),
    PassoAjuda(alvo: 'modo', titulo: 'VAAR, Educacenso ou SED-SP', texto: 'Alterne na cápsula fluida 3D para validar cada pendência em 1 clique.'),
  ];

  @override
  ConsumerState<VaarEducacensoTela> createState() => _VaarEducacensoTelaState();
}

class _VaarEducacensoTelaState extends ConsumerState<VaarEducacensoTela> {
  int _aba = 0;
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final dados = ref.watch(vaarProvider);
    final q = _busca.trim().toLowerCase();

    final pesoAtendido = dados.condicionalidades.where((c) => c.atendida).fold(0, (a, c) => a + c.pesoPercentual);
    final score = (pesoAtendido / 100.0).clamp(0.0, 1.0);
    final pendentesVaar = dados.condicionalidades.where((c) => !c.atendida).length;
    final pendentesCenso = dados.pendenciasCenso.where((p) => !p.corrigida).length;

    return TelaPadrao(
      titulo: 'VAAR e Educacenso (INEP / SED-SP)',
      subtitulo: 'Conferência automática das condicionalidades que garantem repasse federal do Fundeb',
      passos: VaarEducacensoTela.passos,
      filhos: [
        AlvoAjuda(
          id: 'prontidao',
          child: CartaoDestaque3D(
            titulo: 'Prontidão para Repasse Federal VAAR (Fundeb)',
            subtitulo: '${Formato.plural(pendentesVaar, 'condicionalidade')} VAAR e ${Formato.plural(pendentesCenso, 'pendência')} do Censo/SED-SP em verificação.',
            metrica: '${Formato.porcento(score, casas: 0)} em conformidade',
            variacao: score >= 1.0 ? 'Habilitado 100%' : 'Falta ${Formato.plural(pendentesVaar, 'condicionalidade')}',
            cor: score >= 1.0 ? Cores.sucesso : Cores.alerta,
            emblema: Medidor3D(valor: score, rotulo: 'Prontidão VAAR', cor: score >= 1.0 ? Cores.sucesso : Cores.primaria, tamanho: 96),
          ),
        ),
        BlocoLeituraIA(
          resumo: score >= 1.0 && pendentesCenso == 0
              ? 'Todas as condicionalidades do VAAR e registros do Educacenso estão 100% conformes para transmissão ao INEP e à SED-SP.'
              : '${(pendentesVaar + pendentesCenso) == 1 ? 'Resta' : 'Restam'} ${Formato.plural(pendentesVaar, 'condicionalidade')} do VAAR e ${Formato.plural(pendentesCenso, 'pendência cadastral', 'pendências cadastrais')} (NIS/certidão e turma). Corrigindo aqui o município assegura integralidade da cota complementar.',
          nivel: (pendentesVaar + pendentesCenso) > 0 ? NivelLeituraIA.medio : NivelLeituraIA.baixo,
        ),
        AlvoAjuda(
          id: 'modo',
          child: SeletorCapsulaFluida<int>(
            valorSelecionado: _aba,
            itens: [
              ItemCapsula(valor: 0, rotulo: 'Condicionalidades VAAR', icone: Icons.account_balance_outlined, badge: '${dados.condicionalidades.length}'),
              ItemCapsula(valor: 1, rotulo: 'Pendências Educacenso', icone: Icons.checklist_rtl_outlined, badge: '$pendentesCenso'),
              const ItemCapsula(valor: 2, rotulo: 'Migração SED-SP', icone: Icons.sync_alt_rounded),
            ],
            aoMudar: (v) => setState(() => _aba = v),
          ),
        ),
        BarraFiltros(
          dica: 'Buscar condicionalidade, escola ou inconsistência INEP',
          aoBuscar: (v) => setState(() => _busca = v),
          aoExportarExcel: () => _exportar(context, dados.condicionalidades, dados.pendenciasCenso),
          aoExportarPdf: () => _exportar(context, dados.condicionalidades, dados.pendenciasCenso),
        ),
        if (_aba == 0)
          ListaCartoes<CondicionalidadeVaar>(
            itens: [
              for (final c in dados.condicionalidades)
                if (q.isEmpty || c.titulo.toLowerCase().contains(q) || c.descricao.toLowerCase().contains(q)) c,
            ],
            cartao: (c) => CartaoItem(
              inicio: CircleAvatar(
                backgroundColor: (c.atendida ? Cores.sucesso : Cores.alerta).withValues(alpha: .15),
                child: Icon(c.atendida ? Icons.verified_rounded : Icons.pending_actions_rounded, color: c.atendida ? Cores.sucesso : Cores.alerta),
              ),
              titulo: '${c.codigo} · ${c.titulo}',
              subtitulo: '${c.descricao}${c.pendencia != null ? '\nPendência: ${c.pendencia}' : ''}',
              alerta: c.atendida ? null : (texto: 'Ação necessária', cor: Cores.alerta),
              etiquetas: [
                Etiqueta('Peso: ${c.pesoPercentual}%', cor: Cores.primaria),
                Etiqueta(c.atendida ? 'Atendida' : 'Pendente', cor: c.atendida ? Cores.sucesso : Cores.alerta),
              ],
              direita: c.atendida
                  ? null
                  : FilledButton(
                      onPressed: () => ref.read(vaarProvider.notifier).validarCondicionalidade(c.id),
                      child: const Text('Validar'),
                    ),
            ),
          )
        else if (_aba == 1)
          ListaCartoes<PendenciaCenso>(
            itens: [
              for (final p in dados.pendenciasCenso)
                if (q.isEmpty || p.entidade.toLowerCase().contains(q) || p.campoFaltante.toLowerCase().contains(q)) p,
            ],
            cartao: (p) => CartaoItem(
              inicio: CircleAvatar(
                backgroundColor: (p.corrigida ? Cores.sucesso : Cores.perigo).withValues(alpha: .14),
                child: Icon(p.corrigida ? Icons.check_circle_outline : Icons.error_outline_rounded, color: p.corrigida ? Cores.sucesso : Cores.perigo),
              ),
              titulo: '${p.codigo} · ${p.entidade}',
              subtitulo: '${p.escolaNome} · ${p.campoFaltante}',
              alerta: p.corrigida ? null : (texto: 'Crítica INEP', cor: Cores.perigo),
              direita: p.corrigida
                  ? const Etiqueta('Corrigida', cor: Cores.sucesso)
                  : FilledButton(
                      onPressed: () => ref.read(vaarProvider.notifier).corrigirPendencia(p.id),
                      child: const Text('Corrigir agora'),
                    ),
            ),
          )
        else
          Superficie(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Conector e Simulador de Migração SED-SP', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: Espaco.p),
                const DicaSistema(
                  texto: 'Pacote XML/JSON de alunos, turmas e atribuições validado pelo validador offline da SED-SP. '
                      'Credenciais reais de produção são plugadas via variável de ambiente segura do município.',
                ),
                const SizedBox(height: Espaco.m),
                const TrilhaEtapas(
                  etapas: [
                    EtapaTrilha(titulo: 'Extração RAs', situacao: SituacaoEtapa.concluida, data: '1.251 RAs'),
                    EtapaTrilha(titulo: 'Validação esquema', situacao: SituacaoEtapa.concluida, data: '0 erros'),
                    EtapaTrilha(titulo: 'Envio lote SED', situacao: SituacaoEtapa.atual, data: 'Simulador pronto'),
                    EtapaTrilha(titulo: 'Recibo INEP', situacao: SituacaoEtapa.pendente),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }

  void _exportar(BuildContext context, List<CondicionalidadeVaar> conds, List<PendenciaCenso> pends) {
    mostrarPreviaExportacaoModal(
      context,
      titulo: 'Dossiê VAAR e Educacenso',
      subtitulo: '${conds.length} condicionalidades · ${pends.length} verificações INEP',
      colunas: const ['Código', 'Item', 'Peso / Entidade', 'Situação'],
      linhas: [
        for (final c in conds) [c.codigo, c.titulo, '${c.pesoPercentual}%', c.atendida ? 'Atendida' : 'Pendente'],
        for (final p in pends) [p.codigo, p.campoFaltante, p.entidade, p.corrigida ? 'Corrigida' : 'Pendente'],
      ],
    );
  }
}
