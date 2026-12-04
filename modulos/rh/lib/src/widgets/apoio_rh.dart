import 'package:flutter/material.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dominio/pessoas.dart';

/// Iniciais da pessoa num quadrado com a cor do sistema.
class AvatarPessoa extends StatelessWidget {
  const AvatarPessoa(this.pessoa, {super.key, this.tamanho = 40});
  final Colaborador pessoa;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    final cor = Theme.of(context).colorScheme.primary;
    final partes = pessoa.nome.split(' ');
    return Container(
      width: tamanho,
      height: tamanho,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: cor.withValues(alpha: .12), borderRadius: BorderRadius.circular(Raio.m)),
      child: Text('${partes.first[0]}${partes.length > 1 ? partes[1][0] : ''}', style: TextStyle(fontWeight: FontWeight.w800, color: cor, fontSize: tamanho * .32)),
    );
  }
}

String tempoDeCasa(DateTime admissao, DateTime hoje) {
  final meses = (hoje.year - admissao.year) * 12 + hoje.month - admissao.month;
  if (meses < 12) return '${meses < 1 ? 1 : meses} ${meses == 1 ? 'mês' : 'meses'}';
  final anos = meses ~/ 12;
  return '$anos ${anos == 1 ? 'ano' : 'anos'}';
}
