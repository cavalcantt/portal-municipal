import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dominio/modelos.dart';

/// Cadastro em passos de novo aluno com leitura de documento por OCR e preenchimento rápido.
Future<Aluno?> novoAlunoModal(
  BuildContext context, {
  required List<Escola> escolas,
  required List<Turma> turmas,
  required DateTime hoje,
}) async {
  final f = _FormularioAluno();
  Aluno? criado;

  await mostrarCadastroEmPassos(
    context,
    titulo: 'Cadastro de aluno',
    subtitulo: 'Matrícula com preenchimento em passos e leitura inteligente de documento (OCR).',
    preenchimentoRapido: () => f.preencherExemplo(escolas, turmas, hoje),
    aoConcluir: () async {},
    passos: [
      PassoCadastro(
        titulo: 'Identificação & OCR',
        valido: () => f.nome.text.trim().length > 3 && f.nascimento != null,
        construir: (context) => StatefulBuilder(
          builder: (context, atualizar) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(Espaco.m),
                decoration: BoxDecoration(
                  color: Cores.infoSuave,
                  borderRadius: BorderRadius.circular(Raio.m),
                  border: Border.all(color: Cores.info.withValues(alpha: .3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.document_scanner_outlined, color: Cores.info, size: 28),
                    const SizedBox(width: Espaco.m),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Leitura automática de documento (OCR)', style: TextStyle(fontWeight: FontWeight.w700)),
                          SizedBox(height: 2),
                          Text('Envie foto da Certidão de Nascimento ou RG para preencher sozinho.', style: TextStyle(fontSize: 12.5)),
                        ],
                      ),
                    ),
                    const SizedBox(width: Espaco.m),
                    FilledButton.tonalIcon(
                      onPressed: () {
                        f.simularOcr();
                        atualizar(() {});
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Certidão de nascimento processada via OCR. Dados preenchidos!')),
                        );
                      },
                      icon: const Icon(Icons.camera_alt_outlined, size: 16),
                      label: const Text('Ler documento'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: Espaco.g),
              TextField(
                controller: f.nome,
                decoration: const InputDecoration(labelText: 'Nome completo do aluno', border: OutlineInputBorder()),
              ),
              const SizedBox(height: Espaco.m),
              TextField(
                controller: f.cpf,
                decoration: const InputDecoration(labelText: 'CPF ou Matrícula da Certidão', border: OutlineInputBorder()),
              ),
              const SizedBox(height: Espaco.m),
              _CampoData(rotulo: 'Data de nascimento', valor: f.nascimento, hoje: hoje, aoEscolher: (d) => f.nascimento = d),
            ],
          ),
        ),
      ),
      PassoCadastro(
        titulo: 'Família & Endereço',
        valido: () => f.responsavel.text.trim().length > 2 && f.bairro != null,
        construir: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: f.responsavel,
              decoration: const InputDecoration(labelText: 'Nome do responsável legal', border: OutlineInputBorder()),
            ),
            const SizedBox(height: Espaco.m),
            TextField(
              controller: f.telefone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Telefone de contato (WhatsApp)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: Espaco.m),
            DropdownButtonFormField<String>(
              initialValue: f.bairro,
              decoration: const InputDecoration(labelText: 'Bairro de residência', border: OutlineInputBorder()),
              items: [
                for (final b in const ['Centro', 'São Geraldo', 'Copacabana', 'Industrial', 'Zona Rural'])
                  DropdownMenuItem(value: b, child: Text(b)),
              ],
              onChanged: (b) => f.bairro = b,
            ),
            const SizedBox(height: Espaco.m),
            SwitchListTile(
              title: const Text('Utiliza transporte escolar municipal'),
              subtitle: const Text('Linha rural ou itinerário escolar'),
              value: f.transporte,
              onChanged: (v) => f.transporte = v,
            ),
            SwitchListTile(
              title: const Text('Família beneficiária do Bolsa Família'),
              subtitle: const Text('Condicionalidade de frequência mínima obrigatória'),
              value: f.bolsaFamilia,
              onChanged: (v) => f.bolsaFamilia = v,
            ),
          ],
        ),
      ),
      PassoCadastro(
        titulo: 'Unidade & Turma',
        valido: () => f.escolaId != null && f.turmaId != null,
        construir: (context) => StatefulBuilder(
          builder: (context, atualizar) {
            final turmasDaEscola = turmas.where((t) => t.escolaId == f.escolaId).toList();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: f.escolaId,
                  decoration: const InputDecoration(labelText: 'Unidade Escolar', border: OutlineInputBorder()),
                  items: [
                    for (final e in escolas) DropdownMenuItem(value: e.id, child: Text(e.nome)),
                  ],
                  onChanged: (e) {
                    atualizar(() {
                      f.escolaId = e;
                      f.turmaId = null;
                    });
                  },
                ),
                const SizedBox(height: Espaco.m),
                DropdownButtonFormField<String>(
                  initialValue: f.turmaId,
                  decoration: const InputDecoration(labelText: 'Turma / Série', border: OutlineInputBorder()),
                  items: [
                    for (final t in turmasDaEscola) DropdownMenuItem(value: t.id, child: Text('${t.nome} (${t.turno.rotulo})')),
                  ],
                  onChanged: (t) => atualizar(() => f.turmaId = t),
                ),
                const SizedBox(height: Espaco.m),
                SwitchListTile(
                  title: const Text('Aluno público da Educação Inclusiva'),
                  subtitle: const Text('Necessidades especiais com plano pedagógico individualizado (PEI)'),
                  value: f.inclusao,
                  onChanged: (v) => atualizar(() => f.inclusao = v),
                ),
              ],
            );
          },
        ),
      ),
      PassoCadastro(
        titulo: 'Revisão',
        construir: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Confira os dados do novo aluno:', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: Espaco.m),
            _ItemRevisao(rotulo: 'Nome completo', valor: f.nome.text),
            _ItemRevisao(rotulo: 'Nascimento', valor: f.nascimento == null ? '—' : Formato.data(f.nascimento!)),
            _ItemRevisao(rotulo: 'Responsável', valor: f.responsavel.text),
            _ItemRevisao(rotulo: 'Bairro', valor: f.bairro ?? '—'),
            _ItemRevisao(rotulo: 'Transporte escolar', valor: f.transporte ? 'Sim' : 'Não'),
            _ItemRevisao(rotulo: 'Bolsa Família', valor: f.bolsaFamilia ? 'Sim' : 'Não'),
            _ItemRevisao(rotulo: 'Inclusão / PEI', valor: f.inclusao ? 'Sim' : 'Não'),
          ],
        ),
      ),
    ],
  );

  if (f.nome.text.trim().length > 3 && f.nascimento != null && f.escolaId != null && f.turmaId != null) {
    criado = Aluno(
      id: 'aluno-${DateTime.now().millisecondsSinceEpoch}',
      nome: f.nome.text.trim(),
      nascimento: f.nascimento!,
      escolaId: f.escolaId!,
      turmaId: f.turmaId!,
      responsavel: f.responsavel.text.trim(),
      frequencia: 1.0,
      transporte: f.transporte,
      bolsaFamilia: f.bolsaFamilia,
    );
  }

  return criado;
}

class _FormularioAluno {
  final nome = TextEditingController();
  final cpf = TextEditingController();
  final responsavel = TextEditingController();
  final telefone = TextEditingController();
  DateTime? nascimento;
  String? bairro;
  String? escolaId;
  String? turmaId;
  bool transporte = false;
  bool bolsaFamilia = false;
  bool inclusao = false;

  void simularOcr() {
    nome.text = 'Matheus Henrique de Souza';
    cpf.text = '123456 01 55 2020 1 00123 456 0001234-55';
    responsavel.text = 'Juliana Ferreira de Souza';
    telefone.text = '(18) 99761-4321';
    nascimento = DateTime(2018, 5, 14);
    bairro = 'São Geraldo';
    bolsaFamilia = true;
  }

  void preencherExemplo(List<Escola> escolas, List<Turma> turmas, DateTime hoje) {
    nome.text = 'Beatriz Albuquerque Silveira';
    cpf.text = '521.894.238-11';
    responsavel.text = 'Fernanda Albuquerque Silveira';
    telefone.text = '(18) 99812-7744';
    nascimento = DateTime(hoje.year - 7, 3, 20);
    bairro = 'Centro';
    if (escolas.isNotEmpty) {
      escolaId = escolas.first.id;
      final t = turmas.where((t) => t.escolaId == escolaId).firstOrNull;
      if (t != null) turmaId = t.id;
    }
    transporte = true;
    bolsaFamilia = true;
  }
}

class _ItemRevisao extends StatelessWidget {
  const _ItemRevisao({required this.rotulo, required this.valor});
  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Espaco.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 140, child: Text(rotulo, style: t.bodySmall?.copyWith(fontWeight: FontWeight.w700))),
          Expanded(child: Text(valor, style: t.bodyMedium)),
        ],
      ),
    );
  }
}

class _CampoData extends StatefulWidget {
  const _CampoData({required this.rotulo, required this.valor, required this.hoje, required this.aoEscolher});
  final String rotulo;
  final DateTime? valor;
  final DateTime hoje;
  final ValueChanged<DateTime> aoEscolher;

  @override
  State<_CampoData> createState() => _CampoDataState();
}

class _CampoDataState extends State<_CampoData> {
  DateTime? _valor;

  @override
  void initState() {
    super.initState();
    _valor = widget.valor;
  }

  @override
  Widget build(BuildContext context) {
    final v = _valor;
    return OutlinedButton.icon(
      onPressed: () async {
        final d = await showDatePicker(
          context: context,
          initialDate: v ?? DateTime(widget.hoje.year - 6),
          firstDate: DateTime(widget.hoje.year - 18),
          lastDate: widget.hoje,
        );
        if (d != null) {
          setState(() => _valor = d);
          widget.aoEscolher(d);
        }
      },
      icon: const Icon(Icons.calendar_today_outlined, size: 18),
      label: Text(v == null ? widget.rotulo : '${widget.rotulo}: ${Formato.data(v)}'),
    );
  }
}
