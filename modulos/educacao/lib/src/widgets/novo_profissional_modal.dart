import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';
import 'package:nucleo_ui/nucleo_ui.dart';

import '../dados/escopo.dart';
import '../dados/pessoas_demo.dart';
import '../dominio/pessoas.dart';

/// Valida os dígitos verificadores de um CPF brasileiro (com ou sem máscara).
bool validarCpf(String entrada) {
  final d = entrada.replaceAll(RegExp(r'\D'), '');
  if (d.length != 11 || RegExp(r'^(\d)\1{10}$').hasMatch(d)) return false;

  int digito(int ate) {
    var soma = 0;
    for (var i = 0; i < ate; i++) {
      soma += int.parse(d[i]) * ((ate + 1) - i);
    }
    final r = (soma * 10) % 11;
    return r == 10 ? 0 : r;
  }

  return digito(9) == int.parse(d[9]) && digito(10) == int.parse(d[10]);
}

/// Cadastro de profissional da rede em passos com OCR simulado, validação de CPF e alerta de acúmulo.
Future<void> mostrarNovoProfissionalModal(BuildContext context, WidgetRef ref) async {
  final nomeCtrl = TextEditingController();
  final cpfCtrl = TextEditingController();
  final discCtrl = TextEditingController(text: 'Pedagogia / Polivalente');
  final formCtrl = TextEditingController(text: 'Licenciatura Plena em Pedagogia · Especialização AEE');
  final cargaCtrl = TextEditingController(text: '40');
  final outraCargaCtrl = TextEditingController(text: '0');

  var cargo = Cargo.professor;
  var vinculo = VinculoFuncional.efetivo;
  final escolas = ref.read(escopoProvider).redeCompleta.escolas;
  var escolaNome = escolas.first.nome;
  var gerarLogin = true;

  void preencherRapido() {
    nomeCtrl.text = 'Prof.ª Juliana Aparecida Costa';
    cpfCtrl.text = '529.982.247-25'; // CPF matematicamente válido
    discCtrl.text = 'Educação Especial / AEE';
    formCtrl.text = 'Pedagogia + Pós-graduação em TEA e AEE';
    cargaCtrl.text = '40';
    outraCargaCtrl.text = '0';
    cargo = Cargo.professorAee;
  }

  await mostrarCadastroEmPassos(
    context,
    titulo: 'Novo profissional da Educação',
    subtitulo: 'OCR de documentos, validação de CPF, lotação e acesso ao portal',
    preenchimentoRapido: preencherRapido,
    passos: [
      PassoCadastro(
        titulo: 'Dados e OCR',
        construir: (ctx) => StatefulBuilder(
          builder: (ctx, setS) {
            final cpfValido = cpfCtrl.text.trim().isEmpty || validarCpf(cpfCtrl.text);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                OutlinedButton.icon(
                  onPressed: () => setS(preencherRapido),
                  icon: const Icon(Icons.document_scanner_outlined, size: 18),
                  label: const Text('Ler RG / CPF por OCR (simulação)'),
                ),
                const SizedBox(height: Espaco.m),
                TextField(controller: nomeCtrl, decoration: const InputDecoration(labelText: 'Nome completo')),
                const SizedBox(height: Espaco.m),
                TextField(
                  controller: cpfCtrl,
                  onChanged: (_) => setS(() {}),
                  decoration: InputDecoration(
                    labelText: 'CPF',
                    hintText: '000.000.000-00',
                    errorText: cpfValido ? null : 'CPF inválido — confira os dígitos verificadores',
                  ),
                ),
                const SizedBox(height: Espaco.m),
                DropdownButtonFormField<Cargo>(
                  initialValue: cargo,
                  decoration: const InputDecoration(labelText: 'Cargo / Perfil no sistema'),
                  items: const [
                    DropdownMenuItem(value: Cargo.professor, child: Text('Professor(a) da turma')),
                    DropdownMenuItem(value: Cargo.professorAee, child: Text('Professor(a) de AEE')),
                    DropdownMenuItem(value: Cargo.profissionalApoio, child: Text('Profissional de apoio')),
                    DropdownMenuItem(value: Cargo.diretor, child: Text('Diretor(a) de escola')),
                    DropdownMenuItem(value: Cargo.coordenador, child: Text('Coordenador(a) pedagógico(a)')),
                    DropdownMenuItem(value: Cargo.secretarioEscolar, child: Text('Secretário(a) escolar')),
                    DropdownMenuItem(value: Cargo.nutricionista, child: Text('Nutricionista')),
                  ],
                  onChanged: (v) => setS(() => cargo = v ?? cargo),
                ),
              ],
            );
          },
        ),
      ),
      PassoCadastro(
        titulo: 'Vínculo e Formação',
        construir: (ctx) => StatefulBuilder(
          builder: (ctx, setS) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<VinculoFuncional>(
                initialValue: vinculo,
                decoration: const InputDecoration(labelText: 'Vínculo funcional'),
                items: [for (final v in VinculoFuncional.values) DropdownMenuItem(value: v, child: Text(v.rotulo))],
                onChanged: (v) => setS(() => vinculo = v ?? vinculo),
              ),
              const SizedBox(height: Espaco.m),
              TextField(controller: discCtrl, decoration: const InputDecoration(labelText: 'Habilitação / Disciplina')),
              const SizedBox(height: Espaco.m),
              TextField(controller: formCtrl, decoration: const InputDecoration(labelText: 'Formação acadêmica (com anexo)')),
            ],
          ),
        ),
      ),
      PassoCadastro(
        titulo: 'Lotação e Acesso',
        construir: (ctx) => StatefulBuilder(
          builder: (ctx, setS) {
            final c1 = int.tryParse(cargaCtrl.text.trim()) ?? 40;
            final c2 = int.tryParse(outraCargaCtrl.text.trim()) ?? 0;
            final excesso = (c1 + c2) > 60;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: escolaNome,
                  decoration: const InputDecoration(labelText: 'Unidade de lotação'),
                  items: [for (final e in escolas) DropdownMenuItem(value: e.nome, child: Text(e.nome))],
                  onChanged: (v) => setS(() => escolaNome = v ?? escolaNome),
                ),
                const SizedBox(height: Espaco.m),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: cargaCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setS(() {}),
                        decoration: const InputDecoration(labelText: 'Carga na rede (h)'),
                      ),
                    ),
                    const SizedBox(width: Espaco.m),
                    Expanded(
                      child: TextField(
                        controller: outraCargaCtrl,
                        keyboardType: TextInputType.number,
                        onChanged: (_) => setS(() {}),
                        decoration: const InputDecoration(labelText: 'Outro vínculo (h)'),
                      ),
                    ),
                  ],
                ),
                if (excesso) ...[
                  const SizedBox(height: Espaco.m),
                  Aviso(
                    titulo: 'Alerta de acúmulo de cargo (${c1 + c2}h/sem)',
                    texto: 'Soma ultrapassa o teto de 60h semanais. Exige parecer de compatibilidade horária.',
                    cor: Cores.perigo,
                  ),
                ],
                const SizedBox(height: Espaco.m),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: gerarLogin,
                  onChanged: (v) => setS(() => gerarLogin = v),
                  title: Text('Gerar acesso imediato (${cargo.rotulo})'),
                ),
              ],
            );
          },
        ),
      ),
    ],
    aoConcluir: () async {
      final carga = int.tryParse(cargaCtrl.text.trim()) ?? 40;
      final outro = int.tryParse(outraCargaCtrl.text.trim()) ?? 0;
      final excesso = (carga + outro) > 60;
      final escola = escolas.firstWhere((e) => e.nome == escolaNome, orElse: () => escolas.first);

      ref.read(professoresProvider.notifier).adicionar(
            ProfessorServidor(
              id: 'prof-${DateTime.now().microsecondsSinceEpoch}',
              codigo: 'MAT-${1300 + ref.read(professoresProvider).length}',
              nome: nomeCtrl.text.trim().isEmpty ? 'Prof.ª Juliana Aparecida Costa' : nomeCtrl.text.trim(),
              cargo: cargo.rotulo,
              disciplina: discCtrl.text.trim(),
              vinculo: vinculo,
              docente: cargo == Cargo.professor || cargo == Cargo.professorAee,
              escolaId: escola.id,
              escolaNome: escola.nome,
              cargaContratada: carga,
              cargaAlocada: carga ~/ 2,
              acumuloCargo: outro > 0 ? 'Outro vínculo ($outro h)' : null,
              statusAcumulo: excesso ? 'Análise pendente' : (outro > 0 ? 'Regular' : 'Não possui'),
              pontuacao: 82.5,
              tempoServicoAnos: 6,
              titulos: 2,
              turmasAtribuidas: const ['Em atribuição'],
            ),
          );
    },
  );
  nomeCtrl.dispose();
  cpfCtrl.dispose();
  discCtrl.dispose();
  formCtrl.dispose();
  cargaCtrl.dispose();
  outraCargaCtrl.dispose();
}
