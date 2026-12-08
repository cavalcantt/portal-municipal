import 'package:educacao/educacao.dart';
import 'package:educacao/src/dados/escopo.dart';
import 'package:educacao/src/dados/plano_aula_demo.dart';
import 'package:educacao/src/dados/planos_clinicos_demo.dart';
import 'package:educacao/src/dominio/plano_aula.dart';
import 'package:educacao/src/dominio/planos_clinicos.dart';
import 'package:educacao/src/widgets/novo_profissional_modal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nucleo/nucleo.dart';

class _UsuarioFakeNotifier extends UsuarioNotifier {
  _UsuarioFakeNotifier(this.inicial);
  final Usuario inicial;

  @override
  Usuario? build() => inicial;
}

void main() {
  group('041 · Perfis e escopo na Educação', () {
    test('professor regular enxerga apenas a sua turma e NÃO vê dados clínicos', () {
      const prof = Usuario(
        nome: 'Prof.ª Adriana Silva',
        cargo: Cargo.professor,
        unidade: 'EMEF Prof.ª Clara Carvalho Ferreira',
        turmaId: 'e1-0',
        modulos: {ModuloId.educacao},
      );
      final container = ProviderContainer(
        overrides: [
          hojeProvider.overrideWithValue(DateTime(2026, 11, 26, 9)),
          usuarioProvider.overrideWith(() => _UsuarioFakeNotifier(prof)),
        ],
      );
      addTearDown(container.dispose);

      final escopo = container.read(escopoProvider);
      expect(escopo.podeVerDadosClinicos, isFalse);
      expect(escopo.podeRodarMatricula, isFalse);
      expect(escopo.podeAprovarPei, isFalse);
      expect(escopo.redeVisivel.turmas.map((t) => t.id), ['e1-0']);
      expect(escopo.redeVisivel.alunos.every((a) => a.turmaId == 'e1-0'), isTrue);
    });

    test('professor AEE e apoio enxergam inclusão/PTI, mas não rodam matrícula', () {
      const usuarioAee = Usuario(
        nome: 'Prof.ª Luciana Ferreira',
        cargo: Cargo.professorAee,
        unidade: 'EMEF Prof.ª Clara Carvalho Ferreira',
        modulos: {ModuloId.educacao},
      );
      final telaInclusao = moduloEducacao.grupos
          .expand((g) => g.telas)
          .firstWhere((t) => t.caminho == '/educacao/inclusao');
      final telaVagas = moduloEducacao.grupos
          .expand((g) => g.telas)
          .firstWhere((t) => t.caminho == '/educacao/vagas');

      expect(usuarioAee.podeVer(telaInclusao), isTrue);
      expect(usuarioAee.podeVer(telaVagas), isFalse);
      expect(usuarioAee.podeVerInclusaoClinica, isTrue);
      expect(usuarioAee.podeRodarMatricula, isFalse);
    });
  });

  group('046 · PTI da clínica integrado ao PEI com trava LGPD', () {
    test('controla autorização LGPD da família, marca meta no PEI e registra diário AEE', () {
      final container = ProviderContainer(
        overrides: [hojeProvider.overrideWithValue(DateTime(2026, 11, 26, 9))],
      );
      addTearDown(container.dispose);

      final estadoInicial = container.read(planosClinicosProvider);
      final pendente = estadoInicial.planos.firstWhere(
        (p) => p.statusAutorizacao == StatusAutorizacaoFamilia.pendente,
      );
      expect(pendente.autorizado, isFalse);

      container.read(planosClinicosProvider.notifier).confirmarAutorizacaoFamilia(pendente.id);
      final autorizado = container
          .read(planosClinicosProvider)
          .planos
          .firstWhere((p) => p.id == pendente.id);
      expect(autorizado.autorizado, isTrue);

      final metaId = autorizado.metas.first.id;
      container.read(planosClinicosProvider.notifier).marcarMetaUsadaNoPei(pendente.id, metaId);
      final comMetaUsada = container
          .read(planosClinicosProvider)
          .planos
          .firstWhere((p) => p.id == pendente.id);
      expect(comMetaUsada.metas.first.usadaNoPei, isTrue);

      final qtdAntes = container.read(planosClinicosProvider).registros.length;
      container.read(planosClinicosProvider.notifier).registrarDiaAee(
            RegistroDiarioAee(
              id: 'aee-test',
              alunoId: pendente.alunoId,
              data: DateTime(2026, 11, 26),
              autor: 'Prof.ª Luciana Ferreira',
              metaRelacionada: 'Comunicação alternativa PECS',
              nivelApoio: NivelApoioDiario.dicaVisual,
              regulacao: 'Regulado',
              oQueFuncionou: 'Cartões de rotina visual.',
            ),
          );
      expect(container.read(planosClinicosProvider).registros.length, qtdAntes + 1);
    });
  });

  group('042 & 043 · Planos de aula e validador de CPF', () {
    test('aprova plano de aula pendente e valida dígitos verificadores do CPF', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final enviado = container
          .read(planosAulaProvider)
          .firstWhere((p) => p.status == StatusPlanoAula.aguardandoAprovacao);
      container.read(planosAulaProvider.notifier).aprovar(enviado.id);
      final atualizado = container.read(planosAulaProvider).firstWhere((p) => p.id == enviado.id);
      expect(atualizado.status, StatusPlanoAula.aprovado);

      expect(validarCpf('52998224725'), isTrue);
      expect(validarCpf('11111111111'), isFalse);
      expect(validarCpf('52998224720'), isFalse);
    });
  });
}
