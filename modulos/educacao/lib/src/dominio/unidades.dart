import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

/// Item do almoxarifado central ou setorial da Educação.
@immutable
class ItemAlmoxarifado {
  const ItemAlmoxarifado({
    required this.id,
    required this.codigo,
    required this.nome,
    required this.categoria,
    required this.local,
    required this.saldo,
    required this.minimo,
    required this.maximo,
    required this.custoUnitario,
  });

  final String id;
  final String codigo;
  final String nome;
  final String categoria;
  final String local;
  final int saldo;
  final int minimo;
  final int maximo;
  final double custoUnitario;

  bool get abaixoMinimo => saldo <= minimo;
  double get percentual => maximo <= 0 ? 0.0 : (saldo / maximo).clamp(0.0, 1.0);

  ItemAlmoxarifado copyWith({int? saldo}) => ItemAlmoxarifado(
        id: id,
        codigo: codigo,
        nome: nome,
        categoria: categoria,
        local: local,
        saldo: saldo ?? this.saldo,
        minimo: minimo,
        maximo: maximo,
        custoUnitario: custoUnitario,
      );
}

/// Pedido de reposição das escolas com trilha de etapas (Pedido → Separado → Enviado → Recebido).
@immutable
class PedidoAlmoxarifado {
  const PedidoAlmoxarifado({
    required this.id,
    required this.protocolo,
    required this.escolaNome,
    required this.solicitante,
    required this.itensResumo,
    required this.etapaAtual,
    required this.data,
  });

  final String id;
  final String protocolo;
  final String escolaNome;
  final String solicitante;
  final String itensResumo;
  final int etapaAtual; // 0: Pedido, 1: Separado, 2: Enviado, 3: Recebido
  final DateTime data;

  PedidoAlmoxarifado copyWith({int? etapaAtual}) => PedidoAlmoxarifado(
        id: id,
        protocolo: protocolo,
        escolaNome: escolaNome,
        solicitante: solicitante,
        itensResumo: itensResumo,
        etapaAtual: (etapaAtual ?? this.etapaAtual).clamp(0, 3),
        data: data,
      );
}

/// Bem patrimonial com etiqueta QR Code ou NFC.
@immutable
class BemPatrimonial {
  const BemPatrimonial({
    required this.id,
    required this.tombo,
    required this.descricao,
    required this.escolaNome,
    required this.sala,
    required this.responsavel,
    required this.estado,
    required this.possuiNfc,
  });

  final String id;
  final String tombo;
  final String descricao;
  final String escolaNome;
  final String sala;
  final String responsavel;
  final String estado;
  final bool possuiNfc;
}

enum CategoriaChamado {
  predial('Manutenção Predial', Icons.engineering_outlined, Cores.alerta),
  ti('Suporte de TI', Icons.computer_outlined, Cores.primaria),
  telefonia('Telefonia & Rede', Icons.phone_in_talk_outlined, Cores.info),
  infra('Infraestrutura', Icons.domain_outlined, Cores.inclusao);

  const CategoriaChamado(this.rotulo, this.icone, this.cor);
  final String rotulo;
  final IconData icone;
  final Color cor;
}

/// Chamado de manutenção predial, TI, telefonia ou infraestrutura georreferenciado.
@immutable
class ChamadoUnidade {
  const ChamadoUnidade({
    required this.id,
    required this.protocolo,
    required this.titulo,
    required this.categoria,
    required this.escolaNome,
    required this.urgente,
    required this.status,
    required this.coordenada,
    required this.abertoEm,
    required this.descricao,
  });

  final String id;
  final String protocolo;
  final String titulo;
  final CategoriaChamado categoria;
  final String escolaNome;
  final bool urgente;
  final String status; // Aberto, Em atendimento, Concluído
  final LatLng coordenada;
  final DateTime abertoEm;
  final String descricao;

  ChamadoUnidade copyWith({String? status}) => ChamadoUnidade(
        id: id,
        protocolo: protocolo,
        titulo: titulo,
        categoria: categoria,
        escolaNome: escolaNome,
        urgente: urgente,
        status: status ?? this.status,
        coordenada: coordenada,
        abertoEm: abertoEm,
        descricao: descricao,
      );
}

/// Agendamento de espaços físicos escolares (quadras, auditórios, laboratórios).
@immutable
class AgendamentoEspaco {
  const AgendamentoEspaco({
    required this.id,
    required this.espaco,
    required this.escolaNome,
    required this.solicitante,
    required this.data,
    required this.horaInicio,
    required this.horaFim,
    required this.finalidade,
  });

  final String id;
  final String espaco;
  final String escolaNome;
  final String solicitante;
  final DateTime data;
  final int horaInicio; // ex.: 14 -> 14:00
  final int horaFim; // ex.: 16 -> 16:00
  final String finalidade;
}

/// Verifica se um novo agendamento conflita no mesmo espaço, escola, data e janela horária.
bool temConflitoAgendamento(List<AgendamentoEspaco> existentes, AgendamentoEspaco candidato) {
  for (final e in existentes) {
    final mesmoDia = e.data.year == candidato.data.year &&
        e.data.month == candidato.data.month &&
        e.data.day == candidato.data.day;
    if (mesmoDia && e.espaco == candidato.espaco && e.escolaNome == candidato.escolaNome) {
      final sobrepoe = candidato.horaInicio < e.horaFim && candidato.horaFim > e.horaInicio;
      if (sobrepoe) return true;
    }
  }
  return false;
}

/// Avaliação da qualidade dos serviços prestados às escolas e famílias.
@immutable
class AvaliacaoQualidadeServico {
  const AvaliacaoQualidadeServico({
    required this.id,
    required this.servico,
    required this.escolaNome,
    required this.nota,
    required this.avaliador,
    required this.comentario,
    required this.data,
  });

  final String id;
  final String servico;
  final String escolaNome;
  final double nota; // 1.0 a 5.0
  final String avaliador;
  final String comentario;
  final DateTime data;
}
