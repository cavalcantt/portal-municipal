import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/escopo.dart';
import '../dados/pei_demo.dart';
import '../dados/planos_clinicos_demo.dart';
import '../dominio/modelos.dart';
import '../dominio/pei.dart';
import '../dominio/planos_clinicos.dart';
import 'importar_pti_modal.dart';

/// Aba de integração Clínica ↔ Escola ↔ Família: PTI recebido com trava LGPD e botão "Usar no PEI".
class PainelPlanosClinicos extends ConsumerWidget {
  const PainelPlanosClinicos({super.key, required this.aluno});

  final Aluno aluno;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final hoje = ref.watch(hojeProvider);
    final estado = ref.watch(planosClinicosProvider);
    final planos = [for (final p in estado.planos) if (p.alunoId == aluno.id) p];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(Espaco.m),
          decoration: BoxDecoration(
            color: Color.lerp(Cores.superficie, Cores.inclusao, 0.08),
            borderRadius: BorderRadius.circular(Raio.m),
          ),
          child: Wrap(
            spacing: Espaco.p,
            runSpacing: Espaco.p,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Clínica / UBS (PTI) ↔ Família (LGPD) ↔ Escola (PEI)', style: TextStyle(fontWeight: FontWeight.w800)),
                    SizedBox(height: 2),
                    Text('Transforme as metas terapêuticas em metas escolares mantendo o mesmo plano nos 3 ambientes.'),
                  ],
                ),
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(backgroundColor: Cores.inclusao),
                onPressed: () => mostrarImportarPtiModal(context, ref, alunoId: aluno.id, alunoNome: aluno.nome),
                icon: const Icon(Icons.add_link_rounded, size: 18),
                label: const Text('Integrar PTI'),
              ),
            ],
          ),
        ),
        const SizedBox(height: Espaco.m),
        if (planos.isEmpty)
          const EstadoVazio(
            titulo: 'Nenhum PTI clínico vinculado',
            texto: 'Use "Integrar PTI" para receber do Quati Gestão/Cinic, ler PDF/foto por OCR ou cadastrar manualmente.',
            icone: Icons.health_and_safety_outlined,
          ),
        for (final p in planos) ...[
          _CartaoPlanoRecebido(plano: p, alunoId: aluno.id, hoje: hoje, t: t),
          const SizedBox(height: Espaco.m),
        ],
      ],
    );
  }
}

class _CartaoPlanoRecebido extends ConsumerWidget {
  const _CartaoPlanoRecebido({
    required this.plano,
    required this.alunoId,
    required this.hoje,
    required this.t,
  });

  final PlanoClinicoRecebido plano;
  final String alunoId;
  final DateTime hoje;
  final TextTheme t;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(planosClinicosProvider.notifier);
    final vence = plano.venceEmBreve(hoje);

    return Container(
      padding: const EdgeInsets.all(Espaco.m),
      decoration: BoxDecoration(
        color: Cores.fundo,
        borderRadius: BorderRadius.circular(Raio.m),
        border: Border.all(color: Cores.borda),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Etiqueta(plano.origem.rotulo, cor: plano.origem.cor, icone: plano.origem.icone),
              Etiqueta(plano.statusAutorizacao.rotulo, cor: plano.statusAutorizacao.cor),
              if (vence) const Etiqueta('Vence em < 30 dias', cor: Cores.alerta, icone: Icons.schedule_rounded),
            ],
          ),
          const SizedBox(height: Espaco.p),
          Text(plano.titulo, style: t.titleMedium),
          Text(
            '${plano.instituicao} · ${plano.profissional} (${plano.especialidade}) · Validade: ${Formato.data(plano.validade)}',
            style: t.bodySmall,
          ),
          if (!plano.autorizado) ...[
            const SizedBox(height: Espaco.m),
            Aviso(
              titulo: 'Autorização pendente no EducaIn Família',
              texto: 'Pela LGPD, as metas deste PTI só entram no PEI da escola após a família autorizar.',
              cor: Cores.alerta,
              acao: FilledButton(
                onPressed: () {
                  notifier.confirmarAutorizacaoFamilia(plano.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Autorização da família confirmada. Metas liberadas para o PEI.')),
                  );
                },
                child: const Text('Confirmar autorização'),
              ),
            ),
          ],
          const SizedBox(height: Espaco.m),
          for (final m in plano.metas) ...[
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(Espaco.m),
              decoration: BoxDecoration(
                color: Cores.superficie,
                borderRadius: BorderRadius.circular(Raio.m),
                border: Border.all(color: Cores.borda),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(m.area.icone, size: 17, color: m.area.cor),
                      const SizedBox(width: 6),
                      Expanded(child: Text(m.objetivo, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700))),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('Orientação em sala: ${m.orientacaoSala}', style: t.bodySmall),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: m.usadaNoPei
                        ? const Etiqueta('Vinculada ao PEI', cor: Cores.sucesso, icone: Icons.check_circle_outline_rounded)
                        : FilledButton.tonalIcon(
                            onPressed: !plano.autorizado
                                ? null
                                : () {
                                    ref.read(peiProvider.notifier).adicionarMeta(
                                          alunoId,
                                          MetaPei(
                                            id: 'pei-${m.id}-${hoje.microsecondsSinceEpoch}',
                                            area: m.area,
                                            titulo: m.objetivo,
                                            origemPti: '${plano.instituicao} · ${plano.profissional}',
                                            progresso: 0.25,
                                            prazo: hoje.add(const Duration(days: 45)),
                                          ),
                                        );
                                    notifier.marcarMetaUsadaNoPei(plano.id, m.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Meta do PTI adicionada ao PEI escolar.')),
                                    );
                                  },
                            icon: const Icon(Icons.link_rounded, size: 17),
                            label: const Text('Usar no PEI'),
                          ),
                  ),
                ],
              ),
            ),
          ],
          if (plano.autorizado)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: plano.compartilharEvolucaoClinica,
              onChanged: (v) => notifier.alternarRetornoClinica(plano.id, v),
              title: const Text('Devolver evolução do PEI para a clínica'),
              subtitle: const Text('Mantém fono, TO e psicologia atualizados com a rotina escolar.'),
            ),
        ],
      ),
    );
  }
}

/// Aba de registro diário da equipe de AEE e profissional de apoio.
class PainelDiarioAee extends ConsumerWidget {
  const PainelDiarioAee({super.key, required this.aluno});

  final Aluno aluno;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = Theme.of(context).textTheme;
    final escopo = ref.watch(escopoProvider);
    final registros = [
      for (final r in ref.watch(planosClinicosProvider).registros)
        if (r.alunoId == aluno.id) r,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: Espaco.p,
          runSpacing: Espaco.p,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('Registro diário AEE & Apoio (${registros.length})', style: t.titleMedium),
            Wrap(
              spacing: Espaco.p,
              children: [
                if (escopo.podeAprovarPei)
                  OutlinedButton.icon(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('PEI de ${aluno.nome} validado pela coordenação/AEE.')),
                    ),
                    icon: const Icon(Icons.verified_outlined, size: 17),
                    label: const Text('Aprovar PEI'),
                  ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: Cores.inclusao),
                  onPressed: () => _novoRegistroDia(context, ref),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Registrar dia'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: Espaco.m),
        if (registros.isEmpty)
          const EstadoVazio(
            titulo: 'Sem registros diários ainda',
            texto: 'Lance como foi o dia da criança, nível de apoio e estratégias que funcionaram.',
            icone: Icons.note_alt_outlined,
          ),
        for (final r in registros) ...[
          Container(
            margin: const EdgeInsets.only(bottom: Espaco.p),
            padding: const EdgeInsets.all(Espaco.m),
            decoration: BoxDecoration(
              color: Cores.fundo,
              borderRadius: BorderRadius.circular(Raio.m),
              border: Border.all(color: Cores.borda),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    Etiqueta(r.nivelApoio.rotulo, cor: r.nivelApoio.cor),
                    Etiqueta(Formato.diaMes(r.data), cor: Cores.textoSuave),
                    if (r.houveCrise) const Etiqueta('Crise / Regulação', cor: Cores.alerta),
                  ],
                ),
                const SizedBox(height: 6),
                Text(r.regulacao, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                Text('Meta: ${r.metaRelacionada}', style: t.bodySmall),
                Text('Funcionou: ${r.oQueFuncionou}', style: t.bodySmall?.copyWith(color: Cores.sucesso)),
                Text('Registrado por: ${r.autor}', style: t.bodySmall),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _novoRegistroDia(BuildContext context, WidgetRef ref) async {
    var nivel = NivelApoioDiario.dicaVisual;
    var crise = false;
    final regCtrl = TextEditingController(text: 'Boa participação com apoio visual');
    final funcCtrl = TextEditingController(text: 'Antecipação com rotina ilustrada');

    await mostrarModal<void>(
      context,
      titulo: 'Registrar dia no AEE / Apoio',
      subtitulo: aluno.nome,
      conteudo: (ctx) => StatefulBuilder(
        builder: (ctx, setM) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<NivelApoioDiario>(
              initialValue: nivel,
              decoration: const InputDecoration(labelText: 'Nível de apoio usado'),
              items: [for (final n in NivelApoioDiario.values) DropdownMenuItem(value: n, child: Text(n.rotulo))],
              onChanged: (v) => setM(() => nivel = v ?? nivel),
            ),
            const SizedBox(height: Espaco.m),
            TextField(controller: regCtrl, decoration: const InputDecoration(labelText: 'Como foi o dia e o avanço')),
            const SizedBox(height: Espaco.m),
            TextField(controller: funcCtrl, decoration: const InputDecoration(labelText: 'O que funcionou bem')),
            const SizedBox(height: Espaco.p),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: crise,
              onChanged: (v) => setM(() => crise = v),
              title: const Text('Houve episódio de sobrecarga / crise'),
            ),
          ],
        ),
      ),
      acoes: (ctx) => [
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
        FilledButton(
          onPressed: () {
            final u = ref.read(usuarioProvider);
            ref.read(planosClinicosProvider.notifier).registrarDiaAee(
                  RegistroDiarioAee(
                    id: 'aee-${DateTime.now().microsecondsSinceEpoch}',
                    alunoId: aluno.id,
                    data: ref.read(hojeProvider),
                    autor: u?.nome ?? 'Equipe AEE',
                    metaRelacionada: 'Acompanhamento diário do PEI',
                    nivelApoio: nivel,
                    regulacao: regCtrl.text.trim(),
                    oQueFuncionou: funcCtrl.text.trim(),
                    houveCrise: crise,
                  ),
                );
            Navigator.pop(ctx);
          },
          child: const Text('Salvar registro'),
        ),
      ],
    );
    regCtrl.dispose();
    funcCtrl.dispose();
  }
}
