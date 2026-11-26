import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dominio/modelos.dart';

/// Cadastro de um pedido de vaga em 4 passos, com preenchimento rápido.
/// Devolve o pedido montado (ou nulo se a pessoa fechou).
Future<PedidoVaga?> novoPedidoDeVaga(BuildContext context, {required List<String> bairros, required DateTime hoje}) async {
  final f = _Formulario();
  PedidoVaga? feito;
  await mostrarCadastroEmPassos(
    context,
    titulo: 'Novo pedido de vaga',
    subtitulo: 'Creche e pré-escola. A família recebe o aviso no app quando a vaga sair.',
    preenchimentoRapido: () => f.preencherExemplo(bairros, hoje),
    passos: [
      PassoCadastro(
        titulo: 'Criança',
        valido: () => f.crianca.text.trim().length > 2 && f.nascimento != null,
        construir: (context) => _Campos([
          TextField(controller: f.crianca, decoration: const InputDecoration(labelText: 'Nome completo da criança')),
          _CampoData(rotulo: 'Data de nascimento', valor: f.nascimento, hoje: hoje, aoEscolher: (d) => f.nascimento = d),
        ]),
      ),
      PassoCadastro(
        titulo: 'Responsável',
        valido: () => f.responsavel.text.trim().length > 2 && f.bairro != null,
        construir: (context) => _Campos([
          TextField(controller: f.responsavel, decoration: const InputDecoration(labelText: 'Nome do responsável')),
          TextField(controller: f.telefone, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Celular (WhatsApp)')),
          DropdownButtonFormField<String>(
            initialValue: f.bairro,
            decoration: const InputDecoration(labelText: 'Bairro onde mora'),
            items: [for (final b in bairros) DropdownMenuItem(value: b, child: Text(b))],
            onChanged: (b) => f.bairro = b,
          ),
        ]),
      ),
      PassoCadastro(
        titulo: 'Prioridade',
        construir: (context) => StatefulBuilder(
          builder: (context, atualizar) => _Campos([
            Text('A família tem algum direito de prioridade?', style: Theme.of(context).textTheme.titleMedium),
            RadioGroup<String?>(
              groupValue: f.prioridade,
              onChanged: (v) => atualizar(() => f.prioridade = v),
              child: Column(
                children: [
                  for (final p in const [null, 'Mãe trabalhadora', 'Medida protetiva', 'Criança com deficiência', 'Família no CadÚnico'])
                    RadioListTile<String?>(
                      value: p,
                      title: Text(p ?? 'Nenhuma'),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Raio.m)),
                    ),
                ],
              ),
            ),
          ]),
        ),
      ),
      PassoCadastro(
        titulo: 'Revisão',
        construir: (context) => _Campos([
          Text('Confira antes de concluir', style: Theme.of(context).textTheme.titleMedium),
          _Linha('Criança', f.crianca.text),
          _Linha('Nascimento', f.nascimento == null ? '—' : Formato.data(f.nascimento!)),
          _Linha('Responsável', f.responsavel.text),
          _Linha('Celular', f.telefone.text.isEmpty ? '—' : f.telefone.text),
          _Linha('Bairro', f.bairro ?? '—'),
          _Linha('Prioridade', f.prioridade ?? 'Nenhuma'),
          const DicaSistema(texto: 'Depois de concluir, use "Matrícula automática" para o sistema achar a vaga mais perto.'),
        ]),
      ),
    ],
    aoConcluir: () async {
      feito = PedidoVaga(
        id: 'novo-${DateTime.now().microsecondsSinceEpoch}',
        crianca: f.crianca.text.trim(),
        nascimento: f.nascimento!,
        bairro: f.bairro!,
        responsavel: f.responsavel.text.trim(),
        pedidoEm: hoje,
        prioridade: f.prioridade,
      );
    },
  );
  f.descartar();
  return feito;
}

class _Formulario {
  final crianca = TextEditingController();
  final responsavel = TextEditingController();
  final telefone = TextEditingController();
  DateTime? nascimento;
  String? bairro;
  String? prioridade;

  /// Preenche com valores comuns para a pessoa só revisar e ajustar.
  void preencherExemplo(List<String> bairros, DateTime hoje) {
    if (crianca.text.isEmpty) crianca.text = 'Laura Martins Ribeiro';
    nascimento ??= DateTime(hoje.year - 2, 5, 14);
    if (responsavel.text.isEmpty) responsavel.text = 'Camila Martins Ribeiro';
    if (telefone.text.isEmpty) telefone.text = '(18) 99712-4401';
    bairro ??= bairros.first;
  }

  void descartar() {
    crianca.dispose();
    responsavel.dispose();
    telefone.dispose();
  }
}

class _Campos extends StatelessWidget {
  const _Campos(this.filhos);
  final List<Widget> filhos;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [for (final (i, f) in filhos.indexed) ...[if (i > 0) const SizedBox(height: Espaco.g), f]],
  );
}

class _Linha extends StatelessWidget {
  const _Linha(this.rotulo, this.valor);
  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [SizedBox(width: 150, child: Text(rotulo, style: t.bodySmall)), Expanded(child: Text(valor, style: t.bodyMedium))],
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
  late DateTime? _valor = widget.valor;

  @override
  void didUpdateWidget(_CampoData old) {
    super.didUpdateWidget(old);
    if (widget.valor != null) _valor = widget.valor;
  }

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(Raio.m),
    onTap: () async {
      final d = await showDatePicker(
        context: context,
        firstDate: DateTime(widget.hoje.year - 6),
        lastDate: widget.hoje,
        initialDate: _valor ?? DateTime(widget.hoje.year - 2),
      );
      if (d != null) {
        setState(() => _valor = d);
        widget.aoEscolher(d);
      }
    },
    child: InputDecorator(
      decoration: InputDecoration(labelText: widget.rotulo, suffixIcon: const Icon(Icons.calendar_month_outlined)),
      child: Text(_valor == null ? 'Escolher' : Formato.data(_valor!)),
    ),
  );
}
