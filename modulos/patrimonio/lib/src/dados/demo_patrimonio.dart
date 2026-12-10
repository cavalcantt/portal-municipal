import '../dominio/bem.dart';

/// Bens de demonstração, com datas contadas a partir de [hoje].
List<Bem> bensDemo(DateTime hoje) {
  DateTime atras(int dias) => hoje.subtract(Duration(days: dias));
  MovimentoBem cad(int dias) => MovimentoBem(tipo: TipoMovimentoBem.cadastro, quando: atras(dias), quem: 'Roberto Cardoso');
  MovimentoBem plaq(int dias) => MovimentoBem(tipo: TipoMovimentoBem.plaqueta, quando: atras(dias), quem: 'Juliana Prado');
  MovimentoBem conf(int dias) => MovimentoBem(tipo: TipoMovimentoBem.conferido, quando: atras(dias), quem: 'Juliana Prado');

  Bem bem(int n, String descricao, CategoriaBem cat, LugarBem lugar, double valor, int diasCompra, {SituacaoBem situacao = SituacaoBem.emUso, int? conferido, String? marca, String? serie, List<MovimentoBem> extra = const []}) {
    final semPlaqueta = situacao == SituacaoBem.semPlaqueta;
    return Bem(
      numero: RegrasPatrimonio.numero(n),
      descricao: descricao,
      categoria: cat,
      lugar: lugar,
      valor: valor,
      aquisicao: atras(diasCompra),
      situacao: situacao,
      marca: marca,
      serie: serie,
      conferidoEm: conferido == null ? null : atras(conferido),
      historico: [
        cad(diasCompra),
        if (!semPlaqueta) plaq(diasCompra - 1),
        ?(conferido == null ? null : conf(conferido)),
        ...extra,
      ],
    );
  }

  const central = 'Araçatuba (central)';
  LugarBem l(String empresa, String filial, String sala, String responsavel) => (empresa: empresa, filial: filial, sala: sala, responsavel: responsavel);

  return [
    bem(1, 'Ar-condicionado split 18.000 BTUs', CategoriaBem.climatizacao, l('E01', central, 'Sala de velório 1', 'Marta Ribeiro'), 3290, 900, conferido: 120, marca: 'Springer Midea', serie: 'SM18-77341'),
    bem(2, 'Ar-condicionado split 18.000 BTUs', CategoriaBem.climatizacao, l('E01', central, 'Sala de velório 2', 'Marta Ribeiro'), 3290, 900, conferido: 120, marca: 'Springer Midea', serie: 'SM18-77342'),
    bem(3, 'Cadeira longarina 3 lugares', CategoriaBem.mobiliario, l('E01', central, 'Sala de velório 1', 'Marta Ribeiro'), 690, 700, conferido: 120),
    bem(4, 'Cadeira longarina 3 lugares', CategoriaBem.mobiliario, l('E01', central, 'Sala de velório 1', 'Marta Ribeiro'), 690, 700, conferido: 120),
    bem(5, 'Mesa de tanatopraxia em inox', CategoriaBem.equipamento, l('E01', central, 'Sala de preparo', 'Juliana Prado'), 8900, 1500, conferido: 120, marca: 'Inoxmed'),
    bem(6, 'Forno crematório', CategoriaBem.equipamento, l('E02', central, 'Crematório', 'Rogério Lima'), 480000, 2200, conferido: 200, marca: 'Crematec'),
    bem(7, 'Cadeira odontológica completa', CategoriaBem.medico, l('E04', central, 'Consultório 2', 'Dra. Camila Souza'), 24500, 600, conferido: 400, marca: 'Gnatus', serie: 'GN-55120'),
    bem(8, 'Autoclave 21 litros', CategoriaBem.medico, l('E04', central, 'Esterilização', 'Dra. Camila Souza'), 6200, 600),
    bem(9, 'Eletrocardiógrafo digital', CategoriaBem.medico, l('E03', central, 'Consultório 4', 'Dr. Paulo Mendes'), 11800, 300, conferido: 90, marca: 'Bionet'),
    bem(10, 'Computador da recepção', CategoriaBem.informatica, l('E05', central, 'Recepção dos planos', 'Fernanda Alves'), 3800, 1000, conferido: 120, marca: 'Dell OptiPlex'),
    bem(
      11,
      'Ar-condicionado split 12.000 BTUs',
      CategoriaBem.climatizacao,
      l('E06', 'Filial 1', 'Sala de velório', 'Gerente da Filial 1'),
      2390,
      500,
      situacao: SituacaoBem.emManutencao,
      conferido: 150,
      extra: [MovimentoBem(tipo: TipoMovimentoBem.manutencao, quando: atras(6), quem: 'Gerente da Filial 1', texto: 'Não gela. Levado pela Refrigeração Polar.')],
    ),
    bem(12, 'Geladeira expositora de flores', CategoriaBem.climatizacao, l('E07', 'Filial 2', 'Floricultura', 'Gerente da Filial 2'), 5400, 800, conferido: 420),
    bem(13, 'Carro funerário Mercedes Sprinter', CategoriaBem.veiculo, l('E01', central, 'Garagem da frota', 'Antônio Faria'), 389000, 1100, conferido: 120, serie: 'Chassi 8AC906…'),
    bem(14, 'Notebook do comercial', CategoriaBem.informatica, l('E05', central, 'Comercial', 'Fernanda Alves'), 4200, 20, situacao: SituacaoBem.semPlaqueta),
    bem(15, 'Cadeira longarina 3 lugares', CategoriaBem.mobiliario, l('E09', 'Filial 3', 'Sala de velório', 'Gerente da Filial 3'), 690, 20, situacao: SituacaoBem.semPlaqueta),
    bem(
      16,
      'Impressora multifuncional',
      CategoriaBem.informatica,
      l('E01', central, 'Administrativo', 'Patrícia Gomes'),
      1900,
      2400,
      situacao: SituacaoBem.baixado,
      conferido: 400,
      extra: [MovimentoBem(tipo: TipoMovimentoBem.baixa, quando: atras(40), quem: 'Roberto Cardoso', texto: 'Quebrou sem conserto · placa queimada')],
    ),
  ];
}
