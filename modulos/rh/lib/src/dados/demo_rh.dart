import '../dominio/pessoas.dart';

/// Equipe de demonstração (nomes fictícios) de uma funerária de porte médio
/// com plantão 24h em 4 equipes 12x36.
List<Colaborador> equipeDemo(DateTime hoje) {
  final d = DateTime(hoje.year, hoje.month, hoje.day);
  DateTime em(int dias) => d.add(Duration(days: dias));
  DateTime admitido(int anos, int meses) => DateTime(d.year - anos, d.month - meses, 10);
  const ag = FuncaoPlantao.agente;
  const mo = FuncaoPlantao.motorista;
  const at = FuncaoPlantao.atendente;
  const p = Jornada.plantao12x36;
  const c = Jornada.comercial;
  return [
    // Equipe A (dia, dias pares)
    Colaborador(matricula: '0101', nome: 'Carlos Henrique Souza', funcao: 'Agente funerário', setor: 'OPE', admissao: admitido(6, 2), salario: 2650, jornada: p, plantao: ag, insalubridade: true, asoValidade: em(140), horasExtrasMes: 6, bancoHoras: 4),
    Colaborador(matricula: '0102', nome: 'Diego Martins Rocha', funcao: 'Motorista', setor: 'FRT', admissao: admitido(3, 5), salario: 2380, jornada: p, plantao: mo, cnhValidade: em(23), asoValidade: em(200), horasExtrasMes: 4),
    Colaborador(matricula: '0103', nome: 'Aline Ferreira Costa', funcao: 'Atendente', setor: 'COM', admissao: admitido(2, 1), salario: 2100, jornada: p, plantao: at, asoValidade: em(90)),
    // Equipe B (dia, dias ímpares)
    Colaborador(matricula: '0104', nome: 'Rogério Lima Prado', funcao: 'Agente funerário', setor: 'OPE', admissao: admitido(9, 7), salario: 2900, jornada: p, plantao: ag, insalubridade: true, asoValidade: em(-12), bancoHoras: 11),
    Colaborador(matricula: '0105', nome: 'Wellington Alves Dias', funcao: 'Motorista', setor: 'FRT', admissao: admitido(1, 11), salario: 2380, jornada: p, plantao: mo, cnhValidade: em(400), asoValidade: em(160), horasExtrasMes: 8),
    Colaborador(matricula: '0106', nome: 'Simone Ribeiro Nunes', funcao: 'Atendente', setor: 'COM', admissao: admitido(4, 3), salario: 2150, jornada: p, plantao: at, asoValidade: em(60)),
    // Equipe C (noite, dias pares)
    Colaborador(matricula: '0107', nome: 'Marcos Vinícius Teixeira', funcao: 'Agente funerário', setor: 'OPE', admissao: admitido(5, 0), salario: 2650, jornada: p, plantao: ag, insalubridade: true, asoValidade: em(210), horasNoturnasMes: 105, horasExtrasMes: 10),
    Colaborador(matricula: '0108', nome: 'Paulo Roberto Gomes', funcao: 'Motorista', setor: 'FRT', admissao: admitido(7, 9), salario: 2450, jornada: p, plantao: mo, cnhValidade: em(310), asoValidade: em(35), horasNoturnasMes: 105),
    Colaborador(matricula: '0109', nome: 'Renata Moura Batista', funcao: 'Atendente', setor: 'COM', admissao: admitido(1, 3), salario: 2100, jornada: p, plantao: at, asoValidade: em(250), horasNoturnasMes: 105),
    // Equipe D (noite, dias ímpares) — o motorista está de férias
    Colaborador(matricula: '0110', nome: 'Fábio Campos Lopes', funcao: 'Agente funerário', setor: 'OPE', admissao: admitido(2, 8), salario: 2650, jornada: p, plantao: ag, insalubridade: true, vacinaHepatiteB: false, asoValidade: em(120), horasNoturnasMes: 105),
    Colaborador(matricula: '0111', nome: 'José Antônio Machado', funcao: 'Motorista', setor: 'FRT', admissao: admitido(11, 1), salario: 2550, jornada: p, plantao: mo, cnhValidade: em(600), asoValidade: em(80), horasNoturnasMes: 0, dependentes: 2),
    Colaborador(matricula: '0112', nome: 'Larissa Pinto Cardoso', funcao: 'Atendente', setor: 'COM', admissao: admitido(0, 10), salario: 2100, jornada: p, plantao: at, asoValidade: em(300), horasNoturnasMes: 105),
    // Preparo, cerimonial, crematório e administrativo (horário comercial)
    Colaborador(matricula: '0201', nome: 'Juliana Prado Freitas', funcao: 'Tanatopraxista', setor: 'PRP', admissao: admitido(8, 4), salario: 4200, jornada: c, insalubridade: true, asoValidade: em(45), horasExtrasMes: 12, dependentes: 1),
    Colaborador(matricula: '0202', nome: 'Eduardo Santos Vieira', funcao: 'Auxiliar de tanatopraxia', setor: 'PRP', admissao: admitido(1, 6), salario: 2300, jornada: c, insalubridade: true, asoValidade: em(15), horasExtrasMes: 9),
    Colaborador(matricula: '0203', nome: 'Marta Ribeiro Correia', funcao: 'Cerimonialista', setor: 'CER', admissao: admitido(6, 0), salario: 3100, jornada: c, asoValidade: em(190), dependentes: 1),
    Colaborador(matricula: '0204', nome: 'Rafael Oliveira Mendes', funcao: 'Operador de crematório', setor: 'CRM', admissao: admitido(3, 2), salario: 3300, jornada: c, insalubridade: true, asoValidade: em(110), horasExtrasMes: 5),
    Colaborador(matricula: '0205', nome: 'Antônio Faria Neto', funcao: 'Encarregado de frota', setor: 'FRT', admissao: admitido(12, 5), salario: 3600, jornada: c, cnhValidade: em(52), asoValidade: em(130), dependentes: 2),
    Colaborador(matricula: '0301', nome: 'Patrícia Gomes Almeida', funcao: 'Compradora', setor: 'ADM', admissao: admitido(4, 6), salario: 3900, jornada: c, asoValidade: em(170), dependentes: 1),
    Colaborador(matricula: '0302', nome: 'Fernanda Alves Pereira', funcao: 'Analista financeira', setor: 'ADM', admissao: admitido(2, 9), salario: 4300, jornada: c, asoValidade: em(220)),
    Colaborador(matricula: '0303', nome: 'Luciana Moraes Silva', funcao: 'Analista de RH', setor: 'ADM', admissao: admitido(5, 11), salario: 4100, jornada: c, asoValidade: em(95), dependentes: 1),
    Colaborador(matricula: '0304', nome: 'Bruno Carvalho Rocha', funcao: 'Vendedor de planos', setor: 'COM', admissao: admitido(1, 1), salario: 2600, jornada: c, asoValidade: em(260)),
    Colaborador(matricula: '0305', nome: 'Gabriela Nunes Barbosa', funcao: 'Vendedora de planos', setor: 'COM', admissao: admitido(0, 7), salario: 2600, jornada: c, asoValidade: em(280)),
  ];
}

/// Escala dos próximos 7 dias: 4 equipes 12x36, uma de dia e uma de noite
/// por dia. O motorista da equipe D está de férias: a noite dos dias ímpares
/// fica sem motorista (o sistema mostra o buraco).
Escala escalaDemo(DateTime hoje) {
  final d0 = DateTime(hoje.year, hoje.month, hoje.day);
  const equipes = {
    'A': ['0101', '0102', '0103'],
    'B': ['0104', '0105', '0106'],
    'C': ['0107', '0108', '0109'],
    'D': ['0110', '0112'],
  };
  return {
    for (var i = 0; i < 7; i++) ...{
      (d0.add(Duration(days: i)), Turno.dia): equipes[(d0.day + i).isEven ? 'A' : 'B']!,
      (d0.add(Duration(days: i)), Turno.noite): equipes[(d0.day + i).isEven ? 'C' : 'D']!,
    },
  };
}
