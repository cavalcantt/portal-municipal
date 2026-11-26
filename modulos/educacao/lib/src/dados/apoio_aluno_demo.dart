import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nucleo/nucleo.dart';

import '../dominio/apoio_aluno.dart';

final alimentacaoProvider = NotifierProvider<AlimentacaoNotifier,
    ({List<CardapioMerenda> cardapios, List<ItemEstoqueMerenda> estoque, List<RestricaoAlimentarAluno> restricoes})>(
  AlimentacaoNotifier.new,
);

class AlimentacaoNotifier extends Notifier<
    ({List<CardapioMerenda> cardapios, List<ItemEstoqueMerenda> estoque, List<RestricaoAlimentarAluno> restricoes})> {
  @override
  ({List<CardapioMerenda> cardapios, List<ItemEstoqueMerenda> estoque, List<RestricaoAlimentarAluno> restricoes}) build() {
    return const (
      cardapios: [
        CardapioMerenda(id: 'c1', diaSemana: 'Segunda-feira', faixaEtaria: 'Creche (0–3 anos)', pratoPrincipal: 'Papinha cremosa de frango orgânico com legumes', acompanhamento: 'Purê de mandioca e maçã raspada', kcal: 410, agriculturaFamiliar: true, alergenos: [], nutricionistaCrn: 'Dra. Lívia Mendes · CRN-3 28.410'),
        CardapioMerenda(id: 'c2', diaSemana: 'Terça-feira', faixaEtaria: 'Pré-escola (4–5 anos)', pratoPrincipal: 'Arroz, feijão carioca e carne moída refogada', acompanhamento: 'Salada de tomate cereja + laranja', kcal: 520, agriculturaFamiliar: true, alergenos: [], nutricionistaCrn: 'Dra. Lívia Mendes · CRN-3 28.410'),
        CardapioMerenda(id: 'c3', diaSemana: 'Quarta-feira', faixaEtaria: 'Ensino Fundamental', pratoPrincipal: 'Macarrão ao sugo caseiro com peito bovino', acompanhamento: 'Brócolis no vapor e melancia', kcal: 615, agriculturaFamiliar: false, alergenos: ['Glúten'], nutricionistaCrn: 'Dra. Lívia Mendes · CRN-3 28.410'),
        CardapioMerenda(id: 'c4', diaSemana: 'Quinta-feira', faixaEtaria: 'Todas as faixas', pratoPrincipal: 'Risoto nutritivo de abóbora e ervas', acompanhamento: 'Salada verde da agricultura local e banana', kcal: 540, agriculturaFamiliar: true, alergenos: ['Lactose opcional'], nutricionistaCrn: 'Dra. Lívia Mendes · CRN-3 28.410'),
      ],
      estoque: [
        ItemEstoqueMerenda(id: 'em1', codigo: 'MER-012', nome: 'Arroz Agulhinha Tipo 1', escolaNome: 'EMEB Dr. Antônio Pinto', unidade: 'kg', saldo: 140, minimo: 60, maximo: 200, validadeDias: 120, lote: 'L26-09A'),
        ItemEstoqueMerenda(id: 'em2', codigo: 'MER-018', nome: 'Leite Integral UHT (Zero Lactose incluso)', escolaNome: 'Creche Dona Emília', unidade: 'L', saldo: 28, minimo: 45, maximo: 120, validadeDias: 14, lote: 'L26-10C'),
        ItemEstoqueMerenda(id: 'em3', codigo: 'MER-024', nome: 'Feijão Carioca Safra Nova', escolaNome: 'EMEB Adelmo Almeida', unidade: 'kg', saldo: 95, minimo: 40, maximo: 150, validadeDias: 90, lote: 'L26-08B'),
        ItemEstoqueMerenda(id: 'em4', codigo: 'MER-031', nome: 'Filé de Frango Congelado IQF', escolaNome: 'EMEB Dr. Antônio Pinto', unidade: 'kg', saldo: 22, minimo: 35, maximo: 90, validadeDias: 18, lote: 'L26-11F'),
      ],
      restricoes: [
        RestricaoAlimentarAluno(alunoNome: 'Alice Almeida Barbosa', escolaNome: 'EMEB Dr. Antônio Pinto', turma: '5º ano A', alergia: 'Proteína do leite (APLV) e Lactose', gravidade: 'Alta · Substituição obrigatória', cardapioAlternativo: 'Leite vegetal de aveia e preparo sem manteiga/queijo'),
        RestricaoAlimentarAluno(alunoNome: 'Enzo Gabriel Santos', escolaNome: 'Creche Dona Emília', turma: 'Maternal II', alergia: 'Doença Celíaca (Glúten)', gravidade: 'Alta · Utensílios separados', cardapioAlternativo: 'Massa de arroz e bolinho sem farinha de trigo'),
        RestricaoAlimentarAluno(alunoNome: 'Manuela Silva Costa', escolaNome: 'EMEB Adelmo Almeida', turma: '3º ano B', alergia: 'Corante artificial e amendoim', gravidade: 'Moderada', cardapioAlternativo: 'Frutas in natura e suco integral sem aditivos'),
      ],
    );
  }

  void reporEstoque(String id) {
    state = (
      cardapios: state.cardapios,
      estoque: [
        for (final it in state.estoque) it.id == id ? it.copyWith(saldo: it.maximo) : it,
      ],
      restricoes: state.restricoes,
    );
  }
}

final uniformesProvider = NotifierProvider<UniformesNotifier, ({List<ItemKitUniforme> kits, List<EntregaKitAluno> entregas})>(UniformesNotifier.new);

class UniformesNotifier extends Notifier<({List<ItemKitUniforme> kits, List<EntregaKitAluno> entregas})> {
  @override
  ({List<ItemKitUniforme> kits, List<EntregaKitAluno> entregas}) build() {
    final hoje = ref.watch(hojeProvider);
    return (
      kits: const [
        ItemKitUniforme(id: 'u1', codigo: 'UNI-INF', materialEscolar: false, nome: 'Kit Uniforme Verão (2 camisetas + 2 bermudas/shorts)', etapa: 'Educação Infantil', estoqueDisponivel: 180, entregues: 412, metaAlunos: 450),
        ItemKitUniforme(id: 'u2', codigo: 'UNI-FUN', materialEscolar: false, nome: 'Conjunto Agasalho Inverno + Tênis Escolar', etapa: 'Ensino Fundamental', estoqueDisponivel: 210, entregues: 685, metaAlunos: 800),
        ItemKitUniforme(id: 'm1', codigo: 'MAT-INI', materialEscolar: true, nome: 'Kit Material Anos Iniciais (Cadernos, estojo e giz)', etapa: '1º ao 5º ano', estoqueDisponivel: 145, entregues: 510, metaAlunos: 560),
        ItemKitUniforme(id: 'm2', codigo: 'MAT-FIN', materialEscolar: true, nome: 'Kit Material Anos Finais + Mochila Ergonômica', etapa: '6º ao 9º ano', estoqueDisponivel: 98, entregues: 318, metaAlunos: 380),
      ],
      entregas: [
        EntregaKitAluno(id: 'e1', protocolo: 'ENT-2026-401', alunoNome: 'Alice Almeida Barbosa', escolaNome: 'EMEB Dr. Antônio Pinto', materialEscolar: false, itens: 'Kit Verão + Agasalho + Tênis nº 33', tamanho: '10 anos', entregue: true, dataEntrega: hoje.subtract(const Duration(days: 5))),
        const EntregaKitAluno(id: 'e2', protocolo: 'ENT-2026-402', alunoNome: 'Lucas Mateus Pereira', escolaNome: 'EMEB Adelmo Almeida', materialEscolar: false, itens: 'Kit Verão + Tênis nº 36', tamanho: '12 anos', entregue: false),
        const EntregaKitAluno(id: 'e3', protocolo: 'ENT-2026-403', alunoNome: 'Sofia Andrade Lima', escolaNome: 'Creche Dona Emília', materialEscolar: true, itens: 'Kit Material Educação Infantil + Mochila', tamanho: 'Infantil', entregue: false),
        EntregaKitAluno(id: 'e4', protocolo: 'ENT-2026-404', alunoNome: 'Helena Ribeiro Souza', escolaNome: 'EMEI Profª Maria Cecília', materialEscolar: true, itens: 'Kit Material Pré-escola', tamanho: 'Infantil', entregue: true, dataEntrega: hoje.subtract(const Duration(days: 2))),
      ],
    );
  }

  void confirmarEntregaQr(String id, DateTime hoje) {
    state = (
      kits: state.kits,
      entregas: [
        for (final e in state.entregas)
          if (e.id == id) e.copyWith(entregue: true, dataEntrega: hoje) else e,
      ],
    );
  }
}

final bibliotecaProvider = NotifierProvider<BibliotecaNotifier, ({List<LivroAcervo> acervo, List<EmprestimoBiblioteca> emprestimos})>(BibliotecaNotifier.new);

class BibliotecaNotifier extends Notifier<({List<LivroAcervo> acervo, List<EmprestimoBiblioteca> emprestimos})> {
  @override
  ({List<LivroAcervo> acervo, List<EmprestimoBiblioteca> emprestimos}) build() {
    final hoje = ref.watch(hojeProvider);
    return (
      acervo: const [
        LivroAcervo(id: 'l1', codigo: 'ISBN-85359', titulo: 'O Pequeno Príncipe (Edição Ilustrada)', autor: 'Antoine de Saint-Exupéry', categoria: 'Literatura Juvenil', escolaNome: 'EMEB Dr. Antônio Pinto', disponiveis: 6, totalExemplares: 10, emprestimosMes: 24),
        LivroAcervo(id: 'l2', codigo: 'ISBN-85160', titulo: 'O Menino Maluquinho', autor: 'Ziraldo', categoria: 'Infantojuvenil', escolaNome: 'EMEB Adelmo Almeida', disponiveis: 8, totalExemplares: 12, emprestimosMes: 31),
        LivroAcervo(id: 'l3', codigo: 'ISBN-85740', titulo: 'Chapeuzinho Amarelo', autor: 'Chico Buarque', categoria: 'Educação Infantil', escolaNome: 'EMEI Profª Maria Cecília', disponiveis: 5, totalExemplares: 7, emprestimosMes: 19),
        LivroAcervo(id: 'l4', codigo: 'ISBN-85354', titulo: 'A Bolsa Amarela', autor: 'Lygia Bojunga', categoria: 'Literatura Brasileira', escolaNome: 'EMEB Dr. Antônio Pinto', disponiveis: 3, totalExemplares: 6, emprestimosMes: 14),
      ],
      emprestimos: [
        EmprestimoBiblioteca(id: 'b1', protocolo: 'BIB-2026-112', livroTitulo: 'O Menino Maluquinho', alunoNome: 'Arthur Henrique Souza', escolaNome: 'EMEB Adelmo Almeida', dataEmprestimo: hoje.subtract(const Duration(days: 12)), dataPrevista: hoje.subtract(const Duration(days: 5)), diasAtraso: 5, avisoEnviado: false, devolvido: false),
        EmprestimoBiblioteca(id: 'b2', protocolo: 'BIB-2026-118', livroTitulo: 'O Pequeno Príncipe (Edição Ilustrada)', alunoNome: 'Alice Almeida Barbosa', escolaNome: 'EMEB Dr. Antônio Pinto', dataEmprestimo: hoje.subtract(const Duration(days: 3)), dataPrevista: hoje.add(const Duration(days: 4)), diasAtraso: 0, avisoEnviado: false, devolvido: false),
        EmprestimoBiblioteca(id: 'b3', protocolo: 'BIB-2026-104', livroTitulo: 'Chapeuzinho Amarelo', alunoNome: 'Helena Ribeiro Souza', escolaNome: 'EMEI Profª Maria Cecília', dataEmprestimo: hoje.subtract(const Duration(days: 9)), dataPrevista: hoje.subtract(const Duration(days: 2)), diasAtraso: 0, avisoEnviado: true, devolvido: true),
      ],
    );
  }

  void avisarFamilia(String id) {
    state = (
      acervo: state.acervo,
      emprestimos: [
        for (final e in state.emprestimos) e.id == id ? e.copyWith(avisoEnviado: true) : e,
      ],
    );
  }

  void registrarDevolucao(String id) {
    state = (
      acervo: state.acervo,
      emprestimos: [
        for (final e in state.emprestimos) e.id == id ? e.copyWith(devolvido: true) : e,
      ],
    );
  }

  void novoEmprestimo(EmprestimoBiblioteca emp) {
    state = (acervo: state.acervo, emprestimos: [emp, ...state.emprestimos]);
  }
}
