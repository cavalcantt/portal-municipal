import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:nucleo/nucleo.dart';

import '../dominio/unidades.dart';

final almoxarifadoProvider = NotifierProvider<AlmoxarifadoNotifier,
    ({List<ItemAlmoxarifado> itens, List<PedidoAlmoxarifado> pedidos, List<BemPatrimonial> patrimonio})>(
  AlmoxarifadoNotifier.new,
);

class AlmoxarifadoNotifier extends Notifier<
    ({List<ItemAlmoxarifado> itens, List<PedidoAlmoxarifado> pedidos, List<BemPatrimonial> patrimonio})> {
  @override
  ({List<ItemAlmoxarifado> itens, List<PedidoAlmoxarifado> pedidos, List<BemPatrimonial> patrimonio}) build() {
    final hoje = ref.watch(hojeProvider);
    return (
      itens: const [
        ItemAlmoxarifado(id: 'a1', codigo: 'ALM-010', nome: 'Resma Papel Sulfite A4 75g (500 fls)', categoria: 'Expediente', local: 'Almoxarifado Central', saldo: 185, minimo: 60, maximo: 300, custoUnitario: 24.9),
        ItemAlmoxarifado(id: 'a2', codigo: 'ALM-022', nome: 'Toner Impressora Laser Corporativa', categoria: 'Suprimentos TI', local: 'Almoxarifado Central', saldo: 4, minimo: 10, maximo: 30, custoUnitario: 118.0),
        ItemAlmoxarifado(id: 'a3', codigo: 'ALM-035', nome: 'Kit Higienização Escolar (Álcool 70% + Detergente)', categoria: 'Limpeza', local: 'Creche São Francisco', saldo: 42, minimo: 20, maximo: 80, custoUnitario: 38.5),
        ItemAlmoxarifado(id: 'a4', codigo: 'ALM-047', nome: 'Caixa Giz Antialérgico + Pincel Quadro Branco', categoria: 'Didático', local: 'EMEIF Marli Benetoli', saldo: 11, minimo: 15, maximo: 50, custoUnitario: 29.0),
      ],
      pedidos: [
        PedidoAlmoxarifado(id: 'p1', protocolo: 'REQ-2026-041', escolaNome: 'EMEF Clara Carvalho', solicitante: 'Márcia Regina Lopes', itensResumo: '20 resmas A4 + 4 toners', etapaAtual: 2, data: hoje.subtract(const Duration(days: 1))),
        PedidoAlmoxarifado(id: 'p2', protocolo: 'REQ-2026-042', escolaNome: 'EMEIF Marli Benetoli', solicitante: 'Coord. Fernanda Alves', itensResumo: '15 kits limpeza + 10 cx pincel', etapaAtual: 1, data: hoje),
        PedidoAlmoxarifado(id: 'p3', protocolo: 'REQ-2026-038', escolaNome: 'Creche São Francisco', solicitante: 'Dir. Patrícia Rocha', itensResumo: '10 kits higienização infantil', etapaAtual: 3, data: hoje.subtract(const Duration(days: 4))),
      ],
      patrimonio: const [
        BemPatrimonial(id: 'pat1', tombo: 'PAT-001482', descricao: 'Lousa Digital Interativa 75" 4K', escolaNome: 'EMEF Clara Carvalho', sala: 'Sala 04 · 5º ano', responsavel: 'Márcia Regina Lopes', estado: 'Ótimo (Em uso)', possuiNfc: true),
        BemPatrimonial(id: 'pat2', tombo: 'PAT-001509', descricao: 'Chromebook Educacional Lote 30 unid.', escolaNome: 'EMEIF Marli Benetoli', sala: 'Lab. Informática', responsavel: 'Prof. Marcos Cardoso', estado: 'Bom (Em uso)', possuiNfc: true),
        BemPatrimonial(id: 'pat3', tombo: 'PAT-001124', descricao: 'Ar-condicionado Split 24.000 BTUs Inverter', escolaNome: 'Creche São Francisco', sala: 'Berçário II', responsavel: 'Patrícia Rocha', estado: 'Manutenção preventiva', possuiNfc: false),
      ],
    );
  }

  void entradaNfe(String itemId, int quantidade) {
    state = (
      itens: [
        for (final i in state.itens) i.id == itemId ? i.copyWith(saldo: i.saldo + quantidade) : i,
      ],
      pedidos: state.pedidos,
      patrimonio: state.patrimonio,
    );
  }

  void avancarPedido(String pedidoId) {
    state = (
      itens: state.itens,
      pedidos: [
        for (final p in state.pedidos) p.id == pedidoId ? p.copyWith(etapaAtual: p.etapaAtual + 1) : p,
      ],
      patrimonio: state.patrimonio,
    );
  }

  void adicionarItens(List<ItemAlmoxarifado> novos) {
    if (novos.isEmpty) return;
    state = (
      itens: [...novos, ...state.itens],
      pedidos: state.pedidos,
      patrimonio: state.patrimonio,
    );
  }
}

final manutencaoProvider = NotifierProvider<ManutencaoNotifier, ({List<ChamadoUnidade> chamados, List<AgendamentoEspaco> agendamentos})>(ManutencaoNotifier.new);

class ManutencaoNotifier extends Notifier<({List<ChamadoUnidade> chamados, List<AgendamentoEspaco> agendamentos})> {
  @override
  ({List<ChamadoUnidade> chamados, List<AgendamentoEspaco> agendamentos}) build() {
    final hoje = ref.watch(hojeProvider);
    return (
      chamados: [
        ChamadoUnidade(id: 'ch1', protocolo: 'OS-2026-104', titulo: 'Infiltração na cobertura do refeitório', categoria: CategoriaChamado.predial, escolaNome: 'EMEIF Marli Benetoli', urgente: true, status: 'Aberto', coordenada: const LatLng(-20.6894, -50.5608), abertoEm: hoje.subtract(const Duration(days: 1)), descricao: 'Necessita revisão de calha e vedação antes das chuvas.'),
        ChamadoUnidade(id: 'ch2', protocolo: 'OS-2026-107', titulo: 'Ponto de Wi-Fi sem sinal na secretaria', categoria: CategoriaChamado.ti, escolaNome: 'EMEF Clara Carvalho', urgente: false, status: 'Em atendimento', coordenada: const LatLng(-20.6854, -50.5546), abertoEm: hoje, descricao: 'Troca de switch PoE do bloco administrativo.'),
        ChamadoUnidade(id: 'ch3', protocolo: 'OS-2026-099', titulo: 'Ramal telefônico 204 com ruído na portaria', categoria: CategoriaChamado.telefonia, escolaNome: 'Creche São Francisco', urgente: false, status: 'Concluído', coordenada: const LatLng(-20.6876, -50.5624), abertoEm: hoje.subtract(const Duration(days: 3)), descricao: 'Cabeamento interno substituído.'),
      ],
      agendamentos: [
        AgendamentoEspaco(id: 'ag1', espaco: 'Quadra Poliesportiva Coberta', escolaNome: 'EMEIF Marli Benetoli', solicitante: 'Prof. Gabriel (Ed. Física)', data: hoje, horaInicio: 9, horaFim: 11, finalidade: 'Jogos Interclasses Anos Finais'),
        AgendamentoEspaco(id: 'ag2', espaco: 'Auditório Paulo Freire', escolaNome: 'EMEF Clara Carvalho', solicitante: 'Coord. Rafael Neves', data: hoje, horaInicio: 14, horaFim: 16, finalidade: 'HTPC Formativo da Rede'),
        AgendamentoEspaco(id: 'ag3', espaco: 'Laboratório de Informática', escolaNome: 'EMEIF Marli Benetoli', solicitante: 'Profª Fernanda Duarte', data: hoje.add(const Duration(days: 1)), horaInicio: 8, horaFim: 10, finalidade: 'Simulado Digital SAEB'),
      ],
    );
  }

  void abrirChamado(ChamadoUnidade ch) {
    state = (chamados: [ch, ...state.chamados], agendamentos: state.agendamentos);
  }

  void concluirChamado(String id) {
    state = (
      chamados: [
        for (final c in state.chamados) c.id == id ? c.copyWith(status: 'Concluído') : c,
      ],
      agendamentos: state.agendamentos,
    );
  }

  bool adicionarAgendamento(AgendamentoEspaco novo) {
    if (temConflitoAgendamento(state.agendamentos, novo)) return false;
    state = (chamados: state.chamados, agendamentos: [novo, ...state.agendamentos]);
    return true;
  }
}

final qualidadeServicosProvider = NotifierProvider<QualidadeServicosNotifier, List<AvaliacaoQualidadeServico>>(QualidadeServicosNotifier.new);

class QualidadeServicosNotifier extends Notifier<List<AvaliacaoQualidadeServico>> {
  @override
  List<AvaliacaoQualidadeServico> build() {
    final hoje = ref.watch(hojeProvider);
    return [
      AvaliacaoQualidadeServico(id: 'q1', servico: 'Merenda Escolar', escolaNome: 'Creche São Francisco', nota: 4.9, avaliador: 'Conselho de Pais', comentario: 'Cardápio variado e frutas frescas da agricultura local.', data: hoje.subtract(const Duration(days: 1))),
      AvaliacaoQualidadeServico(id: 'q2', servico: 'Transporte Escolar', escolaNome: 'EMEIF Marli Benetoli (Rural)', nota: 4.7, avaliador: 'Responsável Maria Clara', comentario: 'Motorista pontual e conferência rápida por QR Code.', data: hoje.subtract(const Duration(days: 2))),
      AvaliacaoQualidadeServico(id: 'q3', servico: 'Suporte de TI', escolaNome: 'EMEF Clara Carvalho', nota: 4.5, avaliador: 'Direção Escolar', comentario: 'Atendimento ágil na reposição dos equipamentos.', data: hoje.subtract(const Duration(days: 4))),
      AvaliacaoQualidadeServico(id: 'q4', servico: 'Manutenção Predial', escolaNome: 'EMEIF Marli Benetoli', nota: 3.9, avaliador: 'APM da Unidade', comentario: 'Aguardando reparo da calha no refeitório.', data: hoje),
    ];
  }

  void adicionar(AvaliacaoQualidadeServico av) => state = [av, ...state];
}
