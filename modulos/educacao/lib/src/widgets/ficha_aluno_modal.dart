import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dominio/modelos.dart';
import '../dominio/rede.dart';
import 'comum.dart';
import 'ficha_aluno_documentos.dart';
import 'ficha_aluno_evolucao.dart';

/// Modal completo do aluno com abas: Visão Geral, Documentações (com pastas 3D) e Evolução.
void mostrarFichaAlunoModal(
  BuildContext context, {
  required Aluno aluno,
  required RedeEducacao rede,
  bool ocultarDadosClinicos = false,
}) {
  mostrarModal<void>(
    context,
    titulo: aluno.nome,
    subtitulo: '${aluno.codigo} · ${aluno.idadeEm(rede.hoje)} anos · ${rede.escola(aluno.escolaId).nome}',
    acoes: (ctx) => [
      OutlinedButton(
        onPressed: () => Navigator.pop(ctx),
        child: const Text('Fechar'),
      ),
    ],
    conteudo: (ctx) => _ConteudoFichaAluno(
      aluno: aluno,
      rede: rede,
      ocultarDadosClinicos: ocultarDadosClinicos,
    ),
  );
}

class _ConteudoFichaAluno extends StatefulWidget {
  const _ConteudoFichaAluno({
    required this.aluno,
    required this.rede,
    this.ocultarDadosClinicos = false,
  });

  final Aluno aluno;
  final RedeEducacao rede;
  final bool ocultarDadosClinicos;

  @override
  State<_ConteudoFichaAluno> createState() => _ConteudoFichaAlunoState();
}

class _ConteudoFichaAlunoState extends State<_ConteudoFichaAluno> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  int _abaAtiva = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging && _tabController.index != _abaAtiva) {
        setState(() => _abaAtiva = _tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final a = widget.aluno;
    final rede = widget.rede;

    return SizedBox(
      width: 720,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Barra de navegação em cápsula fluida 3D
          SeletorCapsulaFluida<int>(
            altura: 46,
            valorSelecionado: _abaAtiva,
            corDestaque: Cores.primaria,
            itens: [
              const ItemCapsula(valor: 0, rotulo: 'Visão Geral', icone: Icons.person_pin_rounded),
              ItemCapsula(
                valor: 1,
                rotulo: 'Documentos',
                icone: Icons.folder_special_rounded,
                badge: a.inclusao != null ? '4' : '3',
              ),
              const ItemCapsula(valor: 2, rotulo: 'Evolução e Médias', icone: Icons.auto_graph_rounded),
            ],
            aoMudar: (idx) {
              setState(() => _abaAtiva = idx);
              _tabController.animateTo(idx);
            },
          ),
          const SizedBox(height: Espaco.m),

          // Conteúdo das Abas
          SizedBox(
            height: 480,
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildAbaVisaoGeral(context, a, rede, t),
                AbaDocumentacoesAluno(aluno: a, rede: rede),
                AbaEvolucaoAluno(aluno: a),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // ABA 1: VISÃO GERAL (RICA E HUMANIZADA)
  // ==========================================
  Widget _buildAbaVisaoGeral(BuildContext context, Aluno a, RedeEducacao rede, TextTheme t) {
    final i = a.inclusao;
    final media = a.media ?? 7.5;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Banner do Aluno com RA e Badges
          Container(
            padding: const EdgeInsets.all(Espaco.m),
            decoration: BoxDecoration(
              color: Cores.fundo,
              borderRadius: BorderRadius.circular(Raio.m),
              border: Border.all(color: Cores.borda),
            ),
            child: Row(
              children: [
                Iniciais(a.nome, raio: 26, cor: a.media != null ? corMedia(a.media!) : Cores.primaria),
                const SizedBox(width: Espaco.m),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: Espaco.p,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(a.nome, style: t.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                          Etiqueta(a.codigo, cor: Cores.primaria),
                          if (a.bolsaFamilia) const Etiqueta('Bolsa Família', cor: Cores.alerta),
                          if (i != null && !widget.ocultarDadosClinicos)
                            Etiqueta(i.condicao.rotulo, cor: Cores.inclusao)
                          else if (i != null)
                            const Etiqueta('Acompanhado pelo AEE · Prof.ª Luciana Ferreira', cor: Cores.inclusao),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Nascimento: ${Formato.data(a.nascimento)} (${a.idadeEm(rede.hoje)} anos) · Matrícula 2026 Ativa',
                        style: t.bodySmall?.copyWith(color: Cores.textoFraco),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Espaco.m),

          // Grid: Vínculo Escolar + Família & Frequência
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(Espaco.m),
                  decoration: BoxDecoration(
                    color: Cores.superficie,
                    borderRadius: BorderRadius.circular(Raio.m),
                    border: Border.all(color: Cores.borda),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Vínculo Escolar & Família', style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: Espaco.p),
                      _itemInfo('Escola', rede.escola(a.escolaId).nome, Icons.school_outlined),
                      _itemInfo('Turma', '${rede.turma(a.turmaId).nome} (${rede.turma(a.turmaId).turno.rotulo})', Icons.groups_outlined),
                      _itemInfo('Professor(a)', rede.turma(a.turmaId).professor, Icons.person_outline_rounded),
                      _itemInfo('Responsável', a.responsavel, Icons.family_restroom_rounded),
                      _itemInfo('Transporte escolar', a.transporte ? 'Sim (Rota municipal)' : 'Não utiliza', Icons.directions_bus_outlined),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: Espaco.m),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(Espaco.m),
                  decoration: BoxDecoration(
                    color: Cores.superficie,
                    borderRadius: BorderRadius.circular(Raio.m),
                    border: Border.all(color: Cores.borda),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Frequência & Rendimento', style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: Espaco.p),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Frequência acumulada:', style: TextStyle(fontSize: 12)),
                          Text(
                            Formato.porcento(a.frequencia),
                            style: TextStyle(fontWeight: FontWeight.w700, color: corFrequencia(a.frequencia)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      BarraProgresso(valor: a.frequencia, cor: corFrequencia(a.frequencia), altura: 8),
                      const SizedBox(height: 2),
                      Text(
                        a.frequencia >= 0.75 ? 'Dentro do limite legal da LDB (mínimo 75%)' : 'Abaixo do limite legal: risco de evasão',
                        style: TextStyle(fontSize: 11, color: a.frequencia >= 0.75 ? Cores.sucesso : Cores.perigo),
                      ),
                      const Divider(height: Espaco.g),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Média do bimestre:', style: TextStyle(fontSize: 12)),
                          Text(
                            a.media != null ? Formato.decimal(media) : '7,5',
                            style: TextStyle(fontWeight: FontWeight.w700, color: corMedia(media)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      BarraProgresso(valor: (media / 10).clamp(0, 1), cor: corMedia(media), altura: 8),
                      const SizedBox(height: 2),
                      Text(
                        media >= 6.0 ? 'Aproveitamento acadêmico satisfatório' : 'Necessita de acompanhamento e recuperação',
                        style: TextStyle(fontSize: 11, color: media >= 6.0 ? Cores.sucesso : Cores.alerta),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Bloco Especial Inclusão (quando for neurodivergente / inclusão e usuário tiver permissão clínica)
          if (i != null && !widget.ocultarDadosClinicos) ...[
            const SizedBox(height: Espaco.m),
            Container(
              padding: const EdgeInsets.all(Espaco.m),
              decoration: BoxDecoration(
                color: Cores.inclusao.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(Raio.m),
                border: Border.all(color: Cores.inclusao.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.psychology_outlined, color: Cores.inclusao, size: 20),
                      const SizedBox(width: Espaco.p),
                      Text('Educação Especial & Inclusiva', style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: Cores.inclusao)),
                      const Spacer(),
                      Etiqueta(i.temLaudo ? 'Laudo Homologado' : 'Aguardando Laudo', cor: i.temLaudo ? Cores.sucesso : Cores.alerta),
                    ],
                  ),
                  const SizedBox(height: Espaco.p),
                  Row(
                    children: [
                      Expanded(child: _itemInfo('Condição', i.condicao.rotulo, Icons.accessibility_new_rounded)),
                      Expanded(child: _itemInfo('Plano de Saúde (PTI)', i.ptiSaude ?? 'Sem PTI cadastrado', Icons.medical_services_outlined)),
                    ],
                  ),
                  const SizedBox(height: Espaco.p),
                  Text('Progresso do PEI (Metas alcançadas: ${Formato.porcento(i.evolucaoPei, casas: 0)})', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  BarraProgresso(valor: i.evolucaoPei, cor: Cores.inclusao, altura: 8),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _itemInfo(String rotulo, String valor, IconData icone) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icone, size: 16, color: Cores.textoFraco),
          const SizedBox(width: Espaco.p),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 12, color: Cores.texto),
                children: [
                  TextSpan(text: '$rotulo: ', style: const TextStyle(color: Cores.textoFraco)),
                  TextSpan(text: valor, style: const TextStyle(fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
