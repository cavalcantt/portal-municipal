import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/providers.dart';
import '../dominio/bem.dart';

void _aviso(BuildContext context, String texto) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));

double? _numero(String t) => double.tryParse(t.trim().replaceAll('.', '').replaceAll(',', '.'));

String _erro(Object e) => switch (e) {
  ArgumentError(:final message) => '$message',
  StateError(:final message) => message,
  _ => '$e',
};

/// Escolha de empresa (CNPJ), filial, sala e responsável. A filial vem da
/// empresa escolhida, mas pode ser trocada (bem emprestado a outra filial).
class _CamposLugar extends StatelessWidget {
  const _CamposLugar({required this.grupo, required this.empresa, required this.filial, required this.sala, required this.responsavel, required this.aoMudar});

  final GrupoEmpresas grupo;
  final String empresa;
  final String filial;
  final TextEditingController sala;
  final TextEditingController responsavel;
  final void Function(String empresa, String filial) aoMudar;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      DropdownButtonFormField<String>(
        isExpanded: true,
        initialValue: empresa,
        decoration: const InputDecoration(labelText: 'Empresa (CNPJ)'),
        items: [for (final e in grupo.ativas) DropdownMenuItem(value: e.codigo, child: Text('${e.nome} · ${e.cnpj}'))],
        onChanged: (v) => v == null ? null : aoMudar(v, grupo.empresa(v)?.pontoApoio ?? filial),
      ),
      const SizedBox(height: Espaco.g),
      DropdownButtonFormField<String>(
        key: ValueKey(filial),
        isExpanded: true,
        initialValue: filial,
        decoration: const InputDecoration(labelText: 'Filial'),
        items: [for (final p in grupo.pontosApoio) DropdownMenuItem(value: p, child: Text(p))],
        onChanged: (v) => v == null ? null : aoMudar(empresa, v),
      ),
      const SizedBox(height: Espaco.g),
      TextField(controller: sala, decoration: const InputDecoration(labelText: 'Sala ou setor', hintText: 'Ex.: Sala de velório 1')),
      const SizedBox(height: Espaco.g),
      TextField(controller: responsavel, decoration: const InputDecoration(labelText: 'Responsável pelo bem')),
    ],
  );
}

/// Cadastro do bem. Com [origem], vem pronto do que o Compras recebeu:
/// descrição, valor, nota e pedido; falta só dizer onde fica.
Future<Bem?> abrirCadastroBem(BuildContext context, WidgetRef ref, {BemACadastrar? origem}) async {
  final grupo = ref.read(empresasGrupoProvider);
  final descricao = TextEditingController(text: origem?.descricao);
  final marca = TextEditingController();
  final serie = TextEditingController();
  final valor = TextEditingController(text: origem == null ? '' : Formato.decimal(origem.valor, casas: 2));
  final nota = TextEditingController(text: origem?.notaFiscal);
  final sala = TextEditingController();
  final responsavel = TextEditingController();
  var categoria = CategoriaBem.mobiliario;
  var empresa = grupo.ativas.first.codigo;
  var filial = grupo.ativas.first.pontoApoio;
  Bem? criado;

  await mostrarModal<void>(
    context,
    titulo: origem == null ? 'Novo bem' : 'Cadastrar bem recebido',
    subtitulo: origem == null ? 'O número de patrimônio sai sozinho' : 'Pedido ${origem.pedido} · ${origem.notaFiscal}',
    conteudo: (ctx) => StatefulBuilder(
      builder: (ctx, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('O bem', style: Theme.of(ctx).textTheme.titleSmall),
          const SizedBox(height: Espaco.m),
          TextField(controller: descricao, decoration: const InputDecoration(labelText: 'Descrição', hintText: 'Ex.: Ar-condicionado split 12.000 BTUs')),
          const SizedBox(height: Espaco.g),
          DropdownButtonFormField<CategoriaBem>(
            isExpanded: true,
            initialValue: categoria,
            decoration: const InputDecoration(labelText: 'Categoria'),
            items: [for (final c in CategoriaBem.values) DropdownMenuItem(value: c, child: Text('${c.rotulo} · vida útil ${c.vidaUtilAnos} anos'))],
            onChanged: (v) => set(() => categoria = v ?? categoria),
          ),
          const SizedBox(height: Espaco.g),
          Row(
            children: [
              Expanded(child: TextField(controller: marca, decoration: const InputDecoration(labelText: 'Marca e modelo'))),
              const SizedBox(width: Espaco.m),
              Expanded(child: TextField(controller: serie, decoration: const InputDecoration(labelText: 'Número de série'))),
            ],
          ),
          const SizedBox(height: Espaco.gg),
          Text('Onde fica', style: Theme.of(ctx).textTheme.titleSmall),
          const SizedBox(height: Espaco.m),
          _CamposLugar(
            grupo: grupo,
            empresa: empresa,
            filial: filial,
            sala: sala,
            responsavel: responsavel,
            aoMudar: (e, f) => set(() {
              empresa = e;
              filial = f;
            }),
          ),
          const SizedBox(height: Espaco.gg),
          Text('Compra', style: Theme.of(ctx).textTheme.titleSmall),
          const SizedBox(height: Espaco.m),
          Row(
            children: [
              Expanded(child: TextField(controller: valor, decoration: const InputDecoration(labelText: 'Valor de compra', prefixText: 'R\$ '))),
              const SizedBox(width: Espaco.m),
              Expanded(child: TextField(controller: nota, decoration: const InputDecoration(labelText: 'Nota fiscal'))),
            ],
          ),
        ],
      ),
    ),
    acoes: (ctx) => [
      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
      FilledButton(
        onPressed: () {
          try {
            criado = ref
                .read(bensProvider.notifier)
                .cadastrar(
                  descricao: descricao.text,
                  categoria: categoria,
                  lugar: (empresa: empresa, filial: filial, sala: sala.text, responsavel: responsavel.text),
                  valor: _numero(valor.text) ?? 0,
                  aquisicao: origem?.chegouEm ?? DateTime.now(),
                  marca: marca.text,
                  serie: serie.text,
                  notaFiscal: nota.text,
                  fornecedor: origem?.fornecedor,
                  pedido: origem?.pedido,
                  origemCompra: origem?.chave,
                );
            Navigator.pop(ctx);
          } catch (e) {
            _aviso(context, _erro(e));
          }
        },
        child: const Text('Cadastrar'),
      ),
    ],
  );
  if (criado != null && context.mounted) _aviso(context, '${criado!.numero} cadastrado. Imprima a plaqueta e cole no bem.');
  return criado;
}

Future<void> abrirTransferenciaBem(BuildContext context, WidgetRef ref, Bem bem) async {
  final grupo = ref.read(empresasGrupoProvider);
  final sala = TextEditingController();
  final responsavel = TextEditingController(text: bem.lugar.responsavel);
  final obs = TextEditingController();
  var empresa = bem.lugar.empresa;
  var filial = bem.lugar.filial;
  await mostrarModal<void>(
    context,
    titulo: 'Transferir ${bem.numero}',
    subtitulo: 'Hoje em ${bem.lugar.filial} · ${bem.lugar.sala}',
    conteudo: (ctx) => StatefulBuilder(
      builder: (ctx, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CamposLugar(
            grupo: grupo,
            empresa: empresa,
            filial: filial,
            sala: sala,
            responsavel: responsavel,
            aoMudar: (e, f) => set(() {
              empresa = e;
              filial = f;
            }),
          ),
          const SizedBox(height: Espaco.g),
          TextField(controller: obs, decoration: const InputDecoration(labelText: 'Observação (opcional)')),
        ],
      ),
    ),
    acoes: (ctx) => [
      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
      FilledButton(
        onPressed: () {
          try {
            ref.read(bensProvider.notifier).transferir(bem.numero, (empresa: empresa, filial: filial, sala: sala.text.trim(), responsavel: responsavel.text.trim()), observacao: obs.text);
            Navigator.pop(ctx);
            _aviso(context, '${bem.numero} transferido.');
          } catch (e) {
            _aviso(context, _erro(e));
          }
        },
        child: const Text('Transferir'),
      ),
    ],
  );
}

/// Manda para a manutenção ou registra a volta, conforme a situação do bem.
Future<void> abrirManutencaoBem(BuildContext context, WidgetRef ref, Bem bem) async {
  final voltando = bem.situacao == SituacaoBem.emManutencao;
  final texto = TextEditingController();
  final custo = TextEditingController();
  await mostrarModal<void>(
    context,
    titulo: voltando ? 'Voltou da manutenção' : 'Mandar para manutenção',
    subtitulo: '${bem.numero} · ${bem.descricao}',
    conteudo: (ctx) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: texto,
          maxLines: 2,
          decoration: InputDecoration(labelText: voltando ? 'O que foi feito (peças trocadas)' : 'Defeito e quem vai consertar'),
        ),
        if (voltando) ...[
          const SizedBox(height: Espaco.g),
          TextField(controller: custo, decoration: const InputDecoration(labelText: 'Custo do conserto', prefixText: 'R\$ ')),
        ],
      ],
    ),
    acoes: (ctx) => [
      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
      FilledButton(
        onPressed: () {
          try {
            final n = ref.read(bensProvider.notifier);
            voltando ? n.voltarManutencao(bem.numero, servico: texto.text, custo: _numero(custo.text) ?? 0) : n.enviarManutencao(bem.numero, motivo: texto.text);
            Navigator.pop(ctx);
          } catch (e) {
            _aviso(context, _erro(e));
          }
        },
        child: Text(voltando ? 'Registrar a volta' : 'Mandar'),
      ),
    ],
  );
}

Future<void> abrirBaixaBem(BuildContext context, WidgetRef ref, Bem bem) async {
  var motivo = MotivoBaixa.quebra;
  final obs = TextEditingController();
  await mostrarModal<void>(
    context,
    titulo: 'Dar baixa em ${bem.numero}',
    subtitulo: 'O bem sai do patrimônio ativo; o histórico continua guardado',
    conteudo: (ctx) => StatefulBuilder(
      builder: (ctx, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DropdownButtonFormField<MotivoBaixa>(
            isExpanded: true,
            initialValue: motivo,
            decoration: const InputDecoration(labelText: 'Motivo'),
            items: [for (final m in MotivoBaixa.values) DropdownMenuItem(value: m, child: Text(m.rotulo))],
            onChanged: (v) => set(() => motivo = v ?? motivo),
          ),
          const SizedBox(height: Espaco.g),
          TextField(controller: obs, decoration: const InputDecoration(labelText: 'Observação (laudo, comprador, boletim)')),
        ],
      ),
    ),
    acoes: (ctx) => [
      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
      FilledButton(
        style: FilledButton.styleFrom(backgroundColor: Cores.perigo),
        onPressed: () {
          try {
            ref.read(bensProvider.notifier).baixar(bem.numero, motivo: motivo, observacao: obs.text);
            Navigator.pop(ctx);
          } catch (e) {
            _aviso(context, _erro(e));
          }
        },
        child: const Text('Dar baixa'),
      ),
    ],
  );
}
