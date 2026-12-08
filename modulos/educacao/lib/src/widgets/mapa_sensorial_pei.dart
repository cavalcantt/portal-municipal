import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/pei_demo.dart';
import '../dominio/modelos.dart';
import '../dominio/pei.dart';
import 'painel_planos_clinicos.dart';

/// Painel de detalhe do aluno inclusivo: mapa das áreas do PEI, metas ligadas ao PTI,
/// currículo adaptado e linha do tempo clínica-pedagógica.
class PainelDetalhePei extends ConsumerStatefulWidget {
  const PainelDetalhePei({
    super.key,
    required this.aluno,
    required this.escolaNome,
    required this.turmaNome,
  });

  final Aluno aluno;
  final String escolaNome;
  final String turmaNome;

  @override
  ConsumerState<PainelDetalhePei> createState() => _PainelDetalhePeiState();
}

class _PainelDetalhePeiState extends ConsumerState<PainelDetalhePei> {
  int _aba = 0;

  @override
  Widget build(BuildContext context) {
    final a = widget.aluno;
    final inc = a.inclusao!;
    final dossies = ref.watch(peiProvider);
    final dossie = dossies[a.id];
    final t = Theme.of(context).textTheme;

    if (dossie == null) {
      return const Superficie(
        child: EstadoVazio(titulo: 'Selecione um aluno', texto: 'Toque num aluno ao lado para abrir o PEI e currículo adaptado.'),
      );
    }

    final evolucao = dossie.metas.isEmpty ? inc.evolucaoPei : dossie.progressoMedio;

    return Superficie(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Emblema3D(assetNome: 'inclusao.png', iconeFallback: Icons.extension_rounded, cor: Cores.inclusao, tamanho: 58),
              const SizedBox(width: Espaco.m),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a.nome, style: t.titleLarge),
                    Text('${widget.escolaNome} · ${widget.turmaNome}', style: t.bodySmall),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        Etiqueta(inc.condicao.rotulo, cor: Cores.inclusao),
                        if (inc.ptiSaude != null) Etiqueta('PTI: ${inc.ptiSaude}', cor: Cores.sucesso),
                        for (final alergia in dossie.alergiasAlimentares)
                          Etiqueta(alergia, cor: Cores.perigo, icone: Icons.warning_amber_rounded),
                      ],
                    ),
                  ],
                ),
              ),
              Medidor3D(valor: evolucao, rotulo: 'PEI Global', cor: Cores.inclusao, tamanho: 92),
            ],
          ),
          const SizedBox(height: Espaco.g),

          // Cartões das áreas sensoriais e funcionais ao redor do aluno (Referência Health+)
          Wrap(
            spacing: Espaco.p,
            runSpacing: Espaco.p,
            children: [
              for (final area in AreaPei.values)
                _CartaoAreaPei(area: area, metas: dossie.metas.where((m) => m.area == area).toList()),
            ],
          ),
          const SizedBox(height: Espaco.g),

          SeletorCapsulaFluida<int>(
            valorSelecionado: _aba,
            corDestaque: Cores.inclusao,
            itens: [
              ItemCapsula(valor: 0, rotulo: 'Metas PEI', icone: Icons.flag_outlined, badge: '${dossie.metas.length}'),
              ItemCapsula(valor: 1, rotulo: 'Currículo Adaptado', icone: Icons.menu_book_outlined, badge: '${dossie.adaptacoes.length}'),
              const ItemCapsula(valor: 2, rotulo: 'PTI Clínica', icone: Icons.health_and_safety_outlined),
              const ItemCapsula(valor: 3, rotulo: 'Diário AEE', icone: Icons.note_alt_outlined),
              const ItemCapsula(valor: 4, rotulo: 'Linha Tempo', icone: Icons.timeline_rounded),
            ],
            aoMudar: (v) => setState(() => _aba = v),
          ),
          const SizedBox(height: Espaco.g),

          if (_aba == 0) ...[
            if (dossie.metas.isEmpty)
              Aviso(
                titulo: 'Aluno sem PEI cadastrado',
                texto: 'Crie a primeira meta pedagógica integrada ao PTI da saúde para iniciar o acompanhamento.',
                cor: Cores.alerta,
                acao: FilledButton(
                  onPressed: () => _novaMeta(context, a.id),
                  child: const Text('Criar PEI'),
                ),
              )
            else ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Metas PEI ↔ PTI Saúde', style: t.titleMedium),
                  OutlinedButton.icon(
                    onPressed: () => _novaMeta(context, a.id),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Nova meta'),
                  ),
                ],
              ),
              const SizedBox(height: Espaco.m),
              for (final m in dossie.metas) ...[
                Container(
                  padding: const EdgeInsets.all(Espaco.m),
                  decoration: BoxDecoration(
                    color: Cores.fundo,
                    borderRadius: BorderRadius.circular(Raio.m),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(m.area.icone, color: m.area.cor, size: 18),
                          const SizedBox(width: Espaco.p),
                          Expanded(child: Text(m.titulo, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600))),
                          Etiqueta(m.concluida ? 'Concluída' : Formato.porcento(m.progresso, casas: 0), cor: m.concluida ? Cores.sucesso : m.area.cor),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('Origem PTI: ${m.origemPti} · Prazo: ${Formato.diaMes(m.prazo)}', style: t.bodySmall),
                      const SizedBox(height: Espaco.p),
                      Row(
                        children: [
                          Expanded(child: BarraProgresso(valor: m.progresso, cor: m.concluida ? Cores.sucesso : m.area.cor)),
                          const SizedBox(width: Espaco.m),
                          if (!m.concluida)
                            TextButton.icon(
                              onPressed: () => ref.read(peiProvider.notifier).avancarMeta(a.id, m.id),
                              icon: const Icon(Icons.trending_up_rounded, size: 16),
                              label: const Text('+25%'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Espaco.p),
              ],
            ],
          ] else if (_aba == 1) ...[
            Text('Adaptações Curriculares Ativas', style: t.titleMedium),
            const SizedBox(height: Espaco.m),
            for (final ad in dossie.adaptacoes) ...[
              Container(
                padding: const EdgeInsets.all(Espaco.m),
                decoration: BoxDecoration(color: Cores.fundo, borderRadius: BorderRadius.circular(Raio.m)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: Espaco.p,
                      children: [
                        Etiqueta(ad.disciplina, cor: Cores.primaria),
                        Etiqueta(ad.responsavelAee, cor: Cores.inclusao),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text('Recurso: ${ad.recurso}', style: t.bodyMedium),
                    const SizedBox(height: 2),
                    Text('Avaliação adaptada: ${ad.estrategiaAvaliacao}', style: t.bodySmall),
                  ],
                ),
              ),
              const SizedBox(height: Espaco.p),
            ],
          ] else if (_aba == 2) ...[
            PainelPlanosClinicos(aluno: a),
          ] else if (_aba == 3) ...[
            PainelDiarioAee(aluno: a),
          ] else ...[
            Text('Linha do Tempo Integrada (Saúde ↔ Escola)', style: t.titleMedium),
            const SizedBox(height: Espaco.m),
            for (final ev in dossie.linhaTempo) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    margin: const EdgeInsets.only(top: 5),
                    decoration: const BoxDecoration(color: Cores.inclusao, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: Espaco.m),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${ev.origem} · ${Formato.data(ev.data)}', style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: Cores.inclusao)),
                        Text(ev.descricao, style: t.bodyMedium),
                        Text('Profissional: ${ev.profissional}', style: t.bodySmall),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Espaco.m),
            ],
          ],
        ],
      ),
    );
  }

  Future<void> _novaMeta(BuildContext context, String alunoId) async {
    var area = AreaPei.comunicacao;
    final tituloCtrl = TextEditingController();
    final ptiCtrl = TextEditingController();

    await mostrarCadastroEmPassos(
      context,
      titulo: 'Nova Meta do PEI',
      subtitulo: 'Alinhada ao PTI da Saúde e ao AEE',
      preenchimentoRapido: () {
        tituloCtrl.text = 'Uso de rotina visual com pictogramas na troca de aulas';
        ptiCtrl.text = 'CAPS Infantil · Fonoaudiologia';
      },
      passos: [
        PassoCadastro(
          titulo: 'Área e Meta',
          construir: (ctx) => StatefulBuilder(
            builder: (ctx, setS) => Column(
              children: [
                DropdownButtonFormField<AreaPei>(
                  initialValue: area,
                  decoration: const InputDecoration(labelText: 'Área do desenvolvimento'),
                  items: [for (final ar in AreaPei.values) DropdownMenuItem(value: ar, child: Text(ar.titulo))],
                  onChanged: (v) => setS(() => area = v ?? area),
                ),
                const SizedBox(height: Espaco.m),
                TextField(controller: tituloCtrl, decoration: const InputDecoration(labelText: 'Descrição da meta')),
                const SizedBox(height: Espaco.m),
                TextField(controller: ptiCtrl, decoration: const InputDecoration(labelText: 'Vínculo com PTI da saúde')),
              ],
            ),
          ),
        ),
      ],
      aoConcluir: () async {
        ref.read(peiProvider.notifier).adicionarMeta(
              alunoId,
              MetaPei(
                id: 'meta-${DateTime.now().millisecondsSinceEpoch}',
                area: area,
                titulo: tituloCtrl.text.trim().isEmpty ? 'Acompanhamento individual em sala' : tituloCtrl.text.trim(),
                origemPti: ptiCtrl.text.trim().isEmpty ? 'AEE da unidade' : ptiCtrl.text.trim(),
                progresso: 0.25,
                prazo: DateTime.now().add(const Duration(days: 30)),
              ),
            );
      },
    );
    tituloCtrl.dispose();
    ptiCtrl.dispose();
  }
}

class _CartaoAreaPei extends StatelessWidget {
  const _CartaoAreaPei({required this.area, required this.metas});
  final AreaPei area;
  final List<MetaPei> metas;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final media = metas.isEmpty ? 0.0 : metas.fold(0.0, (s, m) => s + m.progresso) / metas.length;
    return Container(
      width: 158,
      padding: const EdgeInsets.all(Espaco.m),
      decoration: BoxDecoration(
        color: area.cor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(Raio.m),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(area.icone, size: 18, color: area.cor),
              const SizedBox(width: 6),
              Text(metas.isEmpty ? 'Sem meta' : Formato.porcento(media, casas: 0), style: TextStyle(fontWeight: FontWeight.w700, color: area.cor, fontSize: 12.5)),
            ],
          ),
          const SizedBox(height: 4),
          Text(area.titulo, style: t.bodySmall?.copyWith(color: Cores.texto, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
