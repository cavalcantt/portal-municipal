import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/comunidade_dados_demo.dart';
import '../dominio/comunidade_dados.dart';

/// 038 · Administração: gerenciamento de perfis de acesso por cargo/unidade e auditoria LGPD.
class AcessosTela extends ConsumerStatefulWidget {
  const AcessosTela({super.key});

  static const passos = [
    PassoAjuda(
      titulo: 'Perfis de acesso e auditoria',
      texto: 'Defina permissões por cargo e por escola (Secretaria vê toda a rede; diretor vê apenas sua escola; professor só suas turmas) e consulte logs LGPD.',
    ),
    PassoAjuda(alvo: 'modo', titulo: 'Perfis, Unidades e Auditoria', texto: 'Alterne na cápsula fluida 3D entre permissões e registro completo de ações.'),
  ];

  @override
  ConsumerState<AcessosTela> createState() => _AcessosTelaState();
}

class _AcessosTelaState extends ConsumerState<AcessosTela> {
  int _aba = 0;
  String _busca = '';

  @override
  Widget build(BuildContext context) {
    final dados = ref.watch(acessosProvider);
    final q = _busca.trim().toLowerCase();

    return TelaPadrao(
      titulo: 'Perfis de acesso e auditoria',
      subtitulo: 'Controle granular por cargo, unidade escolar (RLS) e rastreabilidade LGPD',
      passos: AcessosTela.passos,
      filhos: [
        Grade(
          filhos: [
            CartaoIndicador(rotulo: 'Perfis configurados', valor: '${dados.perfis.length}', detalhe: 'hierarquia municipal', icone: Icons.admin_panel_settings_outlined, cor: Cores.primaria),
            CartaoIndicador(rotulo: 'Usuários ativos', valor: '${dados.perfis.fold(0, (a, p) => a + p.usuariosAtivos)}', detalhe: 'com acesso segmentado', icone: Icons.people_outline_rounded, cor: Cores.sucesso),
            CartaoIndicador(rotulo: 'Eventos auditados', valor: '${dados.logs.length}', detalhe: 'log imutável LGPD', icone: Icons.security_outlined, cor: Cores.info),
          ],
        ),
        AlvoAjuda(
          id: 'modo',
          child: SeletorCapsulaFluida<int>(
            valorSelecionado: _aba,
            itens: const [
              ItemCapsula(valor: 0, rotulo: 'Perfis por Cargo', icone: Icons.manage_accounts_outlined),
              ItemCapsula(valor: 1, rotulo: 'Escopo das Unidades', icone: Icons.apartment_outlined),
              ItemCapsula(valor: 2, rotulo: 'Auditoria LGPD', icone: Icons.history_rounded),
            ],
            aoMudar: (v) => setState(() => _aba = v),
          ),
        ),
        BarraFiltros(
          dica: 'Buscar cargo, usuário ou ação auditada',
          aoBuscar: (v) => setState(() => _busca = v),
          aoExportarExcel: () => _exportarLogs(context, dados.logs),
          aoExportarPdf: () => _exportarLogs(context, dados.logs),
        ),
        if (_aba < 2)
          ListaCartoes<PerfilAcessoSistema>(
            itens: [
              for (final p in dados.perfis)
                if (q.isEmpty || p.cargo.toLowerCase().contains(q) || p.escopo.toLowerCase().contains(q)) p,
            ],
            cartao: (p) => Superficie(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.cargo, style: Theme.of(context).textTheme.titleMedium),
                            Text('Escopo de dados: ${p.escopo}', style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                      Etiqueta('${p.usuariosAtivos} usuários', cor: Cores.primaria),
                    ],
                  ),
                  const SizedBox(height: Espaco.m),
                  Wrap(
                    spacing: Espaco.g,
                    runSpacing: Espaco.p,
                    children: [
                      _TogglePermissao(
                        rotulo: 'Lançar notas/frequência',
                        valor: p.podeEditarNotas,
                        aoMudar: (v) => ref.read(acessosProvider.notifier).alternarPermissao(p.id, notas: v),
                      ),
                      _TogglePermissao(
                        rotulo: 'Emitir documentos oficiais',
                        valor: p.podeEmitirDocumentos,
                        aoMudar: (v) => ref.read(acessosProvider.notifier).alternarPermissao(p.id, docs: v),
                      ),
                      _TogglePermissao(
                        rotulo: 'Sigilo saúde / inclusão (LGPD)',
                        valor: p.podeVerDadosSensiveisLgpd,
                        aoMudar: (v) => ref.read(acessosProvider.notifier).alternarPermissao(p.id, lgpd: v),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          )
        else
          ListaCartoes<RegistroAuditoria>(
            itens: [
              for (final l in dados.logs)
                if (q.isEmpty || l.usuario.toLowerCase().contains(q) || l.acao.toLowerCase().contains(q)) l,
            ],
            cartao: (l) => CartaoItem(
              inicio: const CircleAvatar(backgroundColor: Cores.infoSuave, child: Icon(Icons.verified_user_outlined, color: Cores.info)),
              titulo: l.acao,
              subtitulo: '${l.usuario} · ${l.unidade}',
              direita: Etiqueta(Formato.data(l.dataHora), cor: Cores.primaria),
            ),
          ),
      ],
    );
  }

  void _exportarLogs(BuildContext context, List<RegistroAuditoria> logs) {
    mostrarPreviaExportacaoModal(
      context,
      titulo: 'Trilha de Auditoria LGPD e Acessos',
      subtitulo: '${logs.length} eventos registrados',
      colunas: const ['Usuário', 'Ação', 'Unidade', 'Data'],
      linhas: [
        for (final l in logs) [l.usuario, l.acao, l.unidade, Formato.data(l.dataHora)],
      ],
    );
  }
}

class _TogglePermissao extends StatelessWidget {
  const _TogglePermissao({required this.rotulo, required this.valor, required this.aoMudar});
  final String rotulo;
  final bool valor;
  final ValueChanged<bool> aoMudar;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Switch(value: valor, onChanged: aoMudar),
        const SizedBox(width: 4),
        Text(rotulo, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}
