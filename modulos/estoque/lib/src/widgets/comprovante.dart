import 'package:cadastros/cadastros.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dominio/movimento.dart';
import 'apoio.dart';

/// Comprovante do lançamento no celular, em forma de ticket: o que foi feito,
/// por quem e quando, com o número do lançamento embaixo.
Future<void> mostrarComprovante(BuildContext context, WidgetRef ref, Movimento m) {
  final cad = ref.read(cadastrosProvider);
  final item = cad.item(m.item);
  final linhas = <(String, String)>[
    ('Material', item?.descricao ?? m.item),
    ('Quantidade', quantidadeCurta(cad, m.item, m.quantidade)),
    if (m.origem != null) ('Saiu de', nomeLocal(cad, m.origem)),
    if (m.destino != null) ('Foi para', nomeLocal(cad, m.destino)),
    if (m.lote != null) ('Lote', m.lote!),
    ('Quem lançou', m.quem),
    ('Data e hora', Formato.dataHora(m.quando)),
  ];
  return mostrarTicket(
    context,
    titulo: '${m.tipo.rotulo} ${_masculino.contains(m.tipo) ? 'registrado' : 'registrada'}',
    subtitulo: 'O saldo e o mapa já foram atualizados.',
    rotuloCodigo: 'Nº DO LANÇAMENTO',
    linhas: linhas,
    codigo: m.id,
  );
}

/// Tipos com nome masculino ("Ajuste de inventário registrado").
const _masculino = {TipoMovimento.ajuste, TipoMovimento.descarte};
