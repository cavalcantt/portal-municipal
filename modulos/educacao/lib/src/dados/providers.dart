import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';

import '../dominio/evasao.dart';
import '../dominio/modelos.dart';
import '../dominio/rede.dart';
import 'demo.dart';

/// A rede da cidade. Hoje vem da demonstração; com o banco, este provider
/// passa a ler do Supabase do município e nenhuma tela muda.
final redeProvider = NotifierProvider<RedeNotifier, RedeEducacao>(RedeNotifier.new);

class RedeNotifier extends Notifier<RedeEducacao> {
  @override
  RedeEducacao build() => redeDemonstracao(ref.watch(hojeProvider));

  /// Adiciona um novo aluno matriculado na rede.
  void adicionarAluno(Aluno aluno) {
    state = RedeEducacao(
      escolas: state.escolas,
      turmas: state.turmas,
      alunos: [...state.alunos, aluno],
      hoje: state.hoje,
    );
  }
}

/// Fila de pedidos de vaga (creche e pré-escola).
final filaVagasProvider = NotifierProvider<FilaVagasNotifier, List<PedidoVaga>>(FilaVagasNotifier.new);

class FilaVagasNotifier extends Notifier<List<PedidoVaga>> {
  @override
  List<PedidoVaga> build() => filaDemonstracao(ref.watch(hojeProvider));

  /// Roda a matrícula automática e devolve quantos pedidos ganharam vaga.
  int encaixar() {
    final antes = state.where((p) => p.situacao == SituacaoPedido.encaixado).length;
    state = encaixarAutomaticamente(ref.read(redeProvider), state);
    return state.where((p) => p.situacao == SituacaoPedido.encaixado).length - antes;
  }

  /// Novo pedido de vaga (feito na Secretaria ou vindo do app da família).
  void adicionar(PedidoVaga p) => state = [...state, p];

  /// Confirma a matrícula de um pedido que já tem vaga.
  void matricular(String id) => state = [
    for (final p in state) p.id == id ? p.copyWith(situacao: SituacaoPedido.matriculado) : p,
  ];
}

/// Acompanhamento de risco de evasão e busca ativa dos alunos da rede.
final riscoEvasaoProvider = NotifierProvider<RiscoEvasaoNotifier, List<RiscoAluno>>(RiscoEvasaoNotifier.new);

class RiscoEvasaoNotifier extends Notifier<List<RiscoAluno>> {
  @override
  List<RiscoAluno> build() {
    final rede = ref.watch(redeProvider);
    final lista = [
      for (final a in rede.alunos) calcularRiscoAluno(a, rede),
    ]..sort((a, b) => b.pontuacao.compareTo(a.pontuacao));
    return lista;
  }

  /// Registra notificação automática enviada à família.
  void notificarFamilia(String alunoId) {
    final agora = DateTime.now();
    state = [
      for (final r in state)
        if (r.aluno.id == alunoId)
          r.copyWith(
            notificadoEm: agora,
            statusBuscaAtiva: r.statusBuscaAtiva == StatusBuscaAtiva.pendente
                ? StatusBuscaAtiva.contatoFamilia
                : r.statusBuscaAtiva,
            historico: [
              ...r.historico,
              RegistroBuscaAtiva(
                id: 'notif-${DateTime.now().millisecondsSinceEpoch}',
                data: agora,
                status: StatusBuscaAtiva.contatoFamilia,
                detalhe: 'Aviso automático enviado ao responsável sobre faltas e frequência.',
                responsavel: 'Sistema EducaIn',
              ),
            ],
          )
        else
          r,
    ];
  }

  /// Atualiza o status da busca ativa e insere novo registro de histórico.
  void registrarAcaoBuscaAtiva({
    required String alunoId,
    required StatusBuscaAtiva novoStatus,
    required String detalhe,
    required String responsavel,
  }) {
    final agora = DateTime.now();
    state = [
      for (final r in state)
        if (r.aluno.id == alunoId)
          r.copyWith(
            statusBuscaAtiva: novoStatus,
            historico: [
              ...r.historico,
              RegistroBuscaAtiva(
                id: 'acao-${DateTime.now().millisecondsSinceEpoch}',
                data: agora,
                status: novoStatus,
                detalhe: detalhe,
                responsavel: responsavel,
              ),
            ],
          )
        else
          r,
    ];
  }
}
