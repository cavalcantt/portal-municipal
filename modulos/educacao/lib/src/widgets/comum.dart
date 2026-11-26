import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

/// Cor da frequência: verde a partir de 90%, laranja até 75%, vermelho abaixo.
Color corFrequencia(double f) => f >= .9 ? Cores.sucesso : (f >= .75 ? Cores.alerta : Cores.perigo);

/// Cor da média: verde a partir de 7, laranja a partir de 6, vermelho abaixo.
Color corMedia(double m) => m >= 7 ? Cores.sucesso : (m >= 6 ? Cores.alerta : Cores.perigo);

/// Avatar redondo com as iniciais (lista de alunos).
class Iniciais extends StatelessWidget {
  const Iniciais(this.nome, {super.key, this.cor = Cores.primaria});
  final String nome;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    final p = nome.trim().split(RegExp(r'\s+'));
    final txt = (p.first[0] + (p.length > 1 ? p.last[0] : '')).toUpperCase();
    return CircleAvatar(
      radius: 16,
      backgroundColor: cor.withValues(alpha: .12),
      child: Text(txt, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: cor)),
    );
  }
}

/// Nome do aluno com o avatar ao lado.
class NomeComAvatar extends StatelessWidget {
  const NomeComAvatar(this.nome, {super.key, this.sub});
  final String nome;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Row(
      children: [
        Iniciais(nome),
        const SizedBox(width: Espaco.m),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(nome, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
              if (sub != null) Text(sub!, style: t.bodySmall, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ],
    );
  }
}
