import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

/// Modal de cadastro simples (categoria, unidade, local, setor) na modal padrão.
/// [salvar] devolve a mensagem de erro, ou nulo se deu certo; o erro aparece
/// dentro da modal, sem fechar.
Future<void> abrirFormularioSimples(
  BuildContext context, {
  required String titulo,
  required Widget Function(BuildContext context, void Function(VoidCallback) atualizar) campos,
  required String? Function() salvar,
  String? subtitulo,
  String textoSalvar = 'Salvar',
  String? sucesso,
}) {
  final erro = ValueNotifier<String?>(null);
  return mostrarModal<void>(
    context,
    titulo: titulo,
    subtitulo: subtitulo,
    conteudo: (ctx) => StatefulBuilder(
      builder: (ctx, set) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          campos(ctx, set),
          ValueListenableBuilder<String?>(
            valueListenable: erro,
            builder: (_, e, _) => e == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(top: Espaco.g),
                    child: Aviso(titulo: 'Confira', texto: e, cor: Cores.perigo, icone: Icons.block_rounded),
                  ),
          ),
        ],
      ),
    ),
    acoes: (ctx) => [
      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
      FilledButton(
        onPressed: () {
          final e = salvar();
          erro.value = e;
          if (e != null) return;
          Navigator.pop(ctx);
          if (sucesso != null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(sucesso)));
        },
        child: Text(textoSalvar),
      ),
    ],
  );
}

/// Roda a ação e devolve a mensagem do erro de regra (ou nulo).
String? tentar(void Function() acao) {
  try {
    acao();
    return null;
  } on ArgumentError catch (e) {
    return '${e.message}';
  }
}

/// Número digitado em português: "1.234,50" e "13,5" e também "13.50".
double? numero(String texto) {
  final t = texto.trim().replaceAll('R\$', '').replaceAll(' ', '');
  if (t.isEmpty) return null;
  return double.tryParse(t.contains(',') ? t.replaceAll('.', '').replaceAll(',', '.') : t);
}

/// Botão "Ativo / Inativo" padrão dos cadastros.
class InterruptorAtivo extends StatelessWidget {
  const InterruptorAtivo({super.key, required this.ativo, required this.aoMudar});
  final bool ativo;
  final ValueChanged<bool> aoMudar;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    value: ativo,
    onChanged: aoMudar,
    title: Text(ativo ? 'Ativo' : 'Inativo'),
    subtitle: const Text('Inativo não aparece para escolher, mas o histórico continua'),
  );
}

/// Ícones que a categoria pode usar.
const iconesCategoria = <IconData>[
  Icons.inventory_2_outlined,
  Icons.inventory_rounded,
  Icons.science_outlined,
  Icons.local_florist_outlined,
  Icons.menu_book_outlined,
  Icons.local_fire_department_outlined,
  Icons.health_and_safety_outlined,
  Icons.cleaning_services_outlined,
  Icons.local_shipping_outlined,
  Icons.edit_note_outlined,
  Icons.restaurant_outlined,
  Icons.school_outlined,
  Icons.medication_outlined,
  Icons.build_outlined,
  Icons.computer_outlined,
  Icons.checkroom_outlined,
];

/// Linha com título, explicação e interruptor (serve dentro de cartões, onde
/// o SwitchListTile não pode ficar).
class LinhaInterruptor extends StatelessWidget {
  const LinhaInterruptor({super.key, required this.titulo, required this.valor, required this.aoMudar, this.subtitulo});
  final String titulo;
  final String? subtitulo;
  final bool valor;
  final ValueChanged<bool> aoMudar;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Espaco.p),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(titulo, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                if (subtitulo != null) Text(subtitulo!, style: t.bodySmall),
              ],
            ),
          ),
          Switch(value: valor, onChanged: aoMudar),
        ],
      ),
    );
  }
}
