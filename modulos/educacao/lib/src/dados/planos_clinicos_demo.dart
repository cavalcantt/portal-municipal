import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';

import '../dominio/pei.dart';
import '../dominio/planos_clinicos.dart';
import 'providers.dart';

final planosClinicosProvider = NotifierProvider<
    PlanosClinicosNotifier,
    ({List<PlanoClinicoRecebido> planos, List<RegistroDiarioAee> registros})>(
  PlanosClinicosNotifier.new,
);

/// Gerencia os planos recebidos da clínica/UBS (PTI) com trava LGPD e os registros diários AEE.
class PlanosClinicosNotifier extends Notifier<
    ({List<PlanoClinicoRecebido> planos, List<RegistroDiarioAee> registros})> {
  @override
  ({List<PlanoClinicoRecebido> planos, List<RegistroDiarioAee> registros}) build() {
    final hoje = ref.watch(hojeProvider);
    final inclusao = ref.watch(redeProvider).inclusao;
    final a0 = inclusao.isNotEmpty ? inclusao[0].id : 'a1';
    final a1 = inclusao.length > 1 ? inclusao[1].id : a0;
    final a2 = inclusao.length > 2 ? inclusao[2].id : a0;

    return (
      planos: [
        PlanoClinicoRecebido(
          id: 'pti-aur-1',
          alunoId: a0,
          titulo: 'PTI · Comunicação Alternativa e Regulação',
          instituicao: 'Clínica Transcender · Quati Gestão',
          profissional: 'Dra. Bianca Rocha',
          especialidade: 'Fonoaudiologia',
          origem: OrigemPlanoClinico.integracaoDireta,
          emitidoEm: hoje.subtract(const Duration(days: 35)),
          validade: hoje.add(const Duration(days: 120)),
          statusAutorizacao: StatusAutorizacaoFamilia.autorizada,
          compartilharEvolucaoClinica: true,
          metas: const [
            MetaPti(
              id: 'mp-1',
              area: AreaPei.comunicacao,
              objetivo: 'Pedir ajuda com frases curtas ou cartões PECS/CAA na troca de tarefas',
              orientacaoSala: 'Manter a prancha acessível na carteira e aguardar 5s antes de intervir.',
              usadaNoPei: true,
            ),
            MetaPti(
              id: 'mp-2',
              area: AreaPei.sensorial,
              objetivo: 'Usar o cartão de pausa sensorial ao perceber sobrecarga auditiva',
              orientacaoSala: 'Combinar canto calmo na sala sem cobrança verbal imediata.',
            ),
          ],
        ),
        PlanoClinicoRecebido(
          id: 'pti-aur-2',
          alunoId: a1,
          titulo: 'PTI · Terapia Ocupacional e Autonomia',
          instituicao: 'UBS Centro Auriflama',
          profissional: 'Dra. Carla Souza',
          especialidade: 'Terapia Ocupacional',
          origem: OrigemPlanoClinico.ocrArquivo,
          arquivoOriginal: 'pti_ubs_auriflama_2026.pdf',
          emitidoEm: hoje.subtract(const Duration(days: 70)),
          validade: hoje.add(const Duration(days: 18)), // vence em < 30 dias
          statusAutorizacao: StatusAutorizacaoFamilia.autorizada,
          metas: const [
            MetaPti(
              id: 'mp-3',
              area: AreaPei.autonomia,
              objetivo: 'Organizar mochila e agenda visual com sequência de 3 passos',
              orientacaoSala: 'Usar lista ilustrada colada na tampa do caderno.',
            ),
          ],
        ),
        PlanoClinicoRecebido(
          id: 'pti-aur-3',
          alunoId: a2,
          titulo: 'PTI · Psicologia e Convívio em Grupo',
          instituicao: 'APAE Auriflama',
          profissional: 'Dr. Rafael Nogueira',
          especialidade: 'Psicologia',
          origem: OrigemPlanoClinico.integracaoDireta,
          emitidoEm: hoje.subtract(const Duration(days: 5)),
          validade: hoje.add(const Duration(days: 175)),
          statusAutorizacao: StatusAutorizacaoFamilia.pendente,
          metas: const [
            MetaPti(
              id: 'mp-4',
              area: AreaPei.cognitivo,
              objetivo: 'Participar de jogos em dupla por 10 minutos com mediação visual',
              orientacaoSala: 'Parear com colega referência durante atividades lúdicas.',
            ),
          ],
        ),
      ],
      registros: [
        RegistroDiarioAee(
          id: 'aee-1',
          alunoId: a0,
          data: hoje.subtract(const Duration(days: 1)),
          autor: 'Prof.ª Luciana Ferreira (AEE)',
          metaRelacionada: 'Prancha de comunicação alternativa (PECS) nos pedidos diários',
          nivelApoio: NivelApoioDiario.dicaVisual,
          regulacao: 'Tranquilo e participativo na roda de leitura',
          oQueFuncionou: 'Uso de ampulheta visual para antecipar troca de atividade.',
        ),
        RegistroDiarioAee(
          id: 'aee-2',
          alunoId: a0,
          data: hoje,
          autor: 'Camila Mendes (Apoio)',
          metaRelacionada: 'Pausas sensoriais guiadas antes de atividades em grupo',
          nivelApoio: NivelApoioDiario.sozinho,
          regulacao: 'Solicitou pausa antes do recreio sem crise',
          oQueFuncionou: 'Cartão verde de pausa na borda da mesa.',
        ),
      ],
    );
  }

  void receberPlano(PlanoClinicoRecebido plano) {
    state = (planos: [plano, ...state.planos], registros: state.registros);
  }

  void confirmarAutorizacaoFamilia(String planoId) {
    state = (
      planos: [
        for (final p in state.planos)
          if (p.id == planoId)
            p.copyWith(statusAutorizacao: StatusAutorizacaoFamilia.autorizada)
          else
            p,
      ],
      registros: state.registros,
    );
  }

  void marcarMetaUsadaNoPei(String planoId, String metaPtiId) {
    state = (
      planos: [
        for (final p in state.planos)
          if (p.id == planoId)
            p.copyWith(
              metas: [
                for (final m in p.metas)
                  if (m.id == metaPtiId) m.copyWith(usadaNoPei: true) else m,
              ],
            )
          else
            p,
      ],
      registros: state.registros,
    );
  }

  void alternarRetornoClinica(String planoId, bool ativo) {
    state = (
      planos: [
        for (final p in state.planos)
          if (p.id == planoId) p.copyWith(compartilharEvolucaoClinica: ativo) else p,
      ],
      registros: state.registros,
    );
  }

  void registrarDiaAee(RegistroDiarioAee registro) {
    state = (planos: state.planos, registros: [registro, ...state.registros]);
  }
}
